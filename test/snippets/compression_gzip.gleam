//// Doc comment: compression.bytes_to_gzip

import dream_mock_server/compression.{bytes_to_gzip}

/// The text `Hello, World!` as one gzip body.
pub fn gzip_body() -> BitArray {
  bytes_to_gzip(<<"Hello, World!":utf8>>)
}
