# Dependency Compatibility Analysis Report

**Project**: `.`
**Generated**: 2026-12-22
**Duration**: 54m 44s

## Summary

| Metric              | Value                         |
|---------------------|-------------------------------|
| Packages analyzed   | 13                            |
| Full range found    | 13                            |
| Partial range found | 0                             |
| No range found      | 0                             |
| Skipped             | 0                             |
| Versions tested     | 311                           |
| Versions skipped    | 0 (below theoretical minimum) |

## Test Configuration

**Test commands**:
  - `gleam test`

**Include dev dependencies**: Yes
**Excluded packages**: None
**Resolve only**: No

## Combination Test Result: PASSED

All discovered minimum versions work together!

**Resolved versions at minimums**:

| Package           | Version |
|-------------------|---------|
| dream_http_server | 2.0.0   |
| dream_quality     | 1.0.0   |
| dream_snippets    | 1.0.0   |
| dream_standards   | 1.0.0   |
| dream_test        | 3.0.0   |
| gleam_erlang      | 1.3.0   |
| gleam_http        | 4.1.0   |
| gleam_httpc       | 5.0.0   |
| gleam_json        | 3.0.2   |
| gleam_otp         | 1.2.0   |
| gleam_stdlib      | 1.0.0   |
| gleam_yielder     | 1.0.0   |
| gun               | 2.0.1   |

## Quick Wins

These packages can have their minimum version lowered based on testing:

| Package       | Current Min | Discovered Min | Versions Gained |
|---------------|-------------|----------------|-----------------|
| gun           | 2.9.0       | **2.0.1**      | +9              |
| gleam_yielder | 1.1.0       | **1.0.0**      | +1              |

## Recommended gleam.toml

Keep the runtime and development requirements in their respective sections of `gleam.toml`.

### Runtime dependencies <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/gleam.toml#L22-L29"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dependencies]
dream_http_server = ">= 2.0.0 and < 3.0.0"
gleam_erlang = ">= 1.3.0 and < 2.0.0"
gleam_http = ">= 4.1.0 and < 5.0.0"
gleam_json = ">= 3.0.2 and < 4.0.0"
gleam_otp = ">= 1.2.0 and < 2.0.0"
gleam_stdlib = ">= 1.0.0 and < 2.0.0"
gleam_yielder = ">= 1.0.0 and < 2.0.0"
```

### Development dependencies <a href="https://github.com/TrustBound/dream_mock_server/blob/3.0.0/gleam.toml#L31-L37"><img align="right" alt="Tested snippet" src="https://img.shields.io/badge/%F0%9F%A7%AA_tested-snippet-lightgreen.svg?style=flat-square"></a>

```toml
[dev-dependencies]
dream_test = ">= 3.0.0 and < 4.0.0"
dream_snippets = ">= 1.0.0 and < 2.0.0"
gleam_httpc = ">= 5.0.0 and < 6.0.0"
gun = ">= 2.0.1 and < 3.0.0"
dream_quality = ">= 1.0.0 and < 2.0.0"
dream_standards = ">= 1.0.0 and < 2.0.0"
```

## Bottleneck Analysis

These dependencies have version constraints forced by other packages:

- **gleam_erlang**: Minimum >= 1.0.0 (forced by: dream_http_server, gleam_otp, dream_test)
- **gleam_http**: Minimum >= 4.0.0 (forced by: dream_http_server)
- **gleam_json**: Minimum >= 3.0.2 (forced by: dream_test)
- **gleam_otp**: Minimum >= 1.2.0 (forced by: dream_http_server)
- **gleam_stdlib**: Minimum >= 1.0.0 (forced by: dream_http_server, dream_quality, dream_snippets, dream_standards)
- **dream_quality**: Minimum >= 1.0.0 (forced by: dream_standards)

## Full Compatibility Table

| Package           | Current Constraint   | Lowest | Highest | Available | Tested | Status |
|-------------------|----------------------|--------|---------|-----------|--------|--------|
| dream_http_server | >= 2.0.0 and < 3.0.0 | 2.0.0  | 2.1.0   | 7         | 7      | ✅      |
| gleam_erlang      | >= 1.0.0 and < 2.0.0 | 1.3.0  | 1.3.0   | 46        | 46     | ✅      |
| gleam_http        | >= 4.0.0 and < 5.0.0 | 4.1.0  | 4.5.0   | 36        | 36     | ✅      |
| gleam_json        | >= 2.2.0 and < 4.0.0 | 3.0.2  | 3.1.0   | 18        | 18     | ✅      |
| gleam_otp         | >= 1.0.0 and < 2.0.0 | 1.2.0  | 1.3.0   | 39        | 39     | ✅      |
| gleam_stdlib      | >= 1.0.0 and < 2.0.0 | 1.0.0  | 1.3.2   | 106       | 106    | ✅      |
| gleam_yielder     | >= 1.1.0 and < 2.0.0 | 1.0.0  | 1.1.0   | 2         | 2      | ✅      |
| dream_quality     | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_snippets    | >= 1.0.0 and < 2.0.0 | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_standards   | 1.0.0                | 1.0.0  | 1.0.0   | 1         | 1      | ✅      |
| dream_test        | >= 3.0.0 and < 4.0.0 | 3.0.0  | 3.1.0   | 12        | 12     | ✅      |
| gleam_httpc       | >= 5.0.0 and < 6.0.0 | 5.0.0  | 5.1.0   | 23        | 23     | ✅      |
| gun               | >= 2.9.0 and < 3.0.0 | 2.0.1  | 2.9.0   | 19        | 19     | ✅      |

## Resolved Dependencies at Boundaries



What other dependencies resolved to when each package was pinned at its boundaries:



### dream_http_server

**At lowest**:
  - dream_http_server: 2.0.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_erlang

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_http

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.1.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_json

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.0.2
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_otp

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.2.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_stdlib

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.0.0
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_yielder

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.0.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### dream_quality

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### dream_snippets

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### dream_standards

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### dream_test

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.0.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gleam_httpc

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.0.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0

### gun

**At lowest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.0.1

**At highest**:
  - dream_http_server: 2.1.0
  - dream_quality: 1.0.0
  - dream_snippets: 1.0.0
  - dream_standards: 1.0.0
  - dream_test: 3.1.0
  - gleam_erlang: 1.3.0
  - gleam_http: 4.5.0
  - gleam_httpc: 5.1.0
  - gleam_json: 3.1.0
  - gleam_otp: 1.3.0
  - gleam_stdlib: 1.3.2
  - gleam_yielder: 1.1.0
  - gun: 2.9.0



## Methodology

1. Parse `gleam.toml` to extract dependencies
2. Fetch available versions for each package from Hex.pm
3. Build constraint matrix to identify theoretical minimum versions
4. For each package, use binary search to find:
   - **Lowest compatible**: Start from theoretical minimum, search upward
   - **Highest compatible**: Start from newest version, search downward
5. For each version tested:
   - Pin the package to that exact version (`== X.Y.Z`)
   - Open all other packages to `>= 0.0.0`
   - Run `gleam deps download` to verify resolution
   - Run configured test commands
6. Test all discovered minimums together (combination test)
7. Generate reports