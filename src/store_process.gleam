import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import store.{type Store}

pub type Message {
  Get(Subject(Result(String, Nil)), String)
  Set(String, String)
  SetWithExpiry(String, String, Int)
}

pub fn start() {
  let state = store.new()

  let assert Ok(actor) = actor.new(state)
    |> actor.on_message(handle_message)
    |> actor.start

  actor
}

fn handle_message(state: Store, message) -> actor.Next(Store, Message) {
  case message {
    Get(client, key) -> handle_get(state, client, key)
    Set(key, value) -> handle_set(state, key, value)
    SetWithExpiry(key, value, expiry_ms) -> handle_set_with_expiry(state, key, value, expiry_ms)
  }
}

fn handle_get(store: Store, client, key: String) {
  actor.send(client, store.get(store, key))
  actor.continue(store)
}

fn handle_set(store, key, value) {
  let store = store.set(store, key, value)

  actor.continue(store)
}

fn handle_set_with_expiry(store, key, value, expiry_ms) {
  let store = store.handle_set_with_expiry(store, key, value, expiry_ms)

  actor.continue(store)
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