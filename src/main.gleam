import gleam/bytes_builder
import gleam/string
import gleam/bit_array
import gleam/erlang/process
import gleam/option.{None}
import gleam/otp/actor
import glisten.{Packet}
import encode_resp.{encode_basic_string, encode_bulk_string}
import parse_resp.{parse}

pub fn main() {
  let assert Ok(_) =
    glisten.handler(fn(_conn) { #(Nil, None) }, fn(msg, state, conn) {
      let assert Packet(msg) = msg
      let assert Ok(msg) = bit_array.to_string(msg)
      
      case parse(msg) {
        parse_resp.None -> Nil
        parse_resp.String(_value, _buffer) -> Nil
        parse_resp.List([], _buffer) -> Nil
        parse_resp.List([command, ..args], _buffer) -> handle_command(command, args, conn)
      }
        
      actor.continue(state)
    })
    |> glisten.serve(6379)
  
  process.sleep_forever()
}

fn handle_command(command, args, conn) {
  case string.lowercase(command), args {
    "echo", [value] -> echo_command(value, conn)
    "ping", [] -> ping(conn)
    _, _ -> Nil
  }
}

fn echo_command(value, conn) {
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
  glisten.send(conn, bytes_builder.from_string(value))
}