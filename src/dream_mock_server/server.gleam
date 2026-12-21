//// Starts and stops the mock server from Gleam code.
////
//// Use it in integration tests that need full control of the server: start it
//// on a port, send requests, then stop it. `start` serves the built-in
//// endpoints. `start_with_config` serves only the routes that you give.
////
//// ## Run a test body against the mock server <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/test/snippets/programmatic_mode.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
////
//// ```gleam
//// import dream_mock_server/server.{start, stop}
//// import gleam/int.{to_string}
//// import gleam/otp/actor.{type StartError}
////
//// pub fn with_mock_server(
////   port: Int,
////   test_body: fn(String) -> outcome,
//// ) -> Result(outcome, StartError) {
////   case start(port) {
////     Ok(handle) -> {
////       // Make HTTP requests to the base URL, http://localhost:<port>
////       let outcome = test_body("http://localhost:" <> to_string(port))
////       stop(handle)
////       Ok(outcome)
////     }
////     Error(start_error) -> Error(start_error)
////   }
//// }
//// ```
////
//// ## Built-in endpoints
////
//// `GET /` returns a text page that lists every built-in endpoint, with its
//// method, its path and what it returns. The main ones:
////
//// - `GET /get`, `POST /post`, `PUT /put`, `PATCH /patch`, `DELETE /delete`:
////   echo the request as JSON
//// - `GET /json`, `GET /text`, `GET /uuid`, `GET /empty`, `GET /large`: fixed
////   bodies
//// - `GET /status/:code`: a response with any status code
//// - `GET /slow`: a response after 5 seconds
//// - `GET /gzip`, `GET /deflate` and other compression endpoints
//// - `GET /redirect/301` and other redirect endpoints
//// - `GET /stream/fast`, `GET /stream/slow`, `GET /stream/burst`,
////   `GET /stream/error`, `GET /stream/drop`, `GET /stream/huge`,
////   `GET /stream/json`, `GET /stream/binary`: streams with fixed chunks and
////   timing
////
//// `GET /` on a running server lists every endpoint.

import dream_mock_server/config.{type MockRoute}
import dream_mock_server/internal/http/mist_adapter.{handle_request}
import dream_mock_server/internal/http/routes.{
  type Mode, BuiltInEndpoints, ConfiguredRoutes,
}
import gleam/erlang/process.{type Pid}
import gleam/int.{to_string}
import gleam/otp/actor.{type StartError, InitFailed}
import gleam/result.{map, map_error, try}
import mist.{type Builder, bind, new, with_tls}

/// A running mock server. `start` and `start_with_config` return it, and
/// `stop` stops the server.
pub opaque type ServerHandle {
  ServerHandle(supervisor: Pid)
}

/// Starts the mock server with the built-in endpoints on a port.
///
/// The server listens on `localhost`. The function returns when the server
/// accepts connections, so you can send requests at once.
///
/// ## Parameters
///
/// - `port`: The TCP port to listen on. There is no default port.
///
/// ## Returns
///
/// `Ok` with a `ServerHandle`. Give it to `stop` to stop the server.
///
/// ## Errors
///
/// `Error(actor.InitFailed(message))` when the server cannot listen on the
/// port, for example when another process uses it. The message names the port.
///
/// ## Example
///
/// ### Start, use and stop the server <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/test/snippets/programmatic_control.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_mock_server/server.{type ServerHandle, start, stop}
/// import gleam/int.{to_string}
/// import gleam/result.{map_error, try}
/// import gleam/string.{inspect}
/// import snippets/http_helper.{get}
///
/// pub fn fetch_text(port: Int) -> Result(#(Int, String), String) {
///   // Start server
///   use handle <- try(start_server(port))
///
///   // Use server
///   let response = get("http://localhost:" <> to_string(port) <> "/text")
///
///   // Stop server
///   stop(handle)
///   response
/// }
///
/// fn start_server(port: Int) -> Result(ServerHandle, String) {
///   start(port)
///   |> map_error(inspect)
/// }
/// ```
///
/// ## See Also
///
/// - `start_with_config` to serve only your own routes
/// - `stop`
pub fn start(port: Int) -> Result(ServerHandle, StartError) {
  start_server(port, BuiltInEndpoints)
}

/// Starts the built-in endpoints on localhost over TLS. A client can
/// negotiate HTTP/2 or HTTP/1.1. Supply paths to a PEM certificate chain
/// and private key. The client must trust the issuing authority.
/// Stop the returned handle after the test, just as for `start`.
///
/// ### Start a secure mock server <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/test/snippets/secure_server.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_mock_server/server.{type ServerHandle, start_with_tls}
/// import gleam/otp/actor.{type StartError}
///
/// pub fn start_secure_mock(
///   port: Int,
///   certificate: String,
///   key: String,
/// ) -> Result(ServerHandle, StartError) {
///   start_with_tls(port, certificate: certificate, key: key)
/// }
/// ```
pub fn start_with_tls(
  port: Int,
  certificate certificate: String,
  key key: String,
) -> Result(ServerHandle, StartError) {
  let builder = new(handle_request(BuiltInEndpoints, _))
  use secure <- try(
    apply_tls(fn() { with_tls(builder, certfile: certificate, keyfile: key) })
    |> map_error(InitFailed),
  )
  start_listener(port, secure)
}

/// Starts the mock server with your own routes on a port.
///
/// In this mode the server has no built-in endpoints: the routes in `config`
/// are the only ones. Use it when a test needs a fixed upstream, for example
/// a proxy test that needs a status and body for each path.
///
/// The routes are checked in list order, and the first route that matches
/// wins. A route matches when its path matches (`Exact` or `Prefix`) and its
/// method is `None` or the method that the request sent, for example
/// `Some(http.Other("PURGE"))` for a PURGE request. When no route matches, the
/// response is status 404 with the body `Not found`. HEAD and OPTIONS
/// requests go to the routes as every other method does. The answer to HEAD
/// has the headers of the route and no body.
///
/// ## Parameters
///
/// - `port`: The TCP port to listen on.
/// - `config`: The routes, in the order to check them.
///
/// ## Returns
///
/// `Ok` with a `ServerHandle`. Give it to `stop` to stop the server.
///
/// ## Errors
///
/// `Error(actor.InitFailed(message))` when the server cannot listen on the
/// port, for example when another process uses it.
///
/// ## Example
///
/// ### Start with one prefix route <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/test/snippets/config_mode_prefix.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_mock_server/config.{type MockRoute, MockRoute, Prefix}
/// import dream_mock_server/server.{type ServerHandle, start_with_config}
/// import gleam/option.{None}
/// import gleam/otp/actor.{type StartError}
///
/// /// One route: path /v1/chat/completions (prefix match), any method, 200 + JSON body
/// pub fn chat_completion_routes() -> List(MockRoute) {
///   [
///     MockRoute(
///       path: "/v1/chat/completions",
///       path_match: Prefix,
///       method: None,
///       status: 200,
///       body: "{\"choices\":[{\"message\":{\"content\":\"\"}}]}",
///     ),
///   ]
/// }
///
/// pub fn start_chat_mock(port: Int) -> Result(ServerHandle, StartError) {
///   // Point your proxy or client at http://localhost:<port>,
///   // then call server.stop(handle).
///   start_with_config(port, chat_completion_routes())
/// }
/// ```
///
/// ## See Also
///
/// - `dream_mock_server/config.MockRoute`
/// - `start` for the built-in endpoints
pub fn start_with_config(
  port: Int,
  config: List(MockRoute),
) -> Result(ServerHandle, StartError) {
  start_server(port, ConfiguredRoutes(config))
}

/// Stops a server that `start` or `start_with_config` started.
///
/// The function returns when the server is down and its port is closed. It is
/// safe to call it again with the same handle: a second call does nothing.
///
/// ## Parameters
///
/// - `handle`: The handle that `start` or `start_with_config` returned.
///
/// ## Returns
///
/// `Nil`.
///
/// ## Example
///
/// ### Start, use and stop the server <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/test/snippets/programmatic_control.gleam"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>
///
/// ```gleam
/// import dream_mock_server/server.{type ServerHandle, start, stop}
/// import gleam/int.{to_string}
/// import gleam/result.{map_error, try}
/// import gleam/string.{inspect}
/// import snippets/http_helper.{get}
///
/// pub fn fetch_text(port: Int) -> Result(#(Int, String), String) {
///   // Start server
///   use handle <- try(start_server(port))
///
///   // Use server
///   let response = get("http://localhost:" <> to_string(port) <> "/text")
///
///   // Stop server
///   stop(handle)
///   response
/// }
///
/// fn start_server(port: Int) -> Result(ServerHandle, String) {
///   start(port)
///   |> map_error(inspect)
/// }
/// ```
pub fn stop(handle: ServerHandle) -> Nil {
  stop_supervisor(handle.supervisor)
}

fn start_server(port: Int, mode: Mode) -> Result(ServerHandle, StartError) {
  start_listener(port, new(handle_request(mode, _)))
}

fn start_listener(port, builder) {
  case is_port_in_use(port) {
    True -> Error(port_in_use_error(port))
    False ->
      builder
      |> bind("localhost")
      |> mist.port(port)
      |> mist.start
      |> map(fn(started) { ServerHandle(supervisor: started.pid) })
  }
}

fn port_in_use_error(port: Int) -> StartError {
  InitFailed(
    "Port "
    <> to_string(port)
    <> " already in use on localhost. Stop the process using that port or choose a different one.",
  )
}

@external(erlang, "dream_mock_server_ffi", "port_in_use")
fn is_port_in_use(port: Int) -> Bool

@external(erlang, "dream_mock_server_ffi", "stop_supervisor")
fn stop_supervisor(supervisor: Pid) -> Nil

/// The transport raises when a PEM file cannot be opened.
@external(erlang, "dream_mock_server_ffi", "apply_tls")
fn apply_tls(configure: fn() -> Builder(a, b)) -> Result(Builder(a, b), String)
