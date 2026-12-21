//// Doc comment: compression.chunks_to_deflate

import dream_mock_server/compression.{chunks_to_deflate}

/// Two text chunks as one deflate stream: three compressed chunks, one for
/// each text chunk and one that ends the stream.
pub fn deflate_stream_chunks() -> List(BitArray) {
  chunks_to_deflate([
    <<"Chunk 1\n":utf8>>,
    <<"Chunk 2\n":utf8>>,
  ])
}
