///|
pub fn status(selector : String, state : String, text : String) -> Unit {
  let node = select(selector)
  node.set_attr("data-state", state)
  node.set_text(text)
}

///|
pub fn remove_form(control : String) -> Unit {
  let node = by_id(control)
  if node.exists() {
    node.closest("form").remove()
  }
}

///|
pub fn activate(template : String) -> Unit {
  let node = by_id(template)
  if node.exists() {
    node.activate()
  }
}

///|
pub fn reveal_link(selector : String) -> String {
  let link = select(selector)
  link.remove_attr("hidden")
  link.href()
}

///|
pub fn mount(id : String, template : String) -> Unit {
  by_id(id).mount(by_id(template))
}

///|
pub fn set_inert(id : String, flag : Bool) -> Unit {
  by_id(id).toggle_attr("inert", flag)
}

///|
pub fn inert(id : String) -> Bool {
  by_id(id).has_attr("inert")
}

///|
pub fn set_flag(id : String, name : String, flag : Bool) -> Unit {
  by_id(id).toggle_attr(name, flag)
}

///|
pub fn set_group_disabled(selector : String, disabled : Bool) -> Unit {
  each(selector, node => node.toggle_attr("disabled", disabled))
}

///|
pub fn hide_field(id : String, hidden : Bool) -> Unit {
  by_id(id).parent().toggle_attr("hidden", hidden)
}

///|
pub fn set_active(id : String, flag : Bool, center~ : Bool = false) -> Unit {
  let node = by_id(id)
  node.toggle("active", flag)
  if center {
    node.center()
  }
}

///|
pub fn set_choice(attribute : String, value : String) -> Unit {
  each("[" + attribute + "]", node => {
    node.set_attr("aria-pressed", (node.attr(attribute) == value).to_string())
  })
}

///|
pub fn indicator(
  id : String,
  marker~ : String,
  active_class~ : String,
  active~ : Bool,
  label~ : String,
  text~ : String,
) -> Unit {
  let node = by_id(id)
  node.find(marker).toggle(active_class, active)
  node.find(label).set_text(text)
}

///|
pub fn field_value(id : String) -> String {
  let n = by_id(id)
  if n.attr("type") == "checkbox" {
    if n.checked() {
      "1"
    } else {
      "0"
    }
  } else {
    n.value()
  }
}

///|
pub fn set_field_value(id : String, data : String) -> Unit {
  let n = by_id(id)
  if n.attr("type") == "checkbox" {
    n.set_checked(data != "0")
  } else {
    n.set_value(data)
  }
}

///|
pub fn table_rows(
  id : String,
  rows : Array[Array[String]],
  template~ : String,
  empty_template~ : String,
  empty~ : String,
  cell_attribute? : (Int32, String),
) -> Unit {
  let body = by_id(id)
  let blank = rows.is_empty() && empty != ""
  if body.has_attr("data-empty") != blank {
    body.clear()
    body.toggle_attr("data-empty", blank)
  }
  let values = if blank { [[empty]] } else { rows }
  let proto = by_id(if blank { empty_template } else { template })
  body.trim(values.length())
  for i, cells in values {
    if i == body.length() {
      body.append(proto.clone_template())
    }
    let row = body.child(i)
    for j, v in cells {
      let cell = row.child(j)
      let target = if cell.length() > 0 { cell.child(0) } else { cell }
      target.set_text(v)
      if !blank && cell_attribute is Some((start, key)) && j >= start {
        target.set_attr(key, v)
      }
    }
  }
}
