import gleam/bit_array
import gleam/bytes_tree
import gleam/erlang/process
import gleam/option.{None}
import gleam/string
import glisten.{Packet}
import encode_resp.{encode_basic_string, encode_bulk_string, encode_null_bulk_string}
import parse_resp.{parse}
import store

pub fn main() {
  let store_subject = store.start().data

  let assert Ok(_) =
    glisten.new(fn(_conn) { #(Nil, None) }, fn(state, msg, conn) {
      let assert Packet(msg) = msg
      let assert Ok(msg) = bit_array.to_string(msg)
      
      case parse(msg) {
        parse_resp.None -> Nil
        parse_resp.String(_value, _buffer) -> Nil
        parse_resp.List([], _buffer) -> Nil
        parse_resp.List([command, ..args], _buffer) -> handle_command(command, args, conn, store_subject)
      }
        
      glisten.continue(state)
    })
    |> glisten.start(6379)

  process.sleep_forever()
}

fn handle_command(command, args, conn, store_subject) {
  case string.lowercase(command), args {
    "echo", [value] -> echo_command(conn, value)
    "get", [key] -> get(conn, store_subject, key)
    "ping", [] -> ping(conn)
    "set", [key, value] -> set(conn, store_subject, key, value)
    _, _ -> Nil
  }
}

fn echo_command(conn, value) {
  let response_body = encode_bulk_string(value)
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

fn ping(conn) {
  let response_body = encode_basic_string("PONG")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

fn send_string(conn, value) {
  glisten.send(conn, bytes_tree.from_string(value))
}

fn get(conn, store_subject, key) {
  let response_body = case store.get(store_subject, key) {
    Ok(value) -> encode_bulk_string(value) // todo: other types
    Error(_) -> encode_null_bulk_string()
  }

  let assert Ok(_) = send_string(conn, response_body)
  Nil
}

fn set(conn, subject, key, value) {
  store.set(subject, key, value)

  let response_body = encode_basic_string("OK")
  let assert Ok(_) = send_string(conn, response_body)
  Nil
}