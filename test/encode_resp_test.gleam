import encode_resp.{encode_basic_string}

pub fn encode_basic_string_test() {
  assert encode_basic_string("test") == "+test\r\n"
}