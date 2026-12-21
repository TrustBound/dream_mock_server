//// HTTP requests and body checks for the Gherkin scenarios in
//// `test/features/`. The requests use `gleam_httpc`, so each response keeps
//// its headers and its body as bytes.

import gleam/bit_array
import gleam/dynamic/decode.{dynamic}
import gleam/erlang/process.{new_subject, receive, spawn}
import gleam/http.{Http, parse_method}
import gleam/http/request.{
  new, set_body, set_host, set_method, set_path, set_port, set_scheme,
}
import gleam/http/response.{type Response}
import gleam/httpc.{send_bits}
import gleam/int
import gleam/json.{parse}
import gleam/list.{filter, length, try_map}
import gleam/result.{flatten, is_error, map_error, replace_error, try}
import gleam/string.{inspect, split}

/// Sends a request with `method` (for example "GET" or "POST") and an empty
/// body to `path` on the local server at `port`. Returns the response, or
/// the error as text.
pub fn send(
  port: Int,
  method: String,
  path: String,
) -> Result(Response(BitArray), String) {
  use method <- try(
    parse_method(method)
    |> replace_error("Unknown HTTP method: " <> method),
  )
  new()
  |> set_scheme(Http)
  |> set_host("localhost")
  |> set_port(port)
  |> set_path(path)
  |> set_method(method)
  |> set_body(<<>>)
  |> send_bits
  |> map_error(inspect)
}

/// Sends one GET request for each path in `paths`, each one from its own
/// process, so that the requests run at the same time. Returns the
/// responses in the order of `paths`, or the first error as text.
pub fn send_concurrently(
  port: Int,
  paths: List(String),
) -> Result(List(Response(BitArray)), String) {
  paths
  |> list.map(fn(path) {
    let reply = new_subject()
    spawn(fn() { process.send(reply, send(port, "GET", path)) })
    reply
  })
  |> try_map(fn(reply) {
    receive(reply, 35_000)
    |> replace_error("No response within 35 seconds")
    |> flatten
  })
}

/// Returns the one response of `responses`, or an error when there are
/// none or more than one.
pub fn single(
  responses: List(Response(BitArray)),
) -> Result(Response(BitArray), String) {
  case responses {
    [response] -> Ok(response)
    _other ->
      Error("Expected one response, got " <> int.to_string(length(responses)))
  }
}

/// Returns the number of lines of `body` that are not empty, or an error
/// when the body is not UTF-8 text.
pub fn line_count(body: BitArray) -> Result(Int, String) {
  use text <- result.map(body_text(body))
  text
  |> split("\n")
  |> filter(fn(line) { line != "" })
  |> length
}

/// Returns the lines of `body` that are not empty and are not valid JSON,
/// or an error when the body is not UTF-8 text.
pub fn invalid_json_lines(body: BitArray) -> Result(List(String), String) {
  use text <- result.map(body_text(body))
  text
  |> split("\n")
  |> filter(fn(line) { line != "" && is_error(parse(line, dynamic)) })
}

fn body_text(body: BitArray) -> Result(String, String) {
  bit_array.to_string(body)
  |> replace_error("The response body is not UTF-8 text")
}
