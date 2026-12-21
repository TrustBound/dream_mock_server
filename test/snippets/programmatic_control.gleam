//// README: Programmatic Control

import dream_mock_server/server.{type ServerHandle, start, stop}
import gleam/int.{to_string}
import gleam/result.{map_error, try}
import gleam/string.{inspect}
import snippets/http_helper.{get}

pub fn fetch_text(port: Int) -> Result(#(Int, String), String) {
  // Start server
  use handle <- try(start_server(port))

  // Use server
  let response = get("http://localhost:" <> to_string(port) <> "/text")

  // Stop server
  stop(handle)
  response
}

fn start_server(port: Int) -> Result(ServerHandle, String) {
  start(port)
  |> map_error(inspect)
}
