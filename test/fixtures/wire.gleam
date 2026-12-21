//// Send one real HTTP request to an isolated public server.

import dream_mock_server/config.{type MockRoute}
import dream_mock_server/server.{start, start_with_config, stop}
import fixtures/port.{free_port}
import fixtures/request.{type Request}
import fixtures/response.{type Response}
import gleam/option.{type Option, None, Some}

pub fn fetch(request: Request) -> Response {
  exchange(request, None, False, False)
}

pub fn fetch_headers(request: Request) -> Response {
  exchange(request, None, True, False)
}

pub fn fetch_from(request: Request, routes: List(MockRoute)) -> Response {
  exchange(request, Some(routes), False, False)
}

/// Declare an excessive body length and withhold the bytes.
pub fn send_oversized(request: Request) -> Response {
  exchange(request, None, False, True)
}

fn exchange(
  request: Request,
  routes: Option(List(MockRoute)),
  headers_only: Bool,
  oversized: Bool,
) -> Response {
  let port = free_port()
  let assert Ok(handle) = case routes {
    None -> start(port)
    Some(config) -> start_with_config(port, config)
  }
  let received = send_request(port, request, headers_only, oversized)
  stop(handle)
  let assert Ok(response) = received
  response
}

@external(erlang, "wire_fixture", "send_request")
fn send_request(
  port: Int,
  request: Request,
  headers_only: Bool,
  oversized: Bool,
) -> Result(Response, String)
