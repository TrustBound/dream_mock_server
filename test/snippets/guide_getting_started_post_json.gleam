//// Guide: Getting started, step 4
////
//// Sends a JSON body with a POST request, to check against the echo
//// endpoints.

import gleam/http.{Post}
import gleam/http/request.{set_body, set_header, set_method, to}
import gleam/httpc.{send}
import gleam/json.{type Json, object, to_string}
import gleam/result.{map_error, replace_error, try}
import gleam/string.{inspect}

/// Sends `body` as JSON to `url` with a POST request. Returns the status and
/// the body of the response.
pub fn post_json(url: String, body: Json) -> Result(#(Int, String), String) {
  use http_request <- try(to(url) |> replace_error("Not a valid URL: " <> url))
  let http_request =
    http_request
    |> set_method(Post)
    |> set_header("content-type", "application/json")
    |> set_body(to_string(body))
  use response <- try(send(http_request) |> map_error(inspect))
  Ok(#(response.status, response.body))
}

/// The JSON of a new note.
pub fn note_json(text: String) -> Json {
  object([#("text", json.string(text))])
}
