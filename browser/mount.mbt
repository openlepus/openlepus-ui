///|
fn[M, E] action_node(action : @components.Action[M, E]) -> Node {
  select("[data-bind=\"" + action.binding + "\"]")
}

///|
pub fn[M, E] Scope::mount_action(
  self : Scope,
  action : @components.Action[M, E],
  dispatch : (E) -> Unit,
) -> Unit {
  let node = action_node(action)
  if node.exists() {
    self.keep(node.listen("click", _ => dispatch(action.on_click)))
  }
}

///|
pub fn[M, E] disable_action(
  action : @components.Action[M, E],
  disabled : Bool,
) -> Unit {
  let node = action_node(action)
  if node.exists() {
    node.toggle_attr("disabled", disabled)
  }
}

///|
/// Each direct child corresponds to one selector. Cache references only for
/// the lifetime of this subscription, including locale refresh.
pub fn[I, S : Eq, M : Eq] Scope::mount_readings(
  self : Scope,
  props : @components.ReadingsProps[I, S, @components.Reading[M]],
  identify~ : (I) -> String,
  labels~ : Labels,
  read : () -> S?,
  text~ : (M) -> String,
  fallback? : S,
) -> Unit {
  let key = identify(props.id)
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
  self.on_clear(() => labels.refreshers.remove(key))
  let fields = props.fields.mapi((i, project) => @components.field(i, project))
  self.observe(
    fields,
    read,
    (index, value) => {
      latest[index] = Some(value)
      write(nodes[index], value)
    },
    fallback?,
  )
}
