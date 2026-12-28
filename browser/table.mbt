///|
pub fn Node::trim(self : Node, count : Int32) -> Unit {
  while self.length() > count.max(0) {
    self.child(self.length() - 1).remove()
  }
}

///|
pub fn Node::write_row(
  self : Node,
  template : Node,
  index : Int32,
  values : Array[String],
) -> Unit {
  if self.length() == index {
    self.append(template.clone_template())
  }
  let row = self.child(index)
  for i, value in values {
    row.child(i).set_text(value)
  }
}

///|
/// Populate a table from the adjacent static template, preserving its column markup.
pub fn Node::table(self : Node, rows : Array[Array[String]]) -> Unit {
  let table = self.next().clone_template()
  let body = table.find("tbody")
  let sample = body.child(0)
  let cell = sample.child(0)
  body.clear()
  for values in rows {
    let row = sample.clone(false)
    for value in values {
      let td = cell.clone(false)
      td.set_text(value)
      row.append(td)
    }
    body.append(row)
  }
  self.clear()
  self.append(table)
  self.reset_scroll()
}

///|
pub fn Node::table_labels(
  self : Node,
  label : String,
  columns : Array[String],
) -> Unit {
  let table = self.find("table")
  table.set_attr("aria-label", label)
  let header = table.find("thead").child(0)
  for i, column in columns {
    if i == header.length() {
      header.append(header.child(0).clone(false))
    }
    let node = header.child(i)
    node.set_attr("scope", "col")
    node.set_text(column)
  }
}
