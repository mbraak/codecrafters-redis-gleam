import gleam/int
import gleam/list
import gleam/string

pub type ParsedData {
  String(value: String, buffer: String)
  List(value: List(String), buffer: String)
  None
}

pub fn parse(value) {
  case value {
    "+" <> buffer -> parse_basic_string(buffer)
    "$" <> buffer -> parse_bulk_string(buffer)
    "*" <> buffer -> parse_array(buffer)
    _ -> None
  }
}

fn parse_basic_string(buffer) {
  let assert Ok(#(value, buffer)) = string.split_once(buffer, "\r\n")

  String(value, buffer)
}

fn parse_bulk_string(buffer) {
  let assert Ok(#(_length_string, buffer)) = string.split_once(buffer, "\r\n")
  let assert Ok(#(value, buffer)) = string.split_once(buffer, "\r\n")

  String(value, buffer)
}

fn parse_array(buffer) {
  let assert Ok(#(count_string, buffer)) = string.split_once(buffer, "\r\n")
  let assert Ok(count) = int.parse(count_string)

  case do_parse_array(count, [], buffer) {
    None -> None
    String(_result, _buffer) -> None
    List(result, buffer) -> List(result, buffer)
  }
}

fn do_parse_array(count, result, buffer) {
  case count {
    0 -> List(list.reverse(result), buffer)
    count -> {
      case parse(buffer) {
        String(value, buffer) -> {
          do_parse_array(count - 1, [value, ..result], buffer)
        }
        _ -> None
      }
    }
  }
}