///|
pub fn set_text(id : String, value : String) -> Unit {
  by_id(id).set_text(value)
}

///|
pub fn set_attr(id : String, key : String, value : String) -> Unit {
  by_id(id).set_attr(key, value)
}

///|
pub fn exists(id : String) -> Bool {
  by_id(id).exists()
}

///|
pub fn value(id : String) -> String {
  by_id(id).value()
}

///|
pub fn set_value(id : String, value : String) -> Unit {
  by_id(id).set_value(value)
}

///|
pub fn checked(id : String) -> Bool {
  by_id(id).checked()
}

///|
pub fn set_checked(id : String, value : Bool) -> Unit {
  by_id(id).set_checked(value)
}

///|
pub fn disabled(id : String) -> Bool {
  by_id(id).has_attr("disabled")
}

///|
pub fn set_disabled(id : String, flag : Bool) -> Unit {
  let n = by_id(id)
  if n.exists() {
    n.toggle_attr("disabled", flag)
  }
}

///|
pub fn set_read_only(id : String, flag : Bool) -> Unit {
  by_id(id).toggle_attr("readonly", flag)
}

///|
pub fn focus(id : String) -> Unit {
  by_id(id).focus()
}

///|
pub fn copy(id : String, result : (Bool) -> Unit) -> Resource {
  by_id(id).copy(result)
}

///|
pub fn file(id : String) -> File {
  by_id(id).file()
}

///|
pub fn valid(id : String) -> Bool {
  by_id(id).valid()
}

///|
pub fn progress(id : String, percent : Int32) -> Unit {
  by_id(id).progress(percent)
}

///|
pub fn reveal_panel(toggle : String) -> Unit {
  let node = by_id(toggle)
  let panel = by_id(node.attr("aria-controls"))
  if panel.top() + panel.height() > viewport_height() {
    node.scroll_start()
  }
}

///|
pub fn scrolled(id : String, reset~ : Bool = false) -> Bool {
  let node = by_id(id)
  if reset {
    node.scroll_to(0)
  }
  node.scroll_top() > 0
}

///|
pub fn Scope::on(
  self : Scope,
  id : String,
  kind : String,
  action : () -> Unit,
  prevent~ : Bool = false,
) -> Unit {
  self.keep(
    by_id(id).listen(kind, e => {
      if prevent {
        e.prevent()
      }
      action()
    }),
  )
}

///|
pub fn Scope::on_click(
  self : Scope,
  id : String,
  action : () -> Unit,
  preserve_focus~ : Bool = false,
) -> Unit {
  if preserve_focus {
    self.keep(by_id(id).listen("mousedown", e => e.prevent()))
  }
  self.on(id, "click", action)
}

///|
pub fn Scope::on_toggle(
  self : Scope,
  id : String,
  changed : (Bool) -> Unit,
) -> Unit {
  let node = by_id(id)
  self.keep(node.listen("toggle", _ => changed(node.has_attr("open"))))
  if node.has_attr("open") {
    changed(true)
  }
}

///|
pub fn Scope::on_choice(
  self : Scope,
  attribute : String,
  action : (String) -> Unit,
) -> Unit {
  each("[" + attribute + "]", n => {
    self.keep(n.listen("click", _ => action(n.attr(attribute))))
  })
}

///|
pub fn Scope::on_submit(
  self : Scope,
  control : String,
  send : (String) -> Unit,
) -> Unit {
  let node = by_id(control)
  if node.exists() {
    self.keep(
      node
      .closest("form")
      .listen("submit", e => {
        e.prevent()
        send(node.action())
      }),
    )
  }
}

///|
pub fn Scope::on_remove(
  self : Scope,
  list : String,
  remove : (Int32) -> Unit,
) -> Unit {
  self.keep(by_id(list).on_remove(remove))
}

///|
pub fn trim_rows(id : String, count : Int32) -> Unit {
  by_id(id).trim(count)
}

///|
pub fn write_row(
  list : String,
  template : String,
  index : Int32,
  cells : Array[String],
  state? : String,
) -> Unit {
  let node = by_id(list)
  node.write_row(by_id(template), index, cells)
  if state is Some(value) {
    node.child(index).set_attr("data-state", value)
  }
}

///|
pub fn table(id : String, rows : Array[Array[String]]) -> Unit {
  by_id(id).table(rows)
}

///|
pub fn table_labels(
  id : String,
  label : String,
  columns : Array[String],
) -> Unit {
  by_id(id).table_labels(label, columns)
}

///|
pub fn Scope::on_plot(
  self : Scope,
  id : String,
  inspect_at : (Double) -> Unit,
  key : (String) -> Bool,
  hover~ : Bool,
) -> Unit {
  let node = by_id(id)
  let at = (e : Event) => {
    let width = node.width()
    if width > 0 {
      inspect_at(((e.x() - node.left()) / width).max(0).min(1))
    }
  }
  if hover {
    self.keep(node.listen("pointermove", at))
    self.keep(node.listen("pointerdown", at))
    self.keep(
      node.listen("pointerleave", e => {
        if e.pointer_type() != "touch" {
          inspect_at(-1)
        }
      }),
    )
    self.keep(node.listen("blur", _ => inspect_at(-1)))
  } else {
    self.keep(node.listen("click", at))
  }
  self.keep(node.listen("keydown", e => if key(e.key()) { e.prevent() }))
}

///|
/// File drops use the same selection and change event as the native picker.
pub fn Scope::on_file(self : Scope, id : String, action : () -> Unit) -> Unit {
  let input = by_id(id)
  guard input.exists() else { return }
  let label = input.closest("label")
  let zone = if label.exists() { label } else { input }
  let mut state : @behavior.Picker[String] = {
    name: input.file().name(),
    dragging: false,
  }
  fn update(event : @behavior.FileEvent[String]) -> Unit {
    let next = state.next(event)
    if next.dragging != state.dragging {
      if next.dragging {
        zone.set_attr("data-drag", "over")
      } else {
        zone.remove_attr("data-drag")
      }
    }
    state = next
  }
  self.keep(input.file_drop(over => update(Drag(over))))
  self.on(id, "change", () => {
    update(Choose(input.file().name()))
    action()
  })
}

///|
/// Own the subscription for this mount, including fallback delivery on gaps.
pub fn[K, S : Eq, V : Eq] Scope::observe(
  self : Scope,
  fields : Array[@components.Field[K, S, V]],
  read : () -> S?,
  write : (K, V) -> Unit,
  fallback? : S,
) -> Unit {
  self.on_clear(@components.observe(fields, read, write, fallback?))
}
