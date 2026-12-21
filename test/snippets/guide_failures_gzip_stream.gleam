//// Guide: Test how your client handles failures, step 5
////
//// The exact bytes that GET /stream/gzip sends, joined in order.

import dream_mock_server/compression.{chunks_to_gzip}
import gleam/bit_array.{concat}

/// The body of `GET /stream/gzip`: the lines `Chunk 1` to `Chunk 5` as one
/// gzip stream.
pub fn expected_gzip_stream() -> BitArray {
  chunks_to_gzip([
    <<"Chunk 1\n":utf8>>,
    <<"Chunk 2\n":utf8>>,
    <<"Chunk 3\n":utf8>>,
    <<"Chunk 4\n":utf8>>,
    <<"Chunk 5\n":utf8>>,
  ])
  |> concat
}
