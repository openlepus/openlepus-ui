///|
test "editor shares localized labels and local input references" {
  let editor = @components.editor("items", ["name"], remove="delete", add="new")
  let markup = @html.render(editor.nodes(msg => "<" + msg + ">"))
  assert_false(markup.contains("input id="))
  assert_true(markup.contains("&lt;name&gt;"))
  assert_true(markup.contains("&lt;delete&gt;"))
  assert_true(markup.contains("&lt;new&gt;"))
}
