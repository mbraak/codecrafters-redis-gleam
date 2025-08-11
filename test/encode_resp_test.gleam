import encode_resp.{encode_basic_string, encode_bulk_string}

pub fn encode_basic_string_test() {
  assert encode_basic_string("test") == "+test\r\n"
}

pub fn encode_bulk_string_test() {
  assert encode_bulk_string("abc") == "$3\r\nabc\r\n"
}