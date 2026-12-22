# Constraint Matrix Analysis

## What Each Package Requires

This table shows the version constraints each package places on shared dependencies.

| Package (version)             | dream_http_server | gleam_erlang | gleam_http | gleam_json | gleam_otp | gleam_stdlib | gleam_yielder | dream_quality | dream_snippets | dream_standards | dream_test | gleam_httpc | gun |
|-------------------------------|-------------------|--------------|------------|------------|-----------|--------------|---------------|---------------|----------------|-----------------|------------|-------------|-----|
| dream_http_server (2.0.0)     | -                 | >= 1.0.0     | >= 4.0.0   | -          | >= 1.2.0  | >= 1.0.0     | -             | -             | -              | -               | -          | -           | -   |
| gleam_erlang (1.3.0)          | -                 | -            | -          | -          | -         | >= 0.53.0    | -             | -             | -              | -               | -          | -           | -   |
| gleam_http (4.3.0)            | -                 | -            | -          | -          | -         | >= 0.45.0    | -             | -             | -              | -               | -          | -           | -   |
| gleam_json (3.1.0)            | -                 | -            | -          | -          | -         | >= 0.51.0    | -             | -             | -              | -               | -          | -           | -   |
| gleam_otp (1.2.0)             | -                 | >= 1.0.0     | -          | -          | -         | >= 0.60.0    | -             | -             | -              | -               | -          | -           | -   |
| gleam_stdlib (1.0.5)          | -                 | -            | -          | -          | -         | -            | -             | -             | -              | -               | -          | -           | -   |
| gleam_yielder (1.1.0)         | -                 | -            | -          | -          | -         | >= 0.34.0    | -             | -             | -              | -               | -          | -           | -   |
| dream_quality (1.0.0) [dev]   | -                 | -            | -          | >= 3.0.0   | -         | >= 1.0.0     | -             | -             | -              | -               | -          | -           | -   |
| dream_snippets (1.0.0) [dev]  | -                 | -            | -          | -          | -         | >= 1.0.0     | -             | -             | -              | -               | -          | -           | -   |
| dream_standards (1.0.0) [dev] | -                 | -            | -          | -          | -         | >= 1.0.0     | -             | >= 1.0.0      | -              | -               | -          | -           | -   |
| dream_test (3.0.0) [dev]      | -                 | >= 1.0.0     | -          | >= 3.0.2   | >= 1.1.0  | >= 0.60.0    | -             | -             | -              | -               | -          | -           | -   |
| gleam_httpc (5.0.0) [dev]     | -                 | >= 0.27.0    | >= 3.0.0   | -          | -         | >= 0.32.0    | -             | -             | -              | -               | -          | -           | -   |
| gun (2.9.0) [dev]             | -                 | -            | -          | -          | -         | -            | -             | -             | -              | -               | -          | -           | -   |

## Bottleneck Analysis

These packages are forcing the highest minimum versions:

- **gleam_erlang**: Minimum >= 1.0.0 (forced by: dream_http_server, gleam_otp, dream_test)
- **gleam_http**: Minimum >= 4.0.0 (forced by: dream_http_server)
- **gleam_json**: Minimum >= 3.0.2 (forced by: dream_test)
- **gleam_otp**: Minimum >= 1.2.0 (forced by: dream_http_server)
- **gleam_stdlib**: Minimum >= 1.0.0 (forced by: dream_http_server, dream_quality, dream_snippets, dream_standards)
- **dream_quality**: Minimum >= 1.0.0 (forced by: dream_standards)



## Interpretation

- If you want to support older versions of a dependency, you need to also
  support older versions of the packages that force it higher.
- Packages marked with `-` don't have a direct dependency on that column's package.
- Packages marked with `[dev]` are dev-dependencies.