//// Reads the chunks of an interrupted response body.

import gleam/list.{length}

import dream_test/types.{
  type MatchResult, AssertionFailure, CustomMatcherFailure, MatchFailed, MatchOk,
}
import fixtures/response.{type Body, type Response, Dropped}
import gleam/option.{Some}

/// Reads the `count` chunks of the `Dropped` body of a response.
/// Use it for a stream that fails after its first chunks. Fails when the
/// body is not a `Dropped`.
pub fn take_stream_chunks(
  result: MatchResult(Response),
  count: Int,
) -> MatchResult(List(BitArray)) {
  case result {
    MatchFailed(failure) -> MatchFailed(failure)
    MatchOk(response) -> take_from_body(response.body, count)
  }
}

fn take_from_body(body: Body, count: Int) -> MatchResult(List(BitArray)) {
  case body {
    Dropped(chunks) -> check_count(chunks, count)
    _not_dropped -> not_dropped_failure()
  }
}

fn not_dropped_failure() -> MatchResult(List(BitArray)) {
  MatchFailed(AssertionFailure(
    operator: "take_stream_chunks",
    message: "Expected a Dropped body",
    payload: Some(CustomMatcherFailure(
      actual: "Body that is not a Dropped",
      description: "Body is not a Dropped",
    )),
  ))
}

fn check_count(
  chunks: List(BitArray),
  count: Int,
) -> MatchResult(List(BitArray)) {
  case length(chunks) == count {
    True -> MatchOk(chunks)
    False -> not_dropped_failure()
  }
}
