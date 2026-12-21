//// The table of the built-in endpoints.
////
//// This table is the one source of the built-in endpoints.
//// `dream_mock_server/internal/http/routes` answers a request with the first
//// entry that matches its method and path, and `GET /` shows the page that
//// `dream_mock_server/views/index_view.format_index` makes from the same
//// entries, in the same order. An endpoint that is not in the table does
//// not exist, and an endpoint in the table is on the page.

import dream_mock_server/internal/endpoints/api_endpoints.{
  deflate, delete, empty, get, gzip, handle_content_type, handle_corrupted_gzip,
  handle_echo_accept_encoding, handle_json_endpoint, handle_non_utf8_error,
  handle_redirect_301, handle_redirect_302, handle_redirect_303,
  handle_redirect_307, handle_redirect_308, handle_redirect_absolute,
  handle_redirect_chain, handle_redirect_chain_2, handle_unknown_encoding,
  identity, large, patch, post, put, slow, status, text, uuid,
}
import dream_mock_server/internal/endpoints/stream_endpoints.{
  handle_stream_binary, handle_stream_burst, handle_stream_deflate,
  handle_stream_drop, handle_stream_error, handle_stream_fast,
  handle_stream_gzip, handle_stream_huge, handle_stream_json, handle_stream_slow,
  handle_stream_unknown_encoding,
}
import dream_mock_server/internal/http/message.{type Request, type Response}
import gleam/http.{type Method, Delete, Get, Patch, Post, Put, method_to_string}
import gleam/list.{map}
import gleam/string.{join}

/// One segment of the path pattern of an endpoint.
pub type Segment {
  /// A segment that must be this text. A request segment with one file
  /// extension also matches it.
  Literal(String)
  /// A segment that matches any text. The page shows it as `:name`.
  Parameter(name: String)
}

/// The heading that an endpoint has on the page of `GET /`.
pub type Group {
  InfoPage
  NonStreaming
  Compression
  Redirect
  Streaming
}

/// What answers the requests of an endpoint.
pub type Handler {
  /// The page of `GET /`. `dream_mock_server/internal/http/routes` makes this
  /// answer, because the page is made from this table.
  ListEndpoints
  /// A function that answers the request.
  Answer(fn(Request) -> Response)
}

/// One built-in endpoint.
pub type BuiltInEndpoint {
  BuiltInEndpoint(
    group: Group,
    method: Method,
    pattern: List(Segment),
    description: String,
    handler: Handler,
  )
}

/// Gives the heading of a group on the page of `GET /`.
///
/// ## Parameters
///
/// - `group`: The group.
///
/// ## Returns
///
/// The heading, without the colon.
pub fn get_group_title(group: Group) -> String {
  case group {
    InfoPage -> "Info Page"
    NonStreaming -> "Non-Streaming Endpoints"
    Compression -> "Compression Endpoints"
    Redirect -> "Redirect Endpoints"
    Streaming -> "Streaming Endpoints"
  }
}

/// Gives the path pattern of an endpoint as text.
///
/// ## Parameters
///
/// - `pattern`: The segments of the pattern.
///
/// ## Returns
///
/// The path, such as `/status/:code`. No segments give `/`.
pub fn format_path_pattern(pattern: List(Segment)) -> String {
  "/" <> join(map(pattern, format_segment), "/")
}

/// Gives the request line of an endpoint, such as `GET /status/:code`.
///
/// ## Parameters
///
/// - `endpoint`: The endpoint.
///
/// ## Returns
///
/// The method and the path pattern, with one space between them.
pub fn format_request_line(endpoint: BuiltInEndpoint) -> String {
  method_to_string(endpoint.method)
  <> " "
  <> format_path_pattern(endpoint.pattern)
}

/// The built-in endpoints, in the order of the route match and of the page.
///
/// ## Returns
///
/// Every built-in endpoint.
pub fn table() -> List(BuiltInEndpoint) {
  [
    BuiltInEndpoint(
      InfoPage,
      Get,
      [],
      "Text page that lists every built-in endpoint",
      ListEndpoints,
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("get")],
      "Path and query as JSON",
      Answer(get),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Post,
      [Literal("post")],
      "Request body as JSON, with status 201",
      Answer(post),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Post,
      [Literal("content-type")],
      "The Content-Type of the request as text",
      Answer(handle_content_type),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Put,
      [Literal("put")],
      "Request body as JSON",
      Answer(put),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Patch,
      [Literal("patch")],
      "Request body as JSON",
      Answer(patch),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Delete,
      [Literal("delete")],
      "Path as JSON",
      Answer(delete),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("json")],
      "A fixed JSON object",
      Answer(handle_json_endpoint),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("text")],
      "Hello, World! as text",
      Answer(text),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("uuid")],
      "A fixed UUID as JSON",
      Answer(uuid),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("status"), Parameter("code")],
      "Status code, with the code as JSON",
      Answer(status),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("large")],
      "A text body of 1,140,000 bytes",
      Answer(large),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("empty")],
      "An empty text body",
      Answer(empty),
    ),
    BuiltInEndpoint(
      NonStreaming,
      Get,
      [Literal("slow")],
      "A short text after 5 seconds",
      Answer(slow),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("gzip")],
      "Hello, World! compressed with gzip",
      Answer(gzip),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("deflate")],
      "Hello, World! compressed with deflate",
      Answer(deflate),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("identity")],
      "Hello, World! with Content-Encoding: identity",
      Answer(identity),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("unknown-encoding")],
      "Text with Content-Encoding: br, not compressed",
      Answer(handle_unknown_encoding),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("corrupted-gzip")],
      "Content-Encoding: gzip with bytes that are not gzip",
      Answer(handle_corrupted_gzip),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("echo-accept-encoding")],
      "The Accept-Encoding of the request as text",
      Answer(handle_echo_accept_encoding),
    ),
    BuiltInEndpoint(
      Compression,
      Get,
      [Literal("non-utf8-error")],
      "Status 400 with a body that is not UTF-8",
      Answer(handle_non_utf8_error),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("301")],
      "Status 301 to /text",
      Answer(handle_redirect_301),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("302")],
      "Status 302 to /text",
      Answer(handle_redirect_302),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("303")],
      "Status 303 to /text",
      Answer(handle_redirect_303),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("307")],
      "Status 307 to /text",
      Answer(handle_redirect_307),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("308")],
      "Status 308 to /text",
      Answer(handle_redirect_308),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("chain")],
      "Status 302 to /redirect/chain/2",
      Answer(handle_redirect_chain),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("chain"), Literal("2")],
      "Status 302 to /text",
      Answer(handle_redirect_chain_2),
    ),
    BuiltInEndpoint(
      Redirect,
      Get,
      [Literal("redirect"), Literal("absolute")],
      "Status 302 to /text as a full URL",
      Answer(handle_redirect_absolute),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("fast")],
      "10 chunks, one each 100 ms",
      Answer(handle_stream_fast),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("slow")],
      "5 chunks, one each 2 s",
      Answer(handle_stream_slow),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("burst")],
      "7 chunks with fixed, different delays (100-500 ms)",
      Answer(handle_stream_burst),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("error")],
      "Status 500 first, then 3 chunks, one each 100 ms",
      Answer(handle_stream_error),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("huge")],
      "100 chunks, one each 10 ms",
      Answer(handle_stream_huge),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("drop")],
      "2 chunks, then the server closes the connection",
      Answer(handle_stream_drop),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("json")],
      "5 JSON objects, one on each line, one each 200 ms",
      Answer(handle_stream_json),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("binary")],
      "256 chunks of binary data, one each 10 ms",
      Answer(handle_stream_binary),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("gzip")],
      "One gzip stream in 6 chunks",
      Answer(handle_stream_gzip),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("deflate")],
      "One deflate stream in 6 chunks",
      Answer(handle_stream_deflate),
    ),
    BuiltInEndpoint(
      Streaming,
      Get,
      [Literal("stream"), Literal("unknown-encoding")],
      "5 chunks with Content-Encoding: br, not compressed",
      Answer(handle_stream_unknown_encoding),
    ),
  ]
}

fn format_segment(segment: Segment) -> String {
  case segment {
    Literal(name) -> name
    Parameter(name) -> ":" <> name
  }
}
