///|
test "observe invalidates a gap, skips unchanged fields and detaches" {
  let source : @signals.Signal[(Int32, Int32)?] = @signals.signal(None)
  let writes = []
  let stop = @components.observe(
    [@components.field("first", (p : (Int32, Int32)) => p.0)],
    () => source.get(),
    (k, v) => writes.push((k, v)),
  )
  source.set(Some((1, 2)))
  source.set(Some((1, 3)))
  source.set(None)
  source.set(Some((1, 3)))
  stop()
  source.set(Some((2, 3)))
  assert_eq(writes, [("first", 1), ("first", 1)])
}

///|
test "editor shares localized labels and positional identifiers" {
  let editor = @components.editor(
    "items",
    "row",
    [("name", i => "field-\{i}")],
    remove=("delete", i => "remove-\{i}"),
    add=("new", "add"),
  )
  let labels = []
  editor.labels(3, (id, msg) => labels.push((id, msg)))
  assert_eq(labels, [("field-3", "name"), ("remove-3", "delete")])
  let markup = @html.render(editor.nodes(msg => "<" + msg + ">"))
  assert_true(markup.contains("&lt;name&gt;"))
  assert_true(markup.contains("&lt;delete&gt;"))
  assert_true(markup.contains("&lt;new&gt;"))
}
