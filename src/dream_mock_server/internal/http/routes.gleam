//// Decides which endpoint answers a request.
////
//// This module is the pure core of the mock server: it has no socket. The
//// mist adapter gives it the head of each request and a function that reads
//// the body, and sends back the `Response` that `answer` returns.
////
//// The match follows the rules of the router that the mock server used
//// before 2.0.0, so a request with a standard method other than CONNECT
//// and TRACE gets the same answer as before:
////
//// - A path matches by its segments. Empty segments do not count, so
////   `/text/` and `//text` match `/text`.
//// - A literal segment also matches when the request segment has one file
////   extension: `/text.json` matches `/text`.
//// - The match uses the method of the request as the request sent it. The
////   server never changes a method into another method. A method that is
////   not standard, for example `PURGE`, is `http.Other("PURGE")`, and its
////   name is case-sensitive: `Purge` is a different method.
//// - A request that matches no route gets status 404 with the body
////   `Route not found`. The server does not read its body.
//// - When the server cannot read the body of a request that matches, for
////   example a body larger than 10 MB, the response is status 400 with an
////   empty body.
////
//// ## Built-in endpoints
////
//// The built-in endpoints are the entries of
//// `dream_mock_server/internal/endpoints/built_in_endpoints.table`. The match checks
//// them in the order of that table. `GET /` answers with the page of
//// `dream_mock_server/views/index_view.format_index`, which lists the same
//// entries.
////
//// ## Config mode
////
//// In config mode every request goes to
//// `dream_mock_server/internal/endpoints/config_endpoint.handle`, for every path and
//// every method, HEAD and OPTIONS included. The server reads the body of
//// each request in config mode.

import dream_mock_server/config.{type MockRoute}
import dream_mock_server/internal/endpoints/built_in_endpoints.{
  type BuiltInEndpoint, type Handler, type Segment, Answer, ListEndpoints,
  Literal, Parameter, table,
}
import dream_mock_server/internal/endpoints/config_endpoint.{handle}
import dream_mock_server/internal/http/message.{
  type Request, type RequestHead, type Response, Bytes, Response, add_body,
  handle_text_response,
}
import dream_mock_server/internal/http/path.{remove_extension}
import dream_mock_server/views/index_view.{format_index}
import gleam/http.{type Method}
import gleam/list.{find}
import gleam/result.{map}

/// The largest request body that the server reads: 10 MB.
pub const max_body_size = 10_000_000

/// Which endpoints a server has.
pub type Mode {
  /// The built-in endpoints of `built_in_endpoints.table`.
  BuiltInEndpoints
  /// Only the routes of config mode, checked in list order.
  ConfiguredRoutes(routes: List(MockRoute))
}

/// A function that answers a request.
pub type Endpoint =
  fn(Request) -> Response

/// Answers a request.
///
/// ## Parameters
///
/// - `mode`: The endpoints of the server.
/// - `head`: The method, path, query and headers of the request.
/// - `read_body`: Reads the request body. `answer` calls it only when an
///   endpoint matches the request.
///
/// ## Returns
///
/// The response of the endpoint that matches. When no endpoint matches,
/// `route_not_found_response()`. A failed read returns the HTTP error from the transport.
pub fn answer(
  mode: Mode,
  head: RequestHead,
  read_body: fn() -> Result(BitArray, Response),
) -> Response {
  case find_endpoint(mode, head.method, head.path) {
    Ok(endpoint) -> handle_body(endpoint, head, read_body())
    Error(Nil) -> route_not_found_response()
  }
}

/// Finds the endpoint for a method and a path.
///
/// ## Parameters
///
/// - `mode`: The endpoints of the server.
/// - `method`: The method of the request, as the request sent it.
/// - `request_path`: The request path.
///
/// ## Returns
///
/// `Ok` with the endpoint, or `Error(Nil)` when no endpoint matches.
pub fn find_endpoint(
  mode: Mode,
  method: Method,
  request_path: String,
) -> Result(Endpoint, Nil) {
  case mode {
    BuiltInEndpoints -> find_built_in_endpoint(method, request_path)
    ConfiguredRoutes(routes) -> Ok(handle(_, routes))
  }
}

/// Handles `GET /`: returns a text page that lists every built-in endpoint.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with a `text/plain; charset=utf-8` body: the page of
/// `index_view.format_index`.
///
/// ## See Also
///
/// - `dream_mock_server/views/index_view.format_index`
pub fn index(_request: Request) -> Response {
  handle_text_response(200, format_index())
}

/// The response when no endpoint matches a request.
///
/// ## Returns
///
/// Status 404 with the `text/plain; charset=utf-8` body `Route not found`.
pub fn route_not_found_response() -> Response {
  handle_text_response(404, "Route not found")
}

/// The response when the server cannot read the request body.
///
/// ## Returns
///
/// Status 400 with no headers and an empty body.
pub fn bad_request_response() -> Response {
  Response(status: 400, headers: [], body: Bytes(<<>>))
}

fn handle_body(
  endpoint: Endpoint,
  head: RequestHead,
  body: Result(BitArray, Response),
) -> Response {
  case body {
    Ok(bytes) -> endpoint(add_body(head, bytes))
    Error(failure) -> failure
  }
}

fn find_built_in_endpoint(
  method: Method,
  request_path: String,
) -> Result(Endpoint, Nil) {
  let segments = path.segments(request_path)
  table()
  |> find(is_endpoint_match(_, method, segments))
  |> map(fn(built_in_endpoint) { handler_endpoint(built_in_endpoint.handler) })
}

fn handler_endpoint(handler: Handler) -> Endpoint {
  case handler {
    ListEndpoints -> index
    Answer(endpoint) -> endpoint
  }
}

fn is_pattern_match(pattern: List(Segment), segments: List(String)) -> Bool {
  case pattern, segments {
    [], [] -> True
    [Literal(name), ..pattern_rest], [segment, ..segments_rest] ->
      is_literal_match(name, segment)
      && is_pattern_match(pattern_rest, segments_rest)
    [Parameter(_name), ..pattern_rest], [_segment, ..segments_rest] ->
      is_pattern_match(pattern_rest, segments_rest)
    _pattern, _segments -> False
  }
}

fn is_literal_match(name: String, segment: String) -> Bool {
  segment == name || remove_extension(segment) == name
}

fn is_endpoint_match(
  endpoint: BuiltInEndpoint,
  method: Method,
  parts: List(String),
) -> Bool {
  endpoint.method == method && is_pattern_match(endpoint.pattern, parts)
}
