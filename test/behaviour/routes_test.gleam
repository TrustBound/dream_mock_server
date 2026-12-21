import dream_mock_server/compression.{bytes_to_deflate, bytes_to_gzip}
import dream_mock_server/config.{Exact, MockRoute, Prefix}
import dream_mock_server/views/index_view.{format_index}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/request.{Request, create_request}
import fixtures/response.{
  Bytes, Response, create_redirect_response, json_response, text_response,
}
import fixtures/routes.{built_in_request_lines}
import fixtures/wire.{fetch, fetch_from, fetch_headers, send_oversized}
import gleam/http.{
  Connect, Delete, Get, Head, Options, Other, Patch, Post, Put, Trace,
  parse_method,
}
import gleam/list.{filter}
import gleam/option.{None, Some}
import gleam/string.{repeat, replace, split}

pub fn tests() -> TestSuite {
  describe("HTTP routing", [
    group("built-in endpoints", [
      it("GET / contract", fn() {
        // Arrange
        let request = create_request(Get, "/")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, format_index()))
        |> or_fail_with("Expected GET / contract")
      }),
      it("GET /get contract", fn() {
        // Arrange
        let request = create_request(Get, "/get")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          200,
          "{\"method\":\"GET\",\"url\":\"/get\",\"query\":\"\",\"headers\":[]}",
        ))
        |> or_fail_with("Expected GET /get contract")
      }),
      it("POST /post contract", fn() {
        // Arrange
        let request = create_request(Post, "/post")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          201,
          "{\"method\":\"POST\",\"url\":\"/post\",\"data\":\"\"}",
        ))
        |> or_fail_with("Expected POST /post contract")
      }),
      it("POST /content-type contract", fn() {
        // Arrange
        let request = create_request(Post, "/content-type")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, ""))
        |> or_fail_with("Expected POST /content-type contract")
      }),
      it("PUT /put contract", fn() {
        // Arrange
        let request = create_request(Put, "/put")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          200,
          "{\"method\":\"PUT\",\"url\":\"/put\",\"data\":\"\"}",
        ))
        |> or_fail_with("Expected PUT /put contract")
      }),
      it("PATCH /patch contract", fn() {
        // Arrange
        let request = create_request(Patch, "/patch")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(
          200,
          "{\"method\":\"PATCH\",\"url\":\"/patch\",\"data\":\"\"}",
        ))
        |> or_fail_with("Expected PATCH /patch contract")
      }),
      it("DELETE /delete contract", fn() {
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
        |> or_fail_with("Expected DELETE /delete contract")
      }),
      it("GET /json contract", fn() {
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
        |> or_fail_with("Expected GET /json contract")
      }),
      it("GET /text contract", fn() {
        // Arrange
        let request = create_request(Get, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected GET /text contract")
      }),
      it("GET /uuid contract", fn() {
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
        |> or_fail_with("Expected GET /uuid contract")
      }),
      it("GET /status/418 contract", fn() {
        // Arrange
        let request = create_request(Get, "/status/418")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(json_response(418, "{\"status\":418}"))
        |> or_fail_with("Expected GET /status/418 contract")
      }),
      it("GET /large contract", fn() {
        // Arrange
        let request = create_request(Get, "/large")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(
          200,
          repeat(
            "This is a repeated line to create a large response body.\n",
            20_000,
          ),
        ))
        |> or_fail_with("Expected GET /large contract")
      }),
      it("GET /empty contract", fn() {
        // Arrange
        let request = create_request(Get, "/empty")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, ""))
        |> or_fail_with("Expected GET /empty contract")
      }),
      it("GET /slow contract", fn() {
        // Arrange
        let request = create_request(Get, "/slow")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Slow response"))
        |> or_fail_with("Expected GET /slow contract")
      }),
      it("GET /gzip contract", fn() {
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
        |> or_fail_with("Expected GET /gzip contract")
      }),
      it("GET /deflate contract", fn() {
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
        |> or_fail_with("Expected GET /deflate contract")
      }),
      it("GET /identity contract", fn() {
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
        |> or_fail_with("Expected GET /identity contract")
      }),
      it("GET /unknown-encoding contract", fn() {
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
        |> or_fail_with("Expected GET /unknown-encoding contract")
      }),
      it("GET /corrupted-gzip contract", fn() {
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
        |> or_fail_with("Expected GET /corrupted-gzip contract")
      }),
      it("GET /echo-accept-encoding contract", fn() {
        // Arrange
        let request = create_request(Get, "/echo-accept-encoding")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, ""))
        |> or_fail_with("Expected GET /echo-accept-encoding contract")
      }),
      it("GET /non-utf8-error contract", fn() {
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
        |> or_fail_with("Expected GET /non-utf8-error contract")
      }),
      it("GET /redirect/301 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/301")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(301, "/text"))
        |> or_fail_with("Expected GET /redirect/301 contract")
      }),
      it("GET /redirect/302 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/302")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(302, "/text"))
        |> or_fail_with("Expected GET /redirect/302 contract")
      }),
      it("GET /redirect/303 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/303")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(303, "/text"))
        |> or_fail_with("Expected GET /redirect/303 contract")
      }),
      it("GET /redirect/307 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/307")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(307, "/text"))
        |> or_fail_with("Expected GET /redirect/307 contract")
      }),
      it("GET /redirect/308 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/308")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(308, "/text"))
        |> or_fail_with("Expected GET /redirect/308 contract")
      }),
      it("GET /redirect/chain contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/chain")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(302, "/redirect/chain/2"))
        |> or_fail_with("Expected GET /redirect/chain contract")
      }),
      it("GET /redirect/chain/2 contract", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/chain/2")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(create_redirect_response(302, "/text"))
        |> or_fail_with("Expected GET /redirect/chain/2 contract")
      }),
      it("GET /redirect/absolute contract", fn() {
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
        |> or_fail_with("Expected GET /redirect/absolute contract")
      }),
      it("GET /stream/fast contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/fast")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/fast contract")
      }),
      it("GET /stream/slow contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/slow")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/slow contract")
      }),
      it("GET /stream/burst contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/burst")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/burst contract")
      }),
      it("GET /stream/error contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/error")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          500,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/error contract")
      }),
      it("GET /stream/huge contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/huge")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/huge contract")
      }),
      it("GET /stream/drop contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/drop")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/drop contract")
      }),
      it("GET /stream/json contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/json")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "application/json")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/json contract")
      }),
      it("GET /stream/binary contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/binary")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "application/octet-stream")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/binary contract")
      }),
      it("GET /stream/gzip contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/gzip")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain"), #("content-encoding", "gzip")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/gzip contract")
      }),
      it("GET /stream/deflate contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/deflate")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain"), #("content-encoding", "deflate")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/deflate contract")
      }),
      it("GET /stream/unknown-encoding contract", fn() {
        // Arrange
        let request = create_request(Get, "/stream/unknown-encoding")

        // Act
        let response = fetch_headers(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain"), #("content-encoding", "br")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected GET /stream/unknown-encoding contract")
      }),
    ]),
    group("answer with configured routes", [
      it("sends GET requests to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, None, 200, "x")]
        let request = create_request(Get, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the configured response")
      }),
      it("sends POST requests to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, None, 200, "x")]
        let request = create_request(Post, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the configured response")
      }),
      it("sends PUT requests to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, None, 200, "x")]
        let request = create_request(Put, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the configured response")
      }),
      it("sends DELETE requests to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, None, 200, "x")]
        let request = create_request(Delete, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the configured response")
      }),
      it("sends PATCH requests to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, None, 200, "x")]
        let request = create_request(Patch, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the configured response")
      }),
    ]),
    group("answer rules", [
      it("answers 404 for an unknown path and does not read the body", fn() {
        // Arrange
        let request = create_request(Get, "/nope")

        // Act
        let response = send_oversized(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 without a body read")
      }),
      it("answers 400 when the body cannot be read", fn() {
        // Arrange
        let request = create_request(Post, "/post")

        // Act
        let response = send_oversized(request)

        // Assert
        response
        |> should
        |> be_equal(Response(400, [], Bytes(<<>>)))
        |> or_fail_with("Expected 400 with an empty body")
      }),
      it("answers 404 for a method that has no route on the path", fn() {
        // Arrange
        let request = create_request(Post, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 for POST /text")
      }),
      it("answers 404 for HEAD", fn() {
        // Arrange
        let request = create_request(Head, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(Response(
          404,
          [#("content-type", "text/plain; charset=utf-8")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected 404 for HEAD /text")
      }),
      it("answers 404 for TRACE", fn() {
        // Arrange
        let request = create_request(Trace, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 for TRACE /text")
      }),
      it("answers 404 for CONNECT", fn() {
        // Arrange
        let request = create_request(Connect, "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 for CONNECT /text")
      }),
      it("answers 404 for a method that is not standard", fn() {
        // Arrange
        let request = create_request(Other("PURGE"), "/text")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 for PURGE /text")
      }),
      it("matches a path with a file extension on a literal segment", fn() {
        // Arrange
        let request = create_request(Get, "/text.json")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected the GET /text response")
      }),
      it(
        "parses leading double slashes as a URI authority before routing",
        fn() {
          // Arrange
          let request = create_request(Get, "//text/")

          // Act
          let response = fetch(request)

          // Assert
          response
          |> should
          |> be_equal(text_response(200, format_index()))
          |> or_fail_with("Expected the authority followed by the root path")
        },
      ),
      it("ignores empty path segments", fn() {
        // Arrange
        let request = create_request(Get, "/text//")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "Hello, World!"))
        |> or_fail_with("Expected the GET /text response")
      }),
      it("answers 404 for a path with more segments than the route", fn() {
        // Arrange
        let request = create_request(Get, "/redirect/chain/2/3")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 for an extra segment")
      }),
      it("answers 404 for a path with fewer segments than the route", fn() {
        // Arrange
        let request = create_request(Get, "/status")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Route not found"))
        |> or_fail_with("Expected 404 without the code segment")
      }),
    ]),
    group("answer rules in config mode", [
      it("sends HEAD to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Prefix, None, 200, "x")]
        let request = create_request(Head, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(Response(
          200,
          [#("content-type", "text/plain; charset=utf-8")],
          Bytes(<<>>),
        ))
        |> or_fail_with("Expected the answer of the route")
      }),
      it("sends OPTIONS to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/x", Prefix, None, 200, "x")]
        let request = create_request(Options, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "x"))
        |> or_fail_with("Expected the answer of the route")
      }),
      it("sends the root path to the configured routes", fn() {
        // Arrange
        let mode = [MockRoute("/", Exact, None, 200, "root")]
        let request = create_request(Get, "/")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "root"))
        |> or_fail_with("Expected the configured response")
      }),
      it("answers 404 Not found for a TRACE request to a GET route", fn() {
        // Arrange
        let mode = [MockRoute("/x", Exact, Some(Get), 200, "x")]
        let request = create_request(Trace, "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(404, "Not found"))
        |> or_fail_with("Expected 404 Not found")
      }),
      it("matches a PURGE request to a route with the method PURGE", fn() {
        // Arrange
        let mode = [
          MockRoute("/x", Exact, Some(Other("PURGE")), 200, "purged"),
        ]
        let request = create_request(Other("PURGE"), "/x")

        // Act
        let response = fetch_from(request, mode)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, "purged"))
        |> or_fail_with("Expected the PURGE route to answer")
      }),
    ]),
    group("index", [
      it("returns the page of index_view.format_index as text", fn() {
        // Arrange
        let request = create_request(Get, "/")

        // Act
        let response = fetch(request)

        // Assert
        response
        |> should
        |> be_equal(text_response(200, format_index()))
        |> or_fail_with("Expected 200 with the index page")
      }),
    ]),
    group("published endpoint inventory", [
      it("routes every method and path shown in the index", fn() {
        // Arrange
        let lines = built_in_request_lines()

        // Act
        let unanswered = filter(lines, is_unrouted)

        // Assert
        unanswered
        |> should
        |> be_equal([])
        |> or_fail_with("Expected every documented route to respond")
      }),
    ]),
  ])
}

fn is_unrouted(line: String) -> Bool {
  let assert [method, path] = split(line, " ")
  let assert Ok(verb) = parse_method(method)
  let request = create_request(verb, replace(path, ":code", "200"))
  fetch_headers(request).status == 404
}
