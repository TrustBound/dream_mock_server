import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/request.{Request, create_request}
import fixtures/response.{json_response, text_response}
import fixtures/wire.{fetch, fetch_headers}
import gleam/http.{Get, Post}
import gleam/option.{Some}

pub fn tests() -> TestSuite {
  describe("HTTP message", [
    group("message", [
      it("echo of method, path and body", fn() {
        // Arrange
        let request =
          Request(..create_request(Post, "/post"), body: <<"payload":utf8>>)

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          201,
          "{\"method\":\"POST\",\"url\":\"/post\",\"data\":\"payload\"}",
        ))
        |> or_fail_with("Expected echo of method, path and body")
      }),
      it("case-insensitive header lookup", fn() {
        // Arrange
        let request =
          Request(..create_request(Get, "/echo-accept-encoding"), headers: [
            #("AcCePt-EnCoDiNg", "gzip"),
          ])

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "gzip"))
        |> or_fail_with("Expected case-insensitive header lookup")
      }),
      it("empty echo when the header is absent", fn() {
        // Arrange
        let request = create_request(Get, "/echo-accept-encoding")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, ""))
        |> or_fail_with("Expected empty echo when the header is absent")
      }),
      it("UTF-8 text content type", fn() {
        // Arrange
        let request = create_request(Get, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected UTF-8 text content type")
      }),
      it("UTF-8 JSON content type and query", fn() {
        // Arrange
        let request = Request(..create_request(Get, "/get"), query: Some("b=1"))

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          200,
          "{\"method\":\"GET\",\"url\":\"/get\",\"query\":\"b=1\",\"headers\":[]}",
        ))
        |> or_fail_with("Expected UTF-8 JSON content type and query")
      }),
      it("stream content type", fn() {
        // Arrange
        let request = create_request(Get, "/stream/binary")

        // Act
        let response = fetch_headers(request).headers

        // Assert
        response
        |> should
        |> be_equal([#("content-type", "application/octet-stream")])
        |> or_fail_with("Expected stream content type")
      }),
    ]),
  ])
}
