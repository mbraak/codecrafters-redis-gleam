import parse_resp.{parse, List, String}

pub fn parse_array_test() {
  assert parse("*1\r\n+test\r\n") == List(["test"], "")
}

pub fn parse_basic_string_test() {
  assert parse("+test\r\n") == String("test", "")
}

pub fn parse_bulk_string_test() {
  assert parse("$3\r\nabc\r\n") == String("abc", "")
}
