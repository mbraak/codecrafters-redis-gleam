import gleam/bit_array
import mug
import main.{start_server}

pub fn echo_test() {
  start_server()

  let socket = connect()
  send(socket, "*1\r\n$4\r\nPING\r\n")
    assert receive(socket) == "+PONG\r\n"
}

fn connect() {
  let assert Ok(socket) = mug.new("localhost", port: 6379) |> mug.connect()
  socket
}

fn send(socket, message) {
  let assert Ok(Nil) = mug.send(socket, bit_array.from_string(message))
  Nil
}

fn receive(socket) {
  let assert Ok(packet) = mug.receive(socket, timeout_milliseconds: 100)
  let assert Ok(message) = bit_array.to_string(packet)
  message
}