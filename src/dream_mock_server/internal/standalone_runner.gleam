//// Runs the mock server until the process stops, for `standalone.main`.

import dream_mock_server/server.{start}
import gleam/erlang/process.{sleep_forever}
import gleam/int.{to_string}
import gleam/string.{inspect}

/// Starts the mock server with the built-in endpoints on a port, and waits
/// forever.
///
/// ## Parameters
///
/// - `port`: The TCP port to listen on.
///
/// ## Returns
///
/// The function does not return while the server runs. The server stops
/// when the process that called this function stops.
///
/// ## Errors
///
/// Panics when the server cannot start, for example when another process
/// uses the port. The message names the port and the start error. A program
/// that cannot start its server has nothing else to do, so it stops with an
/// error.
pub fn serve_forever(port: Int) -> Nil {
  case start(port) {
    Ok(_handle) -> sleep_forever()
    Error(start_error) ->
      panic as {
        "The mock server cannot start on port "
        <> to_string(port)
        <> ": "
        <> inspect(start_error)
      }
  }
}
