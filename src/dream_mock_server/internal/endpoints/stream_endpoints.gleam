//// The streaming endpoints.
////
//// `dream_mock_server/internal/http/routes` sends requests to these functions.
//// Each streaming endpoint returns a `Stream` body that makes its chunks with
//// fixed content and fixed delays, so a test of an HTTP client gets the same
//// chunks in each run. The process that sends the response sleeps between the
//// chunks.

import dream_mock_server/compression.{chunks_to_deflate, chunks_to_gzip}
import dream_mock_server/internal/http/message.{
  type Request, type Response, InterruptedStream, Response, Stream,
  handle_stream_response,
}
import gleam/bit_array.{from_string}
import gleam/erlang/process.{sleep}
import gleam/int
import gleam/json.{object, string}
import gleam/list.{index_map}
import gleam/yielder.{from_list, map, range, to_list}

/// Handles `GET /stream/fast`: streams 10 chunks, one each 100 ms.
///
/// Each chunk is `Chunk N\n` for N from 1 to 10. The stream takes about one
/// second. Use it to check that a client reads a stream.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: text/plain` and a `Stream` body.
pub fn handle_stream_fast(_request: Request) -> Response {
  let stream =
    range(1, 10)
    |> map(create_fast_chunk)

  handle_stream_response(200, stream, "text/plain")
}

/// Handles `GET /stream/slow`: streams 5 chunks, one each 2 seconds.
///
/// Each chunk is `Chunk N\n` for N from 1 to 5. The stream takes about ten
/// seconds. Use it to check the timeouts of a client.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: text/plain` and a `Stream` body.
pub fn handle_stream_slow(_request: Request) -> Response {
  let stream =
    range(1, 5)
    |> map(create_slow_chunk)

  handle_stream_response(200, stream, "text/plain")
}

/// Handles `GET /stream/burst`: streams 7 chunks with different delays.
///
/// Each chunk is `Burst N\n` for N from 1 to 7. The delays before the chunks
/// are always 100, 500, 200, 400, 100, 300 and 200 ms, so the timing is the
/// same in each run. Use it to check how a client buffers a stream.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: text/plain` and a `Stream` body.
pub fn handle_stream_burst(_request: Request) -> Response {
  // Fixed pattern: 7 chunks with varying delays for deterministic testing
  let delays = [100, 500, 200, 400, 100, 300, 200]

  let stream =
    index_map(delays, create_indexed_delay)
    |> from_list
    |> map(create_burst_chunk)

  handle_stream_response(200, stream, "text/plain")
}

/// Handles `GET /stream/error`: streams 3 chunks with status 500.
///
/// Each chunk is `Error test chunk N\n` for N from 1 to 3, one each 100 ms.
/// Use it to check how a client handles an error status on a stream.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 500 with `Content-Type: text/plain` and a `Stream` body.
pub fn handle_stream_error(_request: Request) -> Response {
  let stream =
    range(1, 3)
    |> map(create_error_chunk)

  // Return 500 status with partial content to simulate mid-stream error
  handle_stream_response(500, stream, "text/plain")
}

/// Handles `GET /stream/drop`: streams 2 chunks, then closes the connection.
///
/// The chunks are `Drop chunk 1\n` and `Drop chunk 2\n`, one each 50 ms. The
/// server aborts the chunked response before the terminating zero chunk. Use it to check that a client reports a connection that
/// closes mid-stream.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: text/plain` and a connection that
/// closes immediately after the second chunk.
pub fn handle_stream_drop(_request: Request) -> Response {
  let chunks = range(1, 2) |> map(create_drop_chunk)
  Response(200, [#("content-type", "text/plain")], InterruptedStream(chunks))
}

/// Handles `GET /stream/huge`: streams 100 chunks, one each 10 ms.
///
/// Each chunk is `Huge chunk N\n` for N from 1 to 100. Use it to check memory
/// use and speed when a client reads many chunks.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: text/plain` and a `Stream` body.
pub fn handle_stream_huge(_request: Request) -> Response {
  let stream =
    range(1, 100)
    |> map(create_huge_chunk)

  handle_stream_response(200, stream, "text/plain")
}

/// Handles `GET /stream/json`: streams 5 JSON objects, one on each line.
///
/// Each chunk is `{"event":"chunk","number":N,"message":"JSON event N"}`
/// and a newline, for N from 1 to 5, one each 200 ms.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: application/json` and a `Stream` body.
pub fn handle_stream_json(_request: Request) -> Response {
  let stream =
    range(1, 5)
    |> map(create_json_chunk)

  handle_stream_response(200, stream, "application/json")
}

/// Handles `GET /stream/binary`: streams 256 chunks of binary data.
///
/// For each byte value from 0 to 255, one chunk holds four bytes of that
/// value, one chunk each 10 ms. Use it to check that a client reads bytes
/// that are not text.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with `Content-Type: application/octet-stream` and a `Stream`
/// body.
pub fn handle_stream_binary(_request: Request) -> Response {
  let stream =
    range(0, 255)
    |> map(create_binary_chunk)

  handle_stream_response(200, stream, "application/octet-stream")
}

/// Handles `GET /stream/gzip`: streams one gzip stream in chunks.
///
/// The text `Chunk 1\n` to `Chunk 5\n` is compressed as one gzip stream and
/// sent as 6 chunks, one each 50 ms. Use it to check that a client
/// decompresses a gzip stream chunk by chunk.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with the headers `Content-Type: text/plain` and
/// `Content-Encoding: gzip`, and a `Stream` body.
///
/// ## See Also
///
/// - `dream_mock_server/compression.gzip_compress_chunks`
pub fn handle_stream_gzip(_request: Request) -> Response {
  let plain_chunks =
    range(1, 5)
    |> map(create_plain_chunk)
    |> to_list

  let compressed_chunks = chunks_to_gzip(plain_chunks)

  let stream =
    from_list(compressed_chunks)
    |> map(apply_delay)

  Response(
    status: 200,
    headers: [
      #("content-type", "text/plain"),
      #("content-encoding", "gzip"),
    ],
    body: Stream(stream),
  )
}

/// Handles `GET /stream/deflate`: streams one deflate stream in chunks.
///
/// The text `Chunk 1\n` to `Chunk 5\n` is compressed as one zlib stream and
/// sent as 6 chunks, one each 50 ms.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with the headers `Content-Type: text/plain` and
/// `Content-Encoding: deflate`, and a `Stream` body.
///
/// ## See Also
///
/// - `dream_mock_server/compression.deflate_compress_chunks`
pub fn handle_stream_deflate(_request: Request) -> Response {
  let plain_chunks =
    range(1, 5)
    |> map(create_plain_chunk)
    |> to_list

  let compressed_chunks = chunks_to_deflate(plain_chunks)

  let stream =
    from_list(compressed_chunks)
    |> map(apply_delay)

  Response(
    status: 200,
    headers: [
      #("content-type", "text/plain"),
      #("content-encoding", "deflate"),
    ],
    body: Stream(stream),
  )
}

/// Handles `GET /stream/unknown-encoding`: streams plain text with `Content-Encoding: br`.
///
/// The chunks are `Raw 1\n` to `Raw 5\n`, one each 50 ms, and are not
/// compressed. Use it to check what a client does with a streamed encoding
/// that it does not support.
///
/// ## Parameters
///
/// - `_request`: Not used.
///
/// ## Returns
///
/// Status 200 with the headers `Content-Type: text/plain` and
/// `Content-Encoding: br`, and a `Stream` body.
pub fn handle_stream_unknown_encoding(_request: Request) -> Response {
  let stream =
    range(1, 5)
    |> map(create_raw_chunk)

  Response(
    status: 200,
    headers: [
      #("content-type", "text/plain"),
      #("content-encoding", "br"),
    ],
    body: Stream(stream),
  )
}

fn create_fast_chunk(n: Int) -> BitArray {
  sleep(100)
  let line = "Chunk " <> int.to_string(n) <> "\n"
  from_string(line)
}

fn create_slow_chunk(n: Int) -> BitArray {
  sleep(2000)
  let line = "Chunk " <> int.to_string(n) <> "\n"
  from_string(line)
}

fn create_indexed_delay(delay: Int, index: Int) -> #(Int, Int) {
  #(index + 1, delay)
}

fn create_burst_chunk(pair: #(Int, Int)) -> BitArray {
  let #(n, delay) = pair
  sleep(delay)
  let line = "Burst " <> int.to_string(n) <> "\n"
  from_string(line)
}

fn create_error_chunk(n: Int) -> BitArray {
  sleep(100)
  let line = "Error test chunk " <> int.to_string(n) <> "\n"
  from_string(line)
}

fn create_huge_chunk(n: Int) -> BitArray {
  sleep(10)
  let line = "Huge chunk " <> int.to_string(n) <> "\n"
  from_string(line)
}

fn create_json_chunk(n: Int) -> BitArray {
  sleep(200)
  let json_obj =
    object([
      #("event", string("chunk")),
      #("number", json.int(n)),
      #("message", string("JSON event " <> int.to_string(n))),
    ])
    |> json.to_string
  from_string(json_obj <> "\n")
}

fn create_binary_chunk(n: Int) -> BitArray {
  sleep(10)
  <<n:8, n:8, n:8, n:8>>
}

fn create_drop_chunk(n: Int) -> BitArray {
  sleep(50)
  from_string("Drop chunk " <> int.to_string(n) <> "\n")
}

fn create_plain_chunk(n: Int) -> BitArray {
  from_string("Chunk " <> int.to_string(n) <> "\n")
}

fn apply_delay(chunk: BitArray) -> BitArray {
  sleep(50)
  chunk
}

fn create_raw_chunk(n: Int) -> BitArray {
  sleep(50)
  from_string("Raw " <> int.to_string(n) <> "\n")
}
