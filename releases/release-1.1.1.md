# Dream Mock Server Release 1.1.1: GET /get now echoes query parameters

**Release Date:** March 3, 2026

## Key Highlights

This patch release fixes the `GET /get` endpoint to actually echo query
parameters as documented since 1.0.0.

## What's New

The `GET /get` endpoint was listed as "Echo query parameters" in the CHANGELOG
and endpoint documentation, but the implementation only passed `request.path` to
the view layer. The query string was silently ignored.

Now the controller passes `request.query` to the view, and the JSON response
includes a `"query"` field:

```json
{"method":"GET","url":"/get","query":"page=1&limit=10","headers":[]}
```

When no query string is present, the field contains an empty string:

```json
{"method":"GET","url":"/get","query":"","headers":[]}
```

## Documentation

- `src/dream_mock_server/controllers/api_controller.gleam` — `get()` now passes
  `request.query` to `api_view.get_to_json`
- `src/dream_mock_server/views/api_view.gleam` — `get_to_json` and
  `get_to_json_object` now accept a `query` parameter and include it in the
  JSON output

## Upgrading

The JSON response for `GET /get` now has an additional `"query"` field. Callers
that parse only `"method"` and `"url"` are unaffected. Callers that do strict
schema validation may need to accept the new field.

## Testing

Request `GET /get?page=1` and verify the query field contains `page=1`. A request without a query returns the empty string in that field.

## Community

Report unexpected responses in the [issue tracker](https://github.com/TrustBound/dream_mock_server/issues) with the method, path and expected status.
