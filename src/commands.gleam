import gleam/bytes_tree
import glisten
import encode
import store_process

pub fn echo_command(conn, value) {
  let response_body = encode.bulk_string(value)
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn ping(conn) {
  let response_body = encode.basic_string("PONG")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn get(conn, store_subject, key) {
  let response_body = case store_process.get(store_subject, key) {
    Ok(value) -> encode.bulk_string(value) // todo: other types
    Error(_) -> encode.null_bulk_string()
  }

  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn set(conn, subject, key, value) {
  store_process.set(subject, key, value)

  let response_body = encode.basic_string("OK")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn set_with_expiry(conn, subject, key, value, expiry_ms) {
  store_process.set_with_expiry(subject, key, value, expiry_ms)

  let response_body = encode.basic_string("OK")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

fn send_string(conn, value) {
  glisten.send(conn, bytes_tree.from_string(value))
}
