import gleam/erlang/atom.{type Atom}
import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor

@external(erlang, "os", "system_time")
pub fn system_time(unit: Atom) -> Int

pub type Message {
  Get(Subject(Result(String, Nil)), String)
  Set(String, String)
  SetWithExpiry(String, String, Int)
}

pub type Value {
  StringValue(value: String)
  WithExpiration(value: String, expiry_timestamp: Int)
}

type State = Dict(String, Value)

pub fn start() {
  let state: State = dict.new()

  let assert Ok(actor) = actor.new(state)
    |> actor.on_message(handle_message)
    |> actor.start

  actor
}

fn handle_message(state: State, message) -> actor.Next(State, Message) {
  case message {
    Get(client, key) -> handle_get(state, client, key)
    Set(key, value) -> handle_set(state, key, value)
    SetWithExpiry(key, value, expiry_ms) -> handle_set_with_expiry(state, key, value, expiry_ms)
  }
}

fn handle_get(state: State, client, key: String) {
  case dict.get(state, key) {
    Ok(StringValue(value)) -> actor.send(client, Ok(value))
    Ok(WithExpiration(value, expiry_timestamp)) -> {
      // TODO: extract function
      case expiry_timestamp > system_time(get_atom("millisecond")) {
        True -> actor.send(client, Ok(value))
        False -> actor.send(client, Error(Nil))
      }
    }
     Error(_) -> actor.send(client, Error(Nil))
  }

  actor.continue(state)
}

fn handle_set(state, key, value) {
  let state = dict.insert(state, key, StringValue(value))

  actor.continue(state)
}

fn handle_set_with_expiry(state, key, value, expiry_ms) {
  // TODO: extract system_time_ms
  let expiry_timestamp = system_time(get_atom("millisecond")) + expiry_ms
  let state = dict.insert(state, key, WithExpiration(value, expiry_timestamp))

  actor.continue(state)
}

fn get_atom(value) {
  case atom.get(value) {
    Ok(atom) -> atom
    Error(_) -> atom.create(value)
  }
}

pub fn get(subject: Subject(Message), key: String) {
  actor.call(subject, 10, Get(_, key))
}

pub fn set(subject: Subject(Message), key: String, value: String) {
  actor.send(subject, Set(key, value))
}

pub fn set_with_expiry(subject: Subject(Message), key: String, value: String, expiry_ms: Int) {
  actor.send(subject, SetWithExpiry(key, value, expiry_ms))
}