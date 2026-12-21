import dream_mock_server/views/index_view.{format_index}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/request.{create_request}
import fixtures/response.{json_response, text_response}
import fixtures/wire.{fetch}
import gleam/http.{Get}

pub fn tests() -> TestSuite {
  describe("HTTP path", [
    group("path", [
      it("status parameter", fn() {
        // Arrange
        let request = create_request(Get, "/status/404")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(404, "{\"status\":404}"))
        |> or_fail_with("Expected status parameter")
      }),
      it("status without empty segments", fn() {
        // Arrange
        let request = create_request(Get, "/status//404/")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(404, "{\"status\":404}"))
        |> or_fail_with("Expected status without empty segments")
      }),
      it("index for root", fn() {
        // Arrange
        let request = create_request(Get, "/")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, format_index()))
        |> or_fail_with("Expected index for root")
      }),
      it("one file extension removed", fn() {
        // Arrange
        let request = create_request(Get, "/text.json")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected one file extension removed")
      }),
      it("plain literal", fn() {
        // Arrange
        let request = create_request(Get, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected plain literal")
      }),
      it("two dots kept", fn() {
        // Arrange
        let request = create_request(Get, "/text.a.b")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected two dots kept")
      }),
    ]),
  ])
}
