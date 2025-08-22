import gleam/dict.{type Dict}
import gleam/erlang/atom.{type Atom}

pub type Value {
  StringValue(value: String)
  WithExpiration(value: String, expiry_timestamp: Int)
}

pub type Store = Dict(String, Value)

@external(erlang, "os", "system_time")
pub fn system_time(unit: Atom) -> Int

fn get_atom(value) {
  case atom.get(value) {
    Ok(atom) -> atom
    Error(_) -> atom.create(value)
  }
}

pub fn new() -> Store {
  dict.new()
}

pub fn get(store: Store, key: String) {
  case dict.get(store, key) {
    Ok(StringValue(value)) -> Ok(value)
    Ok(WithExpiration(value, expiry_timestamp)) -> {
      // TODO: extract function
      case expiry_timestamp > system_time(get_atom("millisecond")) {
        True -> Ok(value)
        False -> Error(Nil)
      }
    }
     Error(_) -> Error(Nil)
  }
}

pub fn set(store: Store, key: String, value: String) {
  dict.insert(store, key, StringValue(value))
}

pub fn handle_set_with_expiry(store, key, value, expiry_ms) {
  // TODO: extract system_time_ms
  let expiry_timestamp = system_time(get_atom("millisecond")) + expiry_ms
  dict.insert(store, key, WithExpiration(value, expiry_timestamp))
}