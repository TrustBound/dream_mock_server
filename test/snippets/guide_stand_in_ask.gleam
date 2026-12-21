//// Guide: Stand in for a third-party API, step 1
////
//// A client for a chat completion API that takes the base URL of the API.

import gleam/dynamic/decode.{at, list}
import gleam/http.{Post}
import gleam/http/request.{set_body, set_header, set_method, to}
import gleam/httpc.{send}
import gleam/json.{
  type DecodeError, object, parse, preprocessed_array, to_string,
}
import gleam/result.{map_error, replace_error, try}
import gleam/string.{inspect}

pub type ChatError {
  /// The URL is not valid.
  BadUrl(url: String)
  /// The request did not get a response.
  RequestFailed(reason: String)
  /// The API answered with status 429: too many requests.
  RateLimited
  /// The API answered with another status that is not 200.
  ApiError(status: Int, body: String)
  /// The API answered 200, but the body is not the JSON this code expects.
  BadReply(body: String, reason: DecodeError)
  /// The API returned an empty list of choices.
  NoChoices(body: String)
}

/// Sends one question to the chat completion API at `base_url` and returns
/// the text of the first answer.
pub fn ask(
  base_url: String,
  api_key: String,
  question: String,
) -> Result(String, ChatError) {
  let url = base_url <> "/v1/chat/completions"
  use http_request <- try(to(url) |> replace_error(BadUrl(url)))
  let http_request =
    http_request
    |> set_method(Post)
    |> set_header("authorization", "Bearer " <> api_key)
    |> set_header("content-type", "application/json")
    |> set_body(question_json(question))
  use response <- try(
    send(http_request)
    |> map_error(fn(error) { RequestFailed(inspect(error)) }),
  )
  get_answer(response.status, response.body)
}

fn get_answer(status: Int, body: String) -> Result(String, ChatError) {
  case status {
    200 -> first_answer(body)
    429 -> Error(RateLimited)
    status -> Error(ApiError(status: status, body: body))
  }
}

fn question_json(question: String) -> String {
  object([
    #("model", json.string("example-model")),
    #(
      "messages",
      preprocessed_array([
        object([
          #("role", json.string("user")),
          #("content", json.string(question)),
        ]),
      ]),
    ),
  ])
  |> to_string
}

fn first_answer(body: String) -> Result(String, ChatError) {
  let answers_decoder =
    at(["choices"], list(at(["message", "content"], decode.string)))
  use answers <- try(
    parse(body, answers_decoder)
    |> map_error(fn(reason) { BadReply(body, reason) }),
  )
  case answers {
    [answer, ..] -> Ok(answer)
    [] -> Error(NoChoices(body))
  }
}
