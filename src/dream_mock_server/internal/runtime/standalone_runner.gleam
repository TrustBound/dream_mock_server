//// Runs the mock server until the process stops, for `standalone.main`.

import dream_mock_server/server.{start}
import gleam/erlang/process.{self, send_abnormal_exit, sleep_forever}
import gleam/int.{to_string}
import gleam/io.{println_error}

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
/// Exits the standalone process with the port and original OTP start error.
/// A supervisor can inspect the structured reason without parsing text.
pub fn run_forever(port: Int) -> Nil {
  case start(port) {
    Ok(_handle) -> sleep_forever()
    Error(start_error) -> {
      let message =
        "The mock server cannot start on port "
        <> to_string(port)
        <> ". Check that the port is available."
      println_error(message)
      send_abnormal_exit(self(), #(message, port, start_error))
    }
  }
}
