//// Guide: Test how your client handles failures, step 1
////
//// A client function that turns each kind of failure into its own error.

import gleam/bit_array.{to_string}
import gleam/http/request.{set_body, to}
import gleam/http/response.{type Response}
import gleam/httpc.{
  type HttpError, FailedToConnect, InvalidUtf8Response, ResponseTimeout,
  configure, dispatch_bits, timeout,
}
import gleam/result.{map_error, replace_error, try}

pub type FetchError {
  /// The URL is not valid.
  BadUrl(url: String)
  /// Nothing accepts connections at the address.
  Unreachable
  /// The whole response did not arrive within the timeout.
  TimedOut
  /// The server answered with a status outside 2xx.
  Refused(status: Int, body: BitArray)
  /// The body has a content encoding that this code cannot read.
  UnsupportedEncoding(encoding: String)
  /// The body of a 2xx response is not UTF-8 text.
  NotText(body: BitArray)
}

/// Gets the text at `url`, and waits at most `timeout_ms` for the whole
/// response.
pub fn fetch_text(url: String, timeout_ms: Int) -> Result(String, FetchError) {
  use http_request <- try(to(url) |> replace_error(BadUrl(url)))
  use response <- try(
    configure()
    |> timeout(timeout_ms)
    |> dispatch_bits(set_body(http_request, <<>>))
    |> map_error(describe_error),
  )
  use body <- try(check_status(response))
  use body <- try(check_encoding(response, body))
  to_string(body) |> replace_error(NotText(body))
}

fn describe_error(error: HttpError) -> FetchError {
  case error {
    FailedToConnect(..) -> Unreachable
    ResponseTimeout -> TimedOut
    // Only `httpc.dispatch` checks for UTF-8. `dispatch_bits` never does.
    InvalidUtf8Response -> NotText(<<>>)
  }
}

fn check_status(response: Response(BitArray)) -> Result(BitArray, FetchError) {
  case is_success(response.status) {
    True -> Ok(response.body)
    False -> Error(Refused(status: response.status, body: response.body))
  }
}

fn check_encoding(
  response: Response(BitArray),
  body: BitArray,
) -> Result(BitArray, FetchError) {
  case response.get_header(response, "content-encoding") {
    Error(Nil) | Ok("identity") -> Ok(body)
    Ok(encoding) -> Error(UnsupportedEncoding(encoding))
  }
}

fn is_success(status: Int) -> Bool {
  status >= 200 && status < 300
}
