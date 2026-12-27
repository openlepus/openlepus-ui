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
