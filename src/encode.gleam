import gleam/int
import gleam/string

pub fn basic_string(value) {
  "+" <> value <> "\r\n"
}

pub fn bulk_string(value) {
  let length_string = string.length(value) |> int.to_string()

  "$" <> length_string <> "\r\n" <> value <> "\r\n"
}

pub fn null_bulk_string() {
  "$-1\r\n"
}