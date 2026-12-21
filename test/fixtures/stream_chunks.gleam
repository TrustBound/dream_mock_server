//// Expected chunks of the long streaming endpoints.

import gleam/bit_array.{from_string}
import gleam/int.{to_string}
import gleam/list.{map}
import gleam/yielder.{range, to_list}

/// The chunks of `/stream/huge`: `Huge chunk 1` to `Huge chunk 100`, each
/// with a newline.
pub fn huge_chunks() -> List(BitArray) {
  range(1, 100)
  |> to_list
  |> map(fn(number) { from_string("Huge chunk " <> to_string(number) <> "\n") })
}

/// The chunks of `/stream/binary`: for each byte value from 0 to 255, four
/// bytes of that value.
pub fn binary_chunks() -> List(BitArray) {
  range(0, 255)
  |> to_list
  |> map(fn(byte) { <<byte:8, byte:8, byte:8, byte:8>> })
}
