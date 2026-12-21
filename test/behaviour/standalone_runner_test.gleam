//// Tests of the runner behind `standalone.main`, on the standalone port.

import dream_mock_server/server.{start, stop}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/http.{get_when_ready, url}
import gleam/erlang/process.{
  type Down, Abnormal, ProcessDown, kill, new_selector, select_specific_monitor,
  selector_receive, spawn_unlinked,
}
import gleam/otp/actor.{InitFailed}
import standalone.{main}

pub fn tests() -> TestSuite {
  describe("standalone lifecycle", [
    group("main", [
      it("serves the built-in endpoints on the port", fn() {
        // Arrange
        let port = 3004
        let runner = spawn_unlinked(main)

        // Act
        let response = get_when_ready(url(port, "/text"), 100)
        kill(runner)

        // Assert
        response
        |> should
        |> be_equal(Ok(#(200, "Hello, World!")))
        |> or_fail_with("Expected 200 with Hello, World!")
      }),
    ]),
    group("occupied listener", [
      it("stops its process with an error when the port is in use", fn() {
        // Arrange
        let port = 3004
        let assert Ok(handle) = start(port)
        let runner = spawn_unlinked(main)
        let monitor = process.monitor(runner)
        let selector =
          new_selector()
          |> select_specific_monitor(monitor, stopped_with_error)

        // Act
        let result = selector_receive(selector, 5000)
        stop(handle)

        // Assert
        result
        |> should
        |> be_equal(Ok(True))
        |> or_fail_with("Expected the process to stop with an error")
      }),
    ]),
  ])
}

fn stopped_with_error(down: Down) -> Bool {
  case down {
    ProcessDown(reason: Abnormal(reason), ..) ->
      to_bytes(reason)
      == to_bytes(#(
        "The mock server cannot start on port 3004. Check that the port is available.",
        3004,
        InitFailed(
          "Port 3004 already in use on localhost. Stop the process using that port or choose a different one.",
        ),
      ))
    _other_down -> False
  }
}

@external(erlang, "erlang", "term_to_binary")
fn to_bytes(term: a) -> BitArray
