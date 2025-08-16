import gleam/bit_array
import mug

pub fn connect() {
  let assert Ok(socket) = mug.new("localhost", port: 6379) |> mug.connect()
  socket
}

pub fn send(socket, message) {
  let assert Ok(Nil) = mug.send(socket, bit_array.from_string(message))
  Nil
}

pub fn receive(socket) {
  let assert Ok(packet) = mug.receive(socket, timeout_milliseconds: 100)
  let assert Ok(message) = bit_array.to_string(packet)
  message
}