import gleam/int
import gleam/string

pub fn encode_basic_string(value) {
  "+" <> value <> "\r\n"
}

pub fn encode_bulk_string(value) {
  let length_string = string.length(value) |> int.to_string()

  "$" <> length_string <> "\r\n" <> value <> "\r\n"
}

pub fn encode_null_bulk_string() {
  "$-1\r\n"
}