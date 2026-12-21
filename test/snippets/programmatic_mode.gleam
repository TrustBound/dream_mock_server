//// README: Programmatic Mode
////
//// Starts the mock server, runs a test body against it, then stops it.

import dream_mock_server/server.{start, stop}
import gleam/int.{to_string}
import gleam/otp/actor.{type StartError}

pub fn with_mock_server(
  port: Int,
  test_body: fn(String) -> outcome,
) -> Result(outcome, StartError) {
  case start(port) {
    Ok(handle) -> {
      // Make HTTP requests to the base URL, http://localhost:<port>
      let outcome = test_body("http://localhost:" <> to_string(port))
      stop(handle)
      Ok(outcome)
    }
    Error(start_error) -> Error(start_error)
  }
}
