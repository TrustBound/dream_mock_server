import dream_mock_server/compression.{bytes_to_deflate, bytes_to_gzip}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/request.{Request, create_request}
import fixtures/response.{
  Bytes, Response, create_redirect_response, json_response, text_response,
}
import fixtures/wire.{fetch}
import gleam/http.{Delete, Get, Patch, Post, Put}
import gleam/option.{Some}
import gleam/string.{repeat}

pub fn tests() -> TestSuite {
  describe("HTTP response bodies", [
    get_tests(),
    post_tests(),
    put_tests(),
    patch_tests(),
    delete_tests(),
    status_tests(),
    simple_endpoint_tests(),
    content_type_tests(),
    compression_endpoint_tests(),
    raw_body_endpoint_tests(),
    echo_accept_encoding_tests(),
    redirect_tests(),
  ])
}

fn get_tests() {
  group("get", [
    it("returns the path and query as JSON", fn() {
      // Arrange
      let request = Request(..create_request(Get, "/get"), query: Some("a=1"))

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"method\":\"GET\",\"url\":\"/get\",\"query\":\"a=1\",\"headers\":[]}",
      ))
      |> or_fail_with("Expected 200 with the GET echo JSON")
    }),
  ])
}

fn post_tests() {
  group("post", [
    it("returns 201 with the text body echoed as JSON", fn() {
      // Arrange
      let request =
        Request(..create_request(Post, "/post"), body: <<
          "hi":utf8,
        >>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        201,
        "{\"method\":\"POST\",\"url\":\"/post\",\"data\":\"hi\"}",
      ))
      |> or_fail_with("Expected 201 with the POST echo JSON")
    }),
    it("returns 400 when the body is not UTF-8 text", fn() {
      // Arrange
      let request = Request(..create_request(Post, "/post"), body: <<255, 254>>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        400,
        "{\"error\":\"Request body is not UTF-8 text\"}",
      ))
      |> or_fail_with("Expected 400 for a body that is not UTF-8")
    }),
  ])
}

fn put_tests() {
  group("put", [
    it("returns 200 with the text body echoed as JSON", fn() {
      // Arrange
      let request = Request(..create_request(Put, "/put"), body: <<"hi":utf8>>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"method\":\"PUT\",\"url\":\"/put\",\"data\":\"hi\"}",
      ))
      |> or_fail_with("Expected 200 with the PUT echo JSON")
    }),
    it("returns 400 when the body is not UTF-8 text", fn() {
      // Arrange
      let request = Request(..create_request(Put, "/put"), body: <<255, 254>>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        400,
        "{\"error\":\"Request body is not UTF-8 text\"}",
      ))
      |> or_fail_with("Expected 400 for a body that is not UTF-8")
    }),
  ])
}

fn patch_tests() {
  group("patch", [
    it("returns 200 with the text body echoed as JSON", fn() {
      // Arrange
      let request =
        Request(..create_request(Patch, "/patch"), body: <<
          "hi":utf8,
        >>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"method\":\"PATCH\",\"url\":\"/patch\",\"data\":\"hi\"}",
      ))
      |> or_fail_with("Expected 200 with the PATCH echo JSON")
    }),
    it("returns 400 when the body is not UTF-8 text", fn() {
      // Arrange
      let request =
        Request(..create_request(Patch, "/patch"), body: <<
          255,
          254,
        >>)

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        400,
        "{\"error\":\"Request body is not UTF-8 text\"}",
      ))
      |> or_fail_with("Expected 400 for a body that is not UTF-8")
    }),
  ])
}

fn delete_tests() {
  group("delete", [
    it("returns 200 with the method and path as JSON", fn() {
      // Arrange
      let request = create_request(Delete, "/delete")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"method\":\"DELETE\",\"url\":\"/delete\"}",
      ))
      |> or_fail_with("Expected 200 with the DELETE JSON")
    }),
  ])
}

fn status_tests() {
  group("status", [
    it("returns the status code of the last path segment", fn() {
      // Arrange
      let request = create_request(Get, "/status/418")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(418, "{\"status\":418}"))
      |> or_fail_with("Expected 418 with the status JSON")
    }),
    it("returns 400 when the last path segment is not an integer", fn() {
      // Arrange
      let request = create_request(Get, "/status/abc")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(400, "{\"error\":\"code must be an integer\"}"))
      |> or_fail_with("Expected 400 for a code that is not an integer")
    }),
    it("ignores a file extension on the code", fn() {
      // Arrange
      let request = create_request(Get, "/status/418.json")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(418, "{\"status\":418}"))
      |> or_fail_with("Expected 418 with the status JSON")
    }),
  ])
}

fn simple_endpoint_tests() {
  group("simple endpoints", [
    it("json_endpoint returns the simple JSON object", fn() {
      // Arrange
      let request = create_request(Get, "/json")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"message\":\"Hello, World!\",\"success\":true}",
      ))
      |> or_fail_with("Expected 200 with the simple JSON")
    }),
    it("text returns Hello, World! as plain text", fn() {
      // Arrange
      let request = create_request(Get, "/text")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, "Hello, World!"))
      |> or_fail_with("Expected 200 with Hello, World!")
    }),
    it("uuid returns the fixed UUID as JSON", fn() {
      // Arrange
      let request = create_request(Get, "/uuid")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(json_response(
        200,
        "{\"uuid\":\"123e4567-e89b-12d3-a456-426614174000\"}",
      ))
      |> or_fail_with("Expected 200 with the UUID JSON")
    }),
    it("large returns 20,000 copies of one line", fn() {
      // Arrange
      let request = create_request(Get, "/large")
      let line = "This is a repeated line to create a large response body.\n"

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, repeat(line, 20_000)))
      |> or_fail_with("Expected 200 with the large body")
    }),
    it("empty returns an empty text body", fn() {
      // Arrange
      let request = create_request(Get, "/empty")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, ""))
      |> or_fail_with("Expected 200 with an empty body")
    }),
    it("slow returns Slow response after its delay", fn() {
      // Arrange
      let request = create_request(Get, "/slow")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, "Slow response"))
      |> or_fail_with("Expected 200 with Slow response")
    }),
  ])
}

fn content_type_tests() {
  group("content_type", [
    it("returns the Content-Type of the request", fn() {
      // Arrange
      let request =
        Request(..create_request(Post, "/content-type"), headers: [
          #("content-type", "application/xml"),
        ])

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, "application/xml"))
      |> or_fail_with("Expected 200 with the request Content-Type")
    }),
    it("returns an empty body when the request has no Content-Type", fn() {
      // Arrange
      let request = create_request(Post, "/content-type")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, ""))
      |> or_fail_with("Expected 200 with an empty body")
    }),
  ])
}

fn compression_endpoint_tests() {
  group("compression endpoints", [
    it("gzip returns Hello, World! gzip-compressed", fn() {
      // Arrange
      let request = create_request(Get, "/gzip")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 200,
        headers: [
          #("content-type", "text/plain"),
          #("content-encoding", "gzip"),
        ],
        body: Bytes(bytes_to_gzip(<<"Hello, World!":utf8>>)),
      ))
      |> or_fail_with("Expected the gzip response")
    }),
    it("deflate returns Hello, World! deflate-compressed", fn() {
      // Arrange
      let request = create_request(Get, "/deflate")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 200,
        headers: [
          #("content-type", "text/plain"),
          #("content-encoding", "deflate"),
        ],
        body: Bytes(bytes_to_deflate(<<"Hello, World!":utf8>>)),
      ))
      |> or_fail_with("Expected the deflate response")
    }),
    it("identity returns plain text with Content-Encoding identity", fn() {
      // Arrange
      let request = create_request(Get, "/identity")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 200,
        headers: [
          #("content-type", "text/plain; charset=utf-8"),
          #("content-encoding", "identity"),
        ],
        body: Bytes(<<"Hello, World!":utf8>>),
      ))
      |> or_fail_with("Expected the identity response")
    }),
    it("unknown_encoding returns raw text with Content-Encoding br", fn() {
      // Arrange
      let request = create_request(Get, "/unknown-encoding")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 200,
        headers: [
          #("content-type", "text/plain; charset=utf-8"),
          #("content-encoding", "br"),
        ],
        body: Bytes(<<"raw-uncompressed-bytes":utf8>>),
      ))
      |> or_fail_with("Expected the br response")
    }),
    it("corrupted_gzip returns bytes that are not gzip", fn() {
      // Arrange
      let request = create_request(Get, "/corrupted-gzip")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 200,
        headers: [
          #("content-type", "text/plain"),
          #("content-encoding", "gzip"),
        ],
        body: Bytes(<<"this is not valid gzip data at all":utf8>>),
      ))
      |> or_fail_with("Expected the corrupted gzip response")
    }),
  ])
}

fn raw_body_endpoint_tests() {
  group("non_utf8_error", [
    it("returns 400 with a body that is not UTF-8", fn() {
      // Arrange
      let request = create_request(Get, "/non-utf8-error")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(Response(
        status: 400,
        headers: [#("content-type", "text/plain")],
        body: Bytes(<<"Error: ":utf8, 192, 193, 254, 255>>),
      ))
      |> or_fail_with("Expected 400 with the bytes that are not UTF-8")
    }),
  ])
}

fn echo_accept_encoding_tests() {
  group("echo_accept_encoding", [
    it("returns the Accept-Encoding header of any letter case", fn() {
      // Arrange
      let request =
        Request(..create_request(Get, "/echo-accept-encoding"), headers: [
          #("accept-encoding", "gzip, deflate"),
        ])

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, "gzip, deflate"))
      |> or_fail_with("Expected 200 with the Accept-Encoding value")
    }),
    it("returns an empty body when there is no Accept-Encoding", fn() {
      // Arrange
      let request = create_request(Get, "/echo-accept-encoding")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(text_response(200, ""))
      |> or_fail_with("Expected 200 with an empty body")
    }),
  ])
}

fn redirect_tests() {
  group("redirects", [
    it("GET /redirect/301 returns 301 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/301")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(301, "/text"))
      |> or_fail_with("Expected 301 to /text")
    }),
    it("GET /redirect/302 returns 302 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/302")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(302, "/text"))
      |> or_fail_with("Expected 302 to /text")
    }),
    it("GET /redirect/303 returns 303 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/303")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(303, "/text"))
      |> or_fail_with("Expected 303 to /text")
    }),
    it("GET /redirect/307 returns 307 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/307")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(307, "/text"))
      |> or_fail_with("Expected 307 to /text")
    }),
    it("GET /redirect/308 returns 308 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/308")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(308, "/text"))
      |> or_fail_with("Expected 308 to /text")
    }),
    it("GET /redirect/chain returns 302 to /redirect/chain/2", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/chain")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(302, "/redirect/chain/2"))
      |> or_fail_with("Expected 302 to /redirect/chain/2")
    }),
    it("GET /redirect/chain/2 returns 302 to /text", fn() {
      // Arrange
      let request = create_request(Get, "/redirect/chain/2")

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(302, "/text"))
      |> or_fail_with("Expected 302 to /text")
    }),
    it("GET /redirect/absolute returns 302 to /text on the Host header", fn() {
      // Arrange
      let request =
        Request(..create_request(Get, "/redirect/absolute"), headers: [
          #("host", "example.test:8080"),
        ])

      // Act
      let response = fetch(request)

      // Assert
      response
      |> should
      |> be_equal(create_redirect_response(302, "http://example.test:8080/text"))
      |> or_fail_with("Expected 302 to the Host of the request")
    }),
    it(
      "GET /redirect/absolute preserves a localhost port in the Host header",
      fn() {
        // Arrange
        let request =
          Request(..create_request(Get, "/redirect/absolute"), headers: [
            #("host", "localhost:9876"),
          ])

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(302, "http://localhost:9876/text"))
        |> or_fail_with("Expected 302 to localhost:9876")
      },
    ),
  ])
}
