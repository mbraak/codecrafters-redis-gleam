import test_utils.{connect, receive, send}
import gleam/erlang/process

pub fn echo_test() {
  let socket = connect()

  send(socket, "*2\r\n$4\r\necho\r\n$3\r\nabc\r\n")
  assert receive(socket) == "$3\r\nabc\r\n"
}

pub fn ping_test() {
  let socket = connect()

  send(socket, "*1\r\n$4\r\nPING\r\n")
  assert receive(socket) == "+PONG\r\n"
}

pub fn set_and_get_test() {
  let socket = connect()

  send(socket, "*3\r\n$3\r\nset\r\n$4\r\nkey1\r\n$6\r\nvalue1\r\n")
  assert receive(socket) == "+OK\r\n"

  send(socket, "*2\r\n$3\r\nget\r\n$4\r\nkey1\r\n")
  assert receive(socket) == "$6\r\nvalue1\r\n"
}

pub fn get_empty_key_test() {
  let socket = connect()

  send(socket, "*2\r\n$3\r\nget\r\n$3\r\nxyz\r\n")
  assert receive(socket) == "$-1\r\n"
}

pub fn expiry_with_non_expired_key_test() {
  let socket = connect()

  send(socket, "*5\r\n$3\r\nSET\r\n$4\r\nexp1\r\n$4\r\nval1\r\n$2\r\npx\r\n$4\r\n1000\r\n")
  assert receive(socket) == "+OK\r\n"

  send(socket, "*2\r\n$3\r\nget\r\n$4\r\nexp1\r\n")
  assert receive(socket) == "$4\r\nval1\r\n"
}

pub fn expiry_with_expired_key_test() {
  let socket = connect()

  send(socket, "*5\r\n$3\r\nSET\r\n$4\r\nexp2\r\n$4\r\nval1\r\n$2\r\npx\r\n$3\r\n100\r\n")
  assert receive(socket) == "+OK\r\n"

  process.sleep(200)

  send(socket, "*2\r\n$3\r\nget\r\n$4\r\nexp2\r\n")
  assert receive(socket) == "$-1\r\n"
}