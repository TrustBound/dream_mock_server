//// Tests of the standalone entry point. It listens on the fixed port 3004.
////
//// The test runs the `standalone_main` snippet. It is the only test of this
//// suite that uses port 3004. The suites run one after the other, so the
//// tests of `guides/run_the_server_test` on the same port can't collide
//// with it.

import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/http.{get_when_ready, url}
import gleam/erlang/process.{kill}
import snippets/standalone_main.{start_in_background}

pub fn tests() -> TestSuite {
  describe("standalone", [
    group("main", [
      it("serves the built-in endpoints on port 3004", fn() {
        // Arrange
        let server_process = start_in_background()

        // Act
        let response = get_when_ready(url(3004, "/text"), 100)
        kill(server_process)

        // Assert
        response
        |> should
        |> be_equal(Ok(#(200, "Hello, World!")))
        |> or_fail_with("Expected 200 with Hello, World! on port 3004")
      }),
    ]),
  ])
}
