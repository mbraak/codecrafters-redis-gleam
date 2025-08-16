import gleam/bit_array
import gleam/erlang/process
import gleam/option.{None}
import gleam/string
import glisten.{Packet}
import commands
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
    "echo", [value] -> commands.echo_command(conn, value)
    "get", [key] -> commands.get(conn, store_subject, key)
    "ping", [] -> commands.ping(conn)
    "set", [key, value] -> commands.set(conn, store_subject, key, value)
    _, _ -> Nil
  }
}

