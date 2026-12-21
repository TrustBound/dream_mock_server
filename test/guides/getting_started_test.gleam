//// Tests for the getting started guide (docs/guides/getting-started.md).
//// Each test runs a snippet against a local mock server. A test of an
//// output block compares the real value with the output file that the
//// guide shows.

import dream_mock_server/server.{start, stop}
import dream_mock_server/views/api_view.{post_to_json}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, it}
import fixtures/http.{get}
import fixtures/output_file.{read}
import gleam/erlang/process.{new_subject, receive, send, sleep, spawn}
import gleam/result.{is_error, map}
import gleam/string.{inspect}
import snippets/guide_getting_started_greeting.{RequestFailed, fetch_greeting}
import snippets/guide_getting_started_post_json.{note_json, post_json}
import snippets/programmatic_mode.{with_mock_server}

const refused =
  "FailedToConnect(Posix(\"econnrefused\"), Posix(\"econnrefused\"))"

pub fn tests() -> TestSuite {
  describe("getting started guide", [
    it("step 2: with_mock_server runs fetch_greeting against /text", fn() {
      // Act
      let outcome = with_mock_server(19_831, fetch_greeting)

      // Assert
      Ok(
        "with_mock_server(19831, fetch_greeting)\n  -> "
        <> inspect(outcome)
        <> "\n",
      )
      |> should
      |> be_equal(read("guide_getting_started_with_mock_server"))
      |> or_fail_with("Expected the greeting of the output file")
    }),
    it("step 2: with_mock_server reports a port that is in use", fn() {
      // Arrange
      let assert Ok(first) = start(19_832)

      // Act
      let outcome = with_mock_server(19_832, fetch_greeting)
      stop(first)

      // Assert
      Ok(
        "with_mock_server(19832, fetch_greeting)\n  -> "
        <> inspect(outcome)
        <> "\n",
      )
      |> should
      |> be_equal(read("guide_getting_started_port_in_use"))
      |> or_fail_with("Expected the port in use error of the output file")
    }),
    it("failures: fetch_greeting with no server reports the refusal", fn() {
      // Act
      let greeting = fetch_greeting("http://localhost:19833")

      // Assert
      Ok(inspect(greeting) <> "\n")
      |> should
      |> be_equal(read("guide_getting_started_no_server"))
      |> or_fail_with("Expected the refusal of the output file")
    }),
    it("pitfalls: the server stops when its starting process exits", fn() {
      // Arrange
      let started = new_subject()
      spawn(fn() { send(started, start(19_834)) })
      let assert Ok(Ok(_handle)) = receive(started, 5000)
      // The server shuts down after the starting process exits. A request
      // during the shutdown can get a closed connection, which makes
      // gleam_httpc raise, so wait with a client that returns every
      // failure as an Error.
      let assert Error("econnrefused") =
        get_until_refused("http://localhost:19834/text", 100)

      // Act
      let greeting = fetch_greeting("http://localhost:19834")

      // Assert
      greeting
      |> should
      |> be_equal(Error(RequestFailed(refused)))
      |> or_fail_with("Expected the server to stop with its process")
    }),
    it("step 3: post_json gets the echo of the note", fn() {
      // Arrange
      let assert Ok(mock) = start(19_875)

      // Act
      let posted =
        post_json("http://localhost:19875/post", note_json("Buy milk"))
      stop(mock)

      // Assert
      posted
      |> map(fn(answer) { #(answer.0, answer.1 <> "\n") })
      |> should
      |> be_equal(
        read("guide_getting_started_note_echo")
        |> map(fn(body) { #(201, body) }),
      )
      |> or_fail_with("Expected status 201 and the echo of the output file")
    }),
    it("step 3: api_view builds the echo of the note", fn() {
      // Act
      let body = post_to_json("/post", "{\"text\":\"Buy milk\"}")

      // Assert
      Ok(body <> "\n")
      |> should
      |> be_equal(read("guide_getting_started_note_echo"))
      |> or_fail_with("Expected the echo body of the output file")
    }),
    it("pitfalls: the server does not listen on the IPv6 loopback", fn() {
      // Arrange
      let assert Ok(mock) = start(19_835)

      // Act
      let failed = get("http://[::1]:19835/text") |> is_error
      stop(mock)

      // Assert
      failed
      |> should
      |> be_equal(True)
      |> or_fail_with("Expected the IPv6 request to fail")
    }),
  ])
}

/// Sends GET requests until the connection is refused, at most `attempts`
/// times, 50 ms apart. Returns the last result.
fn get_until_refused(
  url: String,
  attempts: Int,
) -> Result(#(Int, String), String) {
  let response = get(url)
  case response == Error("econnrefused") {
    True -> response
    False -> get_next_response(url, attempts, response)
  }
}

fn get_next_response(
  url: String,
  attempts: Int,
  response: Result(#(Int, String), String),
) -> Result(#(Int, String), String) {
  case attempts > 1 {
    False -> response
    True -> {
      sleep(50)
      get_until_refused(url, attempts - 1)
    }
  }
}
