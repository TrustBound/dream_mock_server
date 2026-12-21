//// Doc comment: compression.bytes_to_deflate

import dream_mock_server/compression.{bytes_to_deflate}

/// The text `Hello, World!` as one deflate body in the zlib format.
pub fn deflate_body() -> BitArray {
  bytes_to_deflate(<<"Hello, World!":utf8>>)
}
