# Dream Mock Server 3.0.0 Release Notes

**Release Date:** Unreleased

## Key Highlights

HTTP clients can still use the same endpoints, methods and response bodies. Gleam callers using the compression helpers need the four renames below.

## What's New

The drop endpoint sends its two chunks then aborts the response before the terminating chunk. The standalone process now exits with a structured reason containing the port and the original OTP startup error.

Use `start_with_tls` with a certificate chain and its private key to test secure clients against the built-in endpoints. It returns the same handle as `start`. The client must trust the issuer and verify localhost.

## Testing

On a Mac13,1 running macOS 27.2.1, all 366 tests passed and covered all 329 executable source lines.

Run `gleam test` for the server suite. All 24 scenarios run on HTTP/1.1 and again on HTTP/2 over TLS. Negotiating HTTP/1.1 in the second run fails the test. The loopback tests verify raw response bytes, individual chunks and premature close. Run `make check-snippets` to confirm that the examples match their tested sources.

## Upgrading

### Migration Guide

Select `dream_mock_server = ">= 3.0.0 and < 4.0.0"` in your development dependencies. In imports and calls to `dream_mock_server/compression`, replace each old name with the corresponding new name. Arguments and return types stay the same.

| 2.x | 3.0 |
| --- | --- |
| `gzip_compress` | `bytes_to_gzip` |
| `deflate_compress` | `bytes_to_deflate` |
| `gzip_compress_chunks` | `chunks_to_gzip` |
| `deflate_compress_chunks` | `chunks_to_deflate` |

For example, replace `compression.gzip_compress(body)` with `compression.bytes_to_gzip(body)`. Keep the chunks in order when decompressing a streamed response. Callers that use only `start`, `start_with_config` and `stop` need no source changes.

## Documentation

See [Getting started](../docs/guides/getting-started.md) and the [endpoint reference](../docs/guides/endpoint-reference.md).

## Community

Report unexpected responses in the [issue tracker](https://github.com/TrustBound/dream_mock_server/issues). Include the request method and path, expected result and observed status.
