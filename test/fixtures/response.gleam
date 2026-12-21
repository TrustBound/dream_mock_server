//// A response observed on the wire. An early close differs from a zero chunk.

pub type Body {
  Bytes(BitArray)
  Stream(List(BitArray))
  Dropped(List(BitArray))
}

pub type Response {
  Response(status: Int, headers: List(#(String, String)), body: Body)
}

pub fn text_response(status: Int, text: String) -> Response {
  Response(
    status,
    [#("content-type", "text/plain; charset=utf-8")],
    Bytes(<<text:utf8>>),
  )
}

pub fn json_response(status: Int, text: String) -> Response {
  Response(
    status,
    [#("content-type", "application/json; charset=utf-8")],
    Bytes(<<text:utf8>>),
  )
}

/// Creates the redirect response that the redirect endpoints return: the
/// status, a `location` header and an empty body.
pub fn create_redirect_response(status: Int, location: String) -> Response {
  Response(
    status: status,
    headers: [#("location", location)],
    body: Bytes(<<>>),
  )
}
