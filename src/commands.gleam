import gleam/bytes_tree
import glisten
import encode_resp.{encode_basic_string, encode_bulk_string, encode_null_bulk_string}
import store

pub fn echo_command(conn, value) {
  let response_body = encode_bulk_string(value)
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn ping(conn) {
  let response_body = encode_basic_string("PONG")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn get(conn, store_subject, key) {
  let response_body = case store.get(store_subject, key) {
    Ok(value) -> encode_bulk_string(value) // todo: other types
    Error(_) -> encode_null_bulk_string()
  }

  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

pub fn set(conn, subject, key, value) {
  store.set(subject, key, value)

  let response_body = encode_basic_string("OK")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

fn send_string(conn, value) {
  glisten.send(conn, bytes_tree.from_string(value))
}
