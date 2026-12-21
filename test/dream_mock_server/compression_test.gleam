import dream_mock_server/compression.{
  bytes_to_deflate, bytes_to_gzip, chunks_to_deflate, chunks_to_gzip,
}
import dream_test/matchers.{be_equal, or_fail_with, should}
import dream_test/suite.{type TestSuite}
import dream_test/unit.{describe, group, it}
import fixtures/zlib.{gunzip, uncompress}
import gleam/bit_array.{concat}
import gleam/list.{length}

pub fn tests() -> TestSuite {
  describe("dream_mock_server/compression", [
    group("bytes_to_gzip", [
      it("returns gzip data that gunzips to the input", fn() {
        // Act
        let compressed = bytes_to_gzip(<<"Hello, World!":utf8>>)

        // Assert
        gunzip(compressed)
        |> should
        |> be_equal(<<"Hello, World!":utf8>>)
        |> or_fail_with("Expected the input after gunzip")
      }),
    ]),
    group("bytes_to_deflate", [
      it("returns zlib data that inflates to the input", fn() {
        // Act
        let compressed = bytes_to_deflate(<<"Hello, World!":utf8>>)

        // Assert
        uncompress(compressed)
        |> should
        |> be_equal(<<"Hello, World!":utf8>>)
        |> or_fail_with("Expected the input after inflate")
      }),
    ]),
    group("chunks_to_gzip", [
      it("returns one chunk per input and one final chunk", fn() {
        // Act
        let chunks = chunks_to_gzip([<<"a":utf8>>, <<"b":utf8>>])

        // Assert
        length(chunks)
        |> should
        |> be_equal(3)
        |> or_fail_with("Expected three chunks")
      }),
      it("returns chunks that together gunzip to the joined input", fn() {
        // Act
        let chunks = chunks_to_gzip([<<"a":utf8>>, <<"b":utf8>>])

        // Assert
        gunzip(concat(chunks))
        |> should
        |> be_equal(<<"ab":utf8>>)
        |> or_fail_with("Expected ab after gunzip")
      }),
    ]),
    group("chunks_to_deflate", [
      it("returns one chunk per input and one final chunk", fn() {
        // Act
        let chunks = chunks_to_deflate([<<"a":utf8>>, <<"b":utf8>>])

        // Assert
        length(chunks)
        |> should
        |> be_equal(3)
        |> or_fail_with("Expected three chunks")
      }),
      it("returns chunks that together inflate to the joined input", fn() {
        // Act
        let chunks = chunks_to_deflate([<<"a":utf8>>, <<"b":utf8>>])

        // Assert
        uncompress(concat(chunks))
        |> should
        |> be_equal(<<"ab":utf8>>)
        |> or_fail_with("Expected ab after inflate")
      }),
    ]),
  ])
}
