import dream_mock_server/views/index_view.{format_index}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/routes.{built_in_request_lines}
import gleam/list.{filter, map}
import gleam/string.{split, starts_with, trim}

pub fn tests() -> TestSuite {
  describe("Published endpoint inventory", [
    group("table", [
      it("has the 40 built-in endpoints in route order", fn() {
        // Act
        let request_lines =
          format_index() |> split("\n") |> filter(is_endpoint) |> map(trim)

        // Assert
        request_lines
        |> should
        |> be_equal(built_in_request_lines())
        |> or_fail_with("Expected the 40 built-in endpoints")
      }),
    ]),
  ])
}

fn is_endpoint(line: String) -> Bool {
  starts_with(line, "  ") && !starts_with(line, "   ")
}
