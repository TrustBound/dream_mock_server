//// README: Config mode
////
//// One prefix route for any method, started in config mode.

import dream_mock_server/config.{type MockRoute, MockRoute, Prefix}
import dream_mock_server/server.{type ServerHandle, start_with_config}
import gleam/option.{None}
import gleam/otp/actor.{type StartError}

/// One route: path /v1/chat/completions (prefix match), any method, 200 + JSON body
pub fn chat_completion_routes() -> List(MockRoute) {
  [
    MockRoute(
      path: "/v1/chat/completions",
      path_match: Prefix,
      method: None,
      status: 200,
      body: "{\"choices\":[{\"message\":{\"content\":\"\"}}]}",
    ),
  ]
}

pub fn start_chat_mock(port: Int) -> Result(ServerHandle, StartError) {
  // Point your proxy or client at http://localhost:<port>,
  // then call server.stop(handle).
  start_with_config(port, chat_completion_routes())
}
