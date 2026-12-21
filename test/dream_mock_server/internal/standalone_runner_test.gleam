//// Tests of the runner behind `standalone.main`, on free ports.

import dream_mock_server/internal/standalone_runner.{serve_forever}
import dream_mock_server/server.{start, stop}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/http.{get_when_ready, url}
import fixtures/port
import gleam/erlang/process.{
  type Down, Abnormal, ProcessDown, kill, new_selector, select_specific_monitor,
  selector_receive, spawn_unlinked,
}

pub fn tests() -> TestSuite {
  describe("dream_mock_server/internal/standalone_runner", [
    group("serve_forever", [
      it("serves the built-in endpoints on the port", fn() {
        // Arrange
        let port = port.free_port()
        let runner = spawn_unlinked(fn() { serve_forever(port) })

        // Act
        let response = get_when_ready(url(port, "/text"), 100)
        kill(runner)

        // Assert
        response
        |> should
        |> be_equal(Ok(#(200, "Hello, World!")))
        |> or_fail_with("Expected 200 with Hello, World!")
      }),
      it("stops its process with an error when the port is in use", fn() {
        // Arrange
        let port = port.free_port()
        let assert Ok(handle) = start(port)
        let runner = spawn_unlinked(fn() { serve_forever(port) })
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
    ProcessDown(reason: Abnormal(_reason), ..) -> True
    _other_down -> False
  }
}
