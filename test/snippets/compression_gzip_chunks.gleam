//// Doc comment: compression.chunks_to_gzip

import dream_mock_server/compression.{chunks_to_gzip}

/// Two text chunks as one gzip stream: three compressed chunks, one for each
/// text chunk and one that ends the stream.
pub fn gzip_stream_chunks() -> List(BitArray) {
  chunks_to_gzip([<<"Chunk 1\n":utf8>>, <<"Chunk 2\n":utf8>>])
}
