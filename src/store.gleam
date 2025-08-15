import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/otp/actor

pub type Message {
  Get(Subject(Result(String, Nil)), String)
  Set(String, String)
}

type State = Dict(String, String)

pub fn start() {
  let state: State = dict.new()

  let assert Ok(actor) = actor.new(state)
    |> actor.on_message(handle_message)
    |> actor.start

  actor
}

fn handle_message(state: State, message) -> actor.Next(State, Message) {
  case message {
    Get(client, key) -> {
      actor.send(client, dict.get(state, key))
      actor.continue(state)
    }
    Set(key, value) -> {
      let state = dict.insert(state, key, value)
      actor.continue(state)
    }
  }
}

pub fn get(subject: Subject(Message), key: String) {
  actor.call(subject, 10, Get(_, key))
}

pub fn set(subject: Subject(Message), key: String, value: String) {
  actor.send(subject, Set(key, value))
}