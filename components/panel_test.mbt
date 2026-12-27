///|
test "escape interpolations and preserve isolated labels" {
  let panel = @components.panel("test", "<x>", "a&b", [
    Input("name", "\" autofocus=\""),
  ])
  assert_true(panel.contains("&lt;x&gt;"))
  assert_true(panel.contains("a&amp;b"))
  assert_false(panel.contains("\" autofocus="))
  assert_true(panel.contains("for=\"test-0\""))
}
