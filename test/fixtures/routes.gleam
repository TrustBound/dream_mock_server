/// The request line of each built-in endpoint, in the order of the table.
pub fn built_in_request_lines() -> List(String) {
  [
    "GET /", "GET /get", "POST /post", "POST /content-type", "PUT /put",
    "PATCH /patch", "DELETE /delete", "GET /json", "GET /text", "GET /uuid",
    "GET /status/:code", "GET /large", "GET /empty", "GET /slow", "GET /gzip",
    "GET /deflate", "GET /identity", "GET /unknown-encoding",
    "GET /corrupted-gzip", "GET /echo-accept-encoding", "GET /non-utf8-error",
    "GET /redirect/301", "GET /redirect/302", "GET /redirect/303",
    "GET /redirect/307", "GET /redirect/308", "GET /redirect/chain",
    "GET /redirect/chain/2", "GET /redirect/absolute", "GET /stream/fast",
    "GET /stream/slow", "GET /stream/burst", "GET /stream/error",
    "GET /stream/huge", "GET /stream/drop", "GET /stream/json",
    "GET /stream/binary", "GET /stream/gzip", "GET /stream/deflate",
    "GET /stream/unknown-encoding",
  ]
}
