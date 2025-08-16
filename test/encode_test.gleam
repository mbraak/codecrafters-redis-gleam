import encode

pub fn basic_string_test() {
  assert encode.basic_string("test") == "+test\r\n"
}

pub fn bulk_string_test() {
  assert encode.bulk_string("abc") == "$3\r\nabc\r\n"
}

pub fn null_bulk_string_test() {
  assert encode.null_bulk_string() == "$-1\r\n"
}