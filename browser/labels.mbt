///|
/// Live text belongs to one mount. Formatters read the caller's current locale.
struct Labels {
  writers : Map[String, (String) -> Unit]
  scope : Scope
  refreshers : Map[String, () -> Unit]
  entries : Map[String, () -> String]
}

///|
pub fn Scope::labels(self : Scope) -> Labels {
  let labels : Labels = {
    entries: Map([]),
    refreshers: {},
    writers: {},
    scope: self,
  }
  self.on_clear(() => labels.entries.clear())
  self.on_clear(() => labels.writers.clear())
  self.on_clear(() => labels.refreshers.clear())
  labels
}

///|
pub fn Labels::localized(
  self : Labels,
  id : String,
  render : () -> String,
) -> Unit {
  self.entries[id] = render
  self.write(id, render())
}

///|
/// A literal replaces the formatter even if the current text is identical.
pub fn Labels::set_text(self : Labels, id : String, value : String) -> Unit {
  self.entries.remove(id)
  self.write(id, value)
}

///|
pub fn Labels::refresh(self : Labels) -> Unit {
  for _, refresh in self.refreshers {
    refresh()
  }
  for id, render in self.entries {
    self.write(id, render())
  }
}

///|
/// Attach each Field.view once. A locale refresh writes through the same signal.
pub fn[K, S, V] Labels::fields(
  self : Labels,
  fields : Array[@components.Field[K, S, V]],
  identify : (K) -> String,
) -> Unit {
  for field in fields {
    let id = identify(field.id)
    if !self.writers.contains(id) {
      self.writers[id] = self.scope.readout(id)
    }
  }
}

///|
fn Labels::write(self : Labels, id : String, value : String) -> Unit {
  match self.writers.get(id) {
    Some(write) => write(value)
    None => set_text(id, value)
  }
}
