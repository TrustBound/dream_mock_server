//// Step definitions for `test/features/mock_server.feature`. Each scenario
//// starts the mock server on a free port in its Background step. The When
//// step sends the requests and then stops the server, so the Then steps
//// only check the responses and no server stays running.

import dream_mock_server/server.{type ServerHandle, start, stop}
import dream_test/gherkin/parser.{parse_file}
import dream_test/gherkin/steps.{
  type StepContext, feature_suite, get_int, get_string, get_word,
}
import dream_test/gherkin/types.{Feature}
import dream_test/matchers.{
  be_at_least, be_equal, be_greater_than, be_ok, contain_string, or_fail_with,
  should, start_with,
}
import dream_test/suite.{type TestSuite}
import fixtures/port
import fixtures/scenario_http.{
  type Endpoint, type Protocol, Clear, Http1, Http2, Secure, create_identity,
  invalid_json_lines, line_count, remove_identity, send, send_concurrently,
  single,
}
import gleam/bit_array.{byte_size, to_string}
import gleam/http/response.{type Response}
import gleam/list.{drop, map, repeat, try_map}
import gleam/option.{type Option, None, Some, to_result}
import gleam/result.{replace_error, try}
import gleam/string.{inspect, lowercase}
import snippets/secure_server.{start_secure_mock}

/// The state of one scenario: the port and handle of its server while the
/// server runs, and the responses of its When step.
pub type World {
  World(
    protocol: Protocol,
    endpoint: Endpoint,
    server: Option(ServerHandle),
    responses: List(Response(BitArray)),
  )
}

pub fn tests(protocol: Protocol) -> TestSuite {
  let steps =
    steps.new(
      initial: World(
        protocol: protocol,
        endpoint: Clear(0),
        server: None,
        responses: [],
      ),
    )
    |> steps.given("the server is running on a free port", step_server_running)
    |> steps.when("I send a {word} request to {string}", step_send_request)
    |> steps.when(
      "I send {int} concurrent GET requests to {string}",
      step_send_concurrent_requests,
    )
    |> steps.when(
      "I concurrently request {string} and {string}",
      step_request_two_concurrently,
    )
    |> steps.then("the response status should be {int}", step_status)
    |> steps.then("the response should start with {string}", step_starts_with)
    |> steps.then("the response should contain {string}", step_contains)
    |> steps.then("the response should contain valid JSON", step_valid_json)
    |> steps.then(
      "the response header {string} should contain {string}",
      step_header_contains,
    )
    |> steps.then(
      "the response body size should be at least {int} bytes",
      step_body_size_at_least,
    )
    |> steps.then("the response body should be empty", step_body_empty)
    |> steps.then("the response body should not be empty", step_body_not_empty)
    |> steps.then(
      "the response should have exactly {int} lines",
      step_line_count,
    )
    |> steps.then(
      "all {int} responses should have status {int}",
      step_all_statuses,
    )
    |> steps.then(
      "all {int} responses should have exactly {int} lines",
      step_all_line_counts,
    )
    |> steps.then("both responses should have status {int}", step_both_statuses)
    |> steps.then(
      "the first response should have exactly {int} lines",
      step_first_line_count,
    )
    |> steps.then(
      "the second response should have exactly {int} lines",
      step_second_line_count,
    )

  let assert Ok(feature) = parse_file("test/features/mock_server.feature")
  let prefix = case protocol {
    Http1 -> "HTTP/1.1"
    Http2 -> "HTTP/2 over TLS"
  }
  feature_suite(
    registry: steps,
    feature: Feature(..feature, name: prefix <> " " <> feature.name),
  )
}

// Given

fn step_server_running(world: World, _context: StepContext) {
  let port = port.free_port()
  let endpoint = create_endpoint(port, world.protocol)
  let started = start_endpoint(endpoint)
  case started {
    Ok(handle) -> Ok(World(..world, endpoint: endpoint, server: Some(handle)))
    Error(reason) -> {
      remove_identity(endpoint)
      Error(inspect(reason))
    }
  }
}

// When

fn step_send_request(world: World, context: StepContext) {
  use handle <- try(to_result(world.server, "No server runs"))
  let sent = {
    use method <- try(get_word(context.captures, 0))
    use path <- try(get_string(context.captures, 1))
    send(world.endpoint, method, path)
  }
  stop(handle)
  remove_identity(world.endpoint)
  use response <- try(sent)
  Ok(World(..world, server: None, responses: [response]))
}

fn step_send_concurrent_requests(world: World, context: StepContext) {
  use handle <- try(to_result(world.server, "No server runs"))
  let sent = {
    use count <- try(get_int(context.captures, 0))
    use path <- try(get_string(context.captures, 1))
    send_concurrently(world.endpoint, repeat(path, count))
  }
  stop(handle)
  remove_identity(world.endpoint)
  use responses <- try(sent)
  Ok(World(..world, server: None, responses: responses))
}

fn step_request_two_concurrently(world: World, context: StepContext) {
  use handle <- try(to_result(world.server, "No server runs"))
  let sent = {
    use first <- try(get_string(context.captures, 0))
    use second <- try(get_string(context.captures, 1))
    send_concurrently(world.endpoint, [first, second])
  }
  stop(handle)
  remove_identity(world.endpoint)
  use responses <- try(sent)
  Ok(World(..world, server: None, responses: responses))
}

// Then: one response

fn step_status(world: World, context: StepContext) {
  use expected <- try(get_int(context.captures, 0))
  use response <- try(single(world.responses))
  response.status
  |> should
  |> be_equal(expected)
  |> or_fail_with("Wrong response status")
}

fn step_starts_with(world: World, context: StepContext) {
  use prefix <- try(get_string(context.captures, 0))
  use response <- try(single(world.responses))
  to_string(response.body)
  |> should
  |> be_ok
  |> start_with(prefix)
  |> or_fail_with("The body does not start with " <> prefix)
}

fn step_contains(world: World, context: StepContext) {
  use text <- try(get_string(context.captures, 0))
  use response <- try(single(world.responses))
  to_string(response.body)
  |> should
  |> be_ok
  |> contain_string(text)
  |> or_fail_with("The body does not contain " <> text)
}

fn step_valid_json(world: World, _context: StepContext) {
  use response <- try(single(world.responses))
  use invalid <- try(invalid_json_lines(response.body))
  invalid
  |> should
  |> be_equal([])
  |> or_fail_with("Every line of the body should be valid JSON")
}

fn step_header_contains(world: World, context: StepContext) {
  use name <- try(get_string(context.captures, 0))
  use text <- try(get_string(context.captures, 1))
  use response <- try(single(world.responses))
  response.get_header(response, lowercase(name))
  |> should
  |> be_ok
  |> contain_string(text)
  |> or_fail_with("The " <> name <> " header does not contain " <> text)
}

fn step_body_size_at_least(world: World, context: StepContext) {
  use minimum <- try(get_int(context.captures, 0))
  use response <- try(single(world.responses))
  byte_size(response.body)
  |> should
  |> be_at_least(minimum)
  |> or_fail_with("The body is too small")
}

fn step_body_empty(world: World, _context: StepContext) {
  use response <- try(single(world.responses))
  response.body
  |> should
  |> be_equal(<<>>)
  |> or_fail_with("The body should be empty")
}

fn step_body_not_empty(world: World, _context: StepContext) {
  use response <- try(single(world.responses))
  byte_size(response.body)
  |> should
  |> be_greater_than(0)
  |> or_fail_with("The body should not be empty")
}

fn step_line_count(world: World, context: StepContext) {
  use expected <- try(get_int(context.captures, 0))
  use response <- try(single(world.responses))
  use lines <- try(line_count(response.body))
  lines
  |> should
  |> be_equal(expected)
  |> or_fail_with("Wrong number of lines")
}

// Then: more than one response

fn step_all_statuses(world: World, context: StepContext) {
  use count <- try(get_int(context.captures, 0))
  use expected <- try(get_int(context.captures, 1))
  map(world.responses, fn(response) { response.status })
  |> should
  |> be_equal(repeat(expected, count))
  |> or_fail_with("Wrong response statuses")
}

fn step_all_line_counts(world: World, context: StepContext) {
  use count <- try(get_int(context.captures, 0))
  use expected <- try(get_int(context.captures, 1))
  use lines <- try(
    try_map(world.responses, fn(response) { line_count(response.body) }),
  )
  lines
  |> should
  |> be_equal(repeat(expected, count))
  |> or_fail_with("Wrong numbers of lines")
}

fn step_both_statuses(world: World, context: StepContext) {
  use expected <- try(get_int(context.captures, 0))
  map(world.responses, fn(response) { response.status })
  |> should
  |> be_equal([expected, expected])
  |> or_fail_with("Wrong response statuses")
}

fn step_first_line_count(world: World, context: StepContext) {
  use expected <- try(get_int(context.captures, 0))
  use response <- try(
    list.first(world.responses) |> replace_error("No first response"),
  )
  use lines <- try(line_count(response.body))
  lines
  |> should
  |> be_equal(expected)
  |> or_fail_with("Wrong number of lines")
}

fn step_second_line_count(world: World, context: StepContext) {
  use expected <- try(get_int(context.captures, 0))
  use response <- try(
    drop(world.responses, 1)
    |> list.first
    |> replace_error("No second response"),
  )
  use lines <- try(line_count(response.body))
  lines
  |> should
  |> be_equal(expected)
  |> or_fail_with("Wrong number of lines")
}

fn create_endpoint(port, protocol) {
  case protocol {
    Http1 -> Clear(port)
    Http2 -> create_identity(port)
  }
}

fn start_endpoint(endpoint) {
  case endpoint {
    Clear(port) -> start(port)
    Secure(port, certificate, key) -> start_secure_mock(port, certificate, key)
  }
}
