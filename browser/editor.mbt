///|
pub fn[I, M] append_row(
  editor : @components.Editor[I, M],
  index : Int32,
  identify~ : (I) -> String,
) -> Unit {
  let row = by_id(identify(editor.template)).clone_template()
  for i, (_, id) in editor.inputs {
    row.at("input", i).set_attr("id", identify(id(index)))
  }
  row.find("button").set_attr("id", identify((editor.remove.1)(index)))
  by_id(identify(editor.list)).append(row)
}

///|
pub fn Node::on_remove(self : Node, action : (Int32) -> Unit) -> Resource {
  self.listen("click", event => {
    let button = event.target().closest("button")
    guard button.exists() else { return }
    for i in 0..<self.length() {
      if self.child(i).contains(button) {
        action(i)
        break
      }
    }
  })
}

///|
pub fn[I, M, T] editor_access(
  editor : @components.Editor[I, M],
  rows : @components.Rows[T],
  identify~ : (I) -> String,
  editable~ : Bool,
  removable~ : Bool,
) -> Unit {
  let add = editor_add(editor, identify~)
  guard add.exists() else { return }
  add.toggle_attr("disabled", !editable || rows.full())
  for i in 0..<rows.length() {
    for (_, id) in editor.inputs {
      set_read_only(identify(id(i)), !editable)
    }
    set_disabled(identify((editor.remove.1)(i)), !removable)
  }
}

///|
/// The add button immediately follows the editor's inert template.
fn[I, M] editor_add(
  editor : @components.Editor[I, M],
  identify~ : (I) -> String,
) -> Node {
  let template = by_id(identify(editor.template))
  if template.exists() {
    template.next()
  } else {
    template
  }
}

///|
pub fn[I, M] Scope::mount_editor(
  self : Scope,
  editor : @components.Editor[I, M],
  identify~ : (I) -> String,
  on_add~ : () -> Unit,
  on_remove~ : (Int32) -> Unit,
) -> Unit {
  let add = editor_add(editor, identify~)
  guard add.exists() else { return }
  self.on_remove(identify(editor.list), on_remove)
  self.keep(add.listen("click", _ => on_add()))
}

///|
pub fn[I, M] focus_add(
  editor : @components.Editor[I, M],
  identify~ : (I) -> String,
) -> Unit {
  let add = editor_add(editor, identify~)
  if add.exists() {
    add.focus()
  }
}
