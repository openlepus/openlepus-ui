///|
/// Per-page adapters shared by controls. Clearing the owner drops all node references.
pub struct Mount[I, M] {
  priv scope : Scope
  priv identify : (I) -> String
  priv text : (M) -> String
  priv actions : Map[String, Bool]
  labels : Labels
}

///|
pub fn[I, M] Scope::mount(
  self : Scope,
  identify~ : (I) -> String,
  text~ : (M) -> String,
) -> Mount[I, M] {
  let actions : Map[String, Bool] = Map([])
  self.on_clear(() => actions.clear())
  { scope: self, identify, text, actions, labels: self.labels(), }
}

///|
pub fn[I, M, E] Mount::action(
  self : Mount[I, M],
  action : @components.Action[M, E],
  dispatch : (E) -> Unit,
  disabled? : () -> Bool,
) -> Unit {
  let key = action.binding
  guard !self.actions.contains(key) else { abort("Action already mounted") }
  let node = select("[data-bind=\"" + key + "\"]")
  if node.exists() {
    self.actions[key] = true
    if disabled is Some(read) {
      self.scope.on_clear(
        @reactive.observe(
          () => Some(read()),
          flag => node.toggle_attr("disabled", flag),
          gap=() => (),
        ),
      )
    }
    self.scope.keep(node.listen("click", _ => dispatch(action.on_click)))
  }
}

///|
/// Each direct child corresponds to one selector. Cache references only for
/// the lifetime of this subscription, including locale refresh.
pub fn[I, S : Eq, M : Eq] Mount::readings(
  self : Mount[I, M],
  props : @components.ReadingsProps[I, S, @components.Reading[M]],
  source~ : () -> S?,
  present? : () -> Bool?,
  fallback? : S,
) -> Unit {
  let key = (self.identify)(props.id)
  let labels = self.labels
  let text = self.text
  let root = by_id(key)
  guard root.exists() else { return }
  guard root.length() == props.fields.length() else {
    abort("Reading count mismatch")
  }
  guard !labels.refreshers.contains(key) else {
    abort("Readings already mounted")
  }
  let nodes = Array::makei(props.fields.length(), i => root.child(i))
  fn write(node : Node, value : @components.Reading[M]) -> Unit {
    match value {
      Status(state, label) => {
        node.set_attr("data-state", state)
        node.set_text(text(label))
      }
      Label(label) => {
        node.remove_attr("data-state")
        node.set_text(text(label))
      }
      Blank => {
        node.remove_attr("data-state")
        node.set_text("")
      }
    }
  }
  let latest : Array[@components.Reading[M]?] = Array::make(
    nodes.length(),
    None,
  )
  labels.refreshers[key] = () => {
    for i, entry in latest {
      if entry is Some(value) {
        write(nodes[i], value)
      }
    }
  }
  self.scope.on_clear(() => labels.refreshers.remove(key))
  let fields = props.fields.mapi((i, project) => @components.field(i, project))
  if present is Some(check) {
    self.scope.on_clear(
      @reactive.observe(
        check,
        visible => {
          root.set_attr(
            "data-state",
            if visible {
              "present"
            } else {
              "absent"
            },
          )
        },
        gap=() => (),
      ),
    )
  }
  self.scope.observe(
    fields,
    source,
    (index, value) => {
      latest[index] = Some(value)
      write(nodes[index], value)
    },
    fallback?,
  )
}
