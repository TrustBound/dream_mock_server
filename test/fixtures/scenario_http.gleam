//// Protocol-checked loopback requests for the same scenarios over clear
//// HTTP/1.1 and HTTP/2 negotiated with ALPN. Preserve raw response bytes.

import gleam/bit_array
import gleam/dynamic/decode.{dynamic}
import gleam/erlang/process.{new_subject, receive, spawn}
import gleam/http/response.{type Response}
import gleam/int
import gleam/json.{parse}
import gleam/list.{filter, length, try_map}
import gleam/result.{flatten, is_error, replace_error}
import gleam/string.{split}

pub type Protocol {
  Http1
  Http2
}

pub type Endpoint {
  Clear(port: Int)
  Secure(port: Int, certificate: String, key: String)
}

/// A fresh local certificate and key, usable only for this scenario.
@external(erlang, "scenario_transport", "create_identity")
pub fn create_identity(port: Int) -> Endpoint

@external(erlang, "scenario_transport", "remove_identity")
pub fn remove_identity(endpoint: Endpoint) -> Nil

@external(erlang, "scenario_transport", "send")
pub fn send(
  endpoint: Endpoint,
  method: String,
  path: String,
) -> Result(Response(BitArray), String)

/// Sends one GET request for each path in `paths`, each one from its own
/// process, so that the requests run at the same time. Returns the
/// responses in the order of `paths`, or the first error as text.
pub fn send_concurrently(
  endpoint: Endpoint,
  paths: List(String),
) -> Result(List(Response(BitArray)), String) {
  paths
  |> list.map(fn(path) {
    let reply = new_subject()
    spawn(fn() { process.send(reply, send(endpoint, "GET", path)) })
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
