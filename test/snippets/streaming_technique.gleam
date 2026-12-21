//// README: Streaming Technique

import gleam/bit_array.{from_string}
import gleam/erlang/process.{sleep}
import gleam/int.{to_string}
import gleam/yielder.{type Yielder, map, range}

/// The chunks of `GET /stream/fast`. The server sends one chunk for each
/// element, and asks for the next element only after it sent the last one.
pub fn fast_chunks() -> Yielder(BitArray) {
  range(1, 10)
  |> map(create_fast_chunk)
}

fn create_fast_chunk(number: Int) -> BitArray {
  sleep(100)
  let line = "Chunk " <> to_string(number) <> "\n"
  from_string(line)
}
