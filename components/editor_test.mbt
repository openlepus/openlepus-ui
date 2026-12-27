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
