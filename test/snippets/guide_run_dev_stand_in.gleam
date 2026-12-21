//// Guide: Run the server while you develop
////
//// A program that runs the chat API stand-in on a fixed port until you
//// stop it.

import dream_mock_server/server.{type ServerHandle, start_with_config}
import gleam/erlang/process.{sleep_forever}
import gleam/io.{println, println_error}
import gleam/otp/actor.{type StartError}
import gleam/string.{inspect}
import snippets/guide_stand_in_routes.{chat_routes}

/// Starts the chat API stand-in on http://localhost:4010. Returns when the
/// stand-in answers requests.
pub fn start() -> Result(ServerHandle, StartError) {
  start_with_config(4010, chat_routes())
}

/// Runs the chat API stand-in until you stop it.
pub fn main() -> Nil {
  case start() {
    Ok(_handle) -> {
      println("Chat API stand-in on http://localhost:4010")
      sleep_forever()
    }
    Error(start_error) ->
      println_error("Cannot start the stand-in: " <> inspect(start_error))
  }
}
