//// Connects the core of the mock server to `dream_http_server`.
////
//// `handle_request` is the request function that `mist.new` takes. For each
//// request it builds the `RequestHead`, asks
//// `dream_mock_server/internal/http/routes.answer` for the response, and converts
//// that response for mist. It sends a `Bytes` body in one piece, and a
//// `Stream` body as a chunked response.

import dream_mock_server/internal/http/message.{
  type RequestHead, type Response, Bytes, InterruptedStream, RequestHead, Stream,
}
import dream_mock_server/internal/http/routes.{
  type Mode, answer, bad_request_response, max_body_size,
}
import gleam/bytes_tree.{from_bit_array}
import gleam/erlang/process.{type Subject, new_subject, receive, send}
import gleam/http/request.{type Request as HttpRequest}
import gleam/http/response.{type Response as HttpResponse}
import gleam/result.{map, map_error, unwrap}
import gleam/yielder.{type Yielder, Done, Next, step}
import mist.{
  type ChunkNext, type Connection, type ReadError, type ResponseData, ExcessBody,
  MalformedBody, chunk_continue, chunk_stop, chunk_stop_abnormal, chunked,
  read_body,
}

/// The time to wait for the chunk process of a streamed response to start.
const chunk_process_start_timeout_ms = 1000

type DrainMessage {
  DrainNext
}

type Ending {
  Complete
  Interrupt
}

type DrainState {
  DrainState(
    remaining: Yielder(BitArray),
    subject: Subject(DrainMessage),
    ending: Ending,
  )
}

/// Answers a request for the active mode. Read a body only after matching
/// the route, enforcing the configured limit on matching requests.
pub fn handle_request(
  mode: Mode,
  http_request: HttpRequest(Connection),
) -> HttpResponse(ResponseData) {
  let core_response =
    answer(mode, request_head(http_request), fn() { get_body(http_request) })
  to_mist_response(http_request, core_response)
}

fn request_head(http_request: HttpRequest(Connection)) -> RequestHead {
  RequestHead(
    method: http_request.method,
    path: http_request.path,
    query: http_request.query,
    headers: http_request.headers,
  )
}

fn get_body(
  http_request: HttpRequest(Connection),
) -> Result(BitArray, Response) {
  read_body(http_request, max_body_limit: max_body_size)
  |> map(get_bytes)
  |> map_error(read_error_to_response)
}

/// Both failures produce an empty HTTP 400. An added transport error
/// requires an explicit decision here before it can reach a client.
fn read_error_to_response(reason: ReadError) -> Response {
  case reason {
    ExcessBody | MalformedBody -> bad_request_response()
  }
}

fn to_mist_response(
  http_request: HttpRequest(Connection),
  core_response: Response,
) -> HttpResponse(ResponseData) {
  case core_response.body {
    Bytes(bytes) ->
      response.Response(
        status: core_response.status,
        headers: core_response.headers,
        body: mist.Bytes(from_bit_array(bytes)),
      )
    Stream(chunks) ->
      stream_response(http_request, core_response, chunks, Complete)
    InterruptedStream(chunks) ->
      stream_response(http_request, core_response, chunks, Interrupt)
  }
}

/// Sends a `Stream` body as a chunked response.
///
/// A chunk process reads the yielder and sends one chunk for each element.
/// It starts to read only after `mist.chunked` returned: on HTTP/1.1 mist
/// gives the socket to the chunk process after the process started, and a
/// stream that ended before that would make mist answer the request again.
/// So the chunk process sends its subject back to this process, and this
/// process sends the first `DrainNext` when `mist.chunked` is done.
fn stream_response(
  http_request: HttpRequest(Connection),
  core_response: Response,
  chunks: Yielder(BitArray),
  ending: Ending,
) -> HttpResponse(ResponseData) {
  let head =
    response.Response(
      status: core_response.status,
      headers: core_response.headers,
      body: Nil,
    )
  let subject_reply = new_subject()
  let mist_response =
    chunked(
      request: http_request,
      response: head,
      init: init_stream(subject_reply, chunks, ending, _),
      loop: drain_loop,
    )
  start_draining(subject_reply)
  mist_response
}

fn start_draining(subject_reply: Subject(Subject(DrainMessage))) -> Nil {
  // When mist cannot start the chunk process, it has already answered the
  // request with an error, and there is nothing to send.
  receive(subject_reply, chunk_process_start_timeout_ms)
  |> map(fn(subject) { send(subject, DrainNext) })
  |> unwrap(Nil)
}

fn drain_loop(
  state: DrainState,
  _message: DrainMessage,
  connection: Connection,
) -> ChunkNext(DrainState) {
  case step(state.remaining) {
    Next(chunk, rest) -> send_chunk(state, chunk, rest, connection)
    Done -> stop_stream(state.ending)
  }
}

fn send_chunk(
  state: DrainState,
  chunk: BitArray,
  rest: Yielder(BitArray),
  connection: Connection,
) -> ChunkNext(DrainState) {
  // When the client has closed the connection, the stream stops.
  mist.send_chunk(connection, chunk)
  |> map(handle_sent(_, state, rest))
  |> unwrap(chunk_stop())
}

fn handle_sent(
  _sent: Nil,
  state: DrainState,
  rest: Yielder(BitArray),
) -> ChunkNext(DrainState) {
  send(state.subject, DrainNext)
  chunk_continue(DrainState(..state, remaining: rest))
}

fn init_stream(
  reply: Subject(Subject(DrainMessage)),
  chunks: Yielder(BitArray),
  ending: Ending,
  subject: Subject(DrainMessage),
) -> DrainState {
  send(reply, subject)
  DrainState(chunks, subject, ending)
}

fn stop_stream(ending: Ending) -> ChunkNext(DrainState) {
  case ending {
    Complete -> chunk_stop()
    Interrupt ->
      chunk_stop_abnormal("Simulated upstream disconnect after two chunks")
  }
}

fn get_bytes(request: HttpRequest(BitArray)) -> BitArray {
  request.body
}
