///|
priv struct RowNodes {
  inputs : Array[Node]
  remove : Node
}

///|
struct EditorRef[M] {
  list : String
  inputs : Array[M]
  remove : M
  rows : Array[RowNodes]
  label : (M, Int32) -> String
  scope : Scope
}

///|
pub fn[I, M : Eq] Mount::editor(
  self : Mount[I, M],
  editor : @components.Editor[I, M],
  label~ : (M, Int32) -> String,
) -> EditorRef[M] {
  let list = (self.identify)(editor.list)
  for i, column in editor.inputs {
    guard editor.inputs.search(column) == Some(i) else {
      abort("Duplicate editor column")
    }
  }
  let handle : EditorRef[M] = {
    list,
    inputs: editor.inputs,
    remove: editor.remove,
    rows: [],
    label,
    scope: self.scope,
  }
  guard !self.labels.refreshers.contains(list) else {
    abort("Editor already mounted")
  }
  self.labels.refreshers[list] = () => {
    for i, row in handle.rows {
      handle.relabel(row, i)
    }
  }
  self.scope.on_clear(() => {
    self.labels.refreshers.remove(list)
    handle.rows.clear()
  })
  handle
}

///|
fn[M] EditorRef::relabel(
  self : EditorRef[M],
  row : RowNodes,
  i : Int32,
) -> Unit {
  for j, input in row.inputs {
    input.set_attr("aria-label", (self.label)(self.inputs[j], i))
  }
  row.remove.set_attr("aria-label", (self.label)(self.remove, i))
}

///|
pub fn[M] EditorRef::append(self : EditorRef[M], index : Int32) -> Unit {
  guard index == self.rows.length() else { abort("Non-sequential editor row") }
  let list = by_id(self.list)
  let clone = list.next().clone_template()
  let row : RowNodes = {
    inputs: Array::makei(self.inputs.length(), i => clone.at("input", i)),
    remove: clone.find("button"),
  }
  self.relabel(row, index)
  self.rows.push(row)
  list.append(clone)
}

///|
pub fn[M] EditorRef::trim(self : EditorRef[M], count : Int32) -> Unit {
  let size = count.max(0)
  while self.rows.length() > size {
    ignore(self.rows.pop())
  }
  by_id(self.list).trim(size)
}

///|
pub fn[M : Eq] EditorRef::input(
  self : EditorRef[M],
  index : Int32,
  column : M,
) -> Node {
  guard self.inputs.search(column) is Some(i) else {
    abort("Unknown editor column")
  }
  self.rows[index].inputs[i]
}

///|
pub fn[M] EditorRef::access(
  self : EditorRef[M],
  editable~ : Bool,
  removable~ : Bool,
  full~ : Bool,
) -> Unit {
  let list = by_id(self.list)
  guard list.exists() else { return }
  list.next().next().toggle_attr("disabled", !editable || full)
  for row in self.rows {
    for input in row.inputs {
      input.toggle_attr("readonly", !editable)
    }
    row.remove.toggle_attr("disabled", !removable)
  }
}

///|
pub fn[M] EditorRef::focus_add(self : EditorRef[M]) -> Unit {
  by_id(self.list).next().next().focus()
}

///|
pub fn[M] EditorRef::bind(
  self : EditorRef[M],
  on_add~ : () -> Unit,
  on_remove~ : (Int32) -> Unit,
) -> Unit {
  let list = by_id(self.list)
  guard list.exists() else { return }
  self.scope.keep(list.on_remove(on_remove))
  self.scope.keep(list.next().next().listen("click", _ => on_add()))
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
