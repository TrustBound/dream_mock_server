//// Doc comment: compression.gzip_compress

import dream_mock_server/compression.{gzip_compress}

/// The text `Hello, World!` as one gzip body.
pub fn gzip_body() -> BitArray {
  gzip_compress(<<"Hello, World!":utf8>>)
}
