//// Input to the loopback HTTP client.

import gleam/http.{type Method}
import gleam/option.{type Option, None}

pub type Request {
  Request(
    method: Method,
    path: String,
    query: Option(String),
    headers: List(#(String, String)),
    body: BitArray,
  )
}

/// Creates a request with no query, no headers and an empty body.
pub fn create_request(method: Method, path: String) -> Request {
  Request(method: method, path: path, query: None, headers: [], body: <<>>)
}
