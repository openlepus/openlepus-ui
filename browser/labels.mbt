///|
/// Live text belongs to one mount. Formatters read the caller's current locale.
struct Labels {
  refreshers : Map[String, () -> Unit]
  entries : Map[String, () -> String]
}

///|
pub fn Scope::labels(self : Scope) -> Labels {
  let labels : Labels = { entries: Map([]), refreshers: {}, }
  self.on_clear(() => labels.entries.clear())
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
  set_text(id, render())
}

///|
/// A literal replaces the formatter even if the current text is identical.
pub fn Labels::set_text(self : Labels, id : String, value : String) -> Unit {
  self.entries.remove(id)
  set_text(id, value)
}

///|
pub fn Labels::refresh(self : Labels) -> Unit {
  for _, refresh in self.refreshers {
    refresh()
  }
  for id, render in self.entries {
    set_text(id, render())
  }
}
