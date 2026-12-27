///|
test "escape interpolations and preserve isolated labels" {
  let panel = @html.render([
    panel(
      @i18n.locale("en"),
      @html.Usage::new(),
      key="regular",
      style=Comfortable,
      title="<x>",
      identifier="a&b",
      host="\" autofocus=\"",
    ),
  ])
  assert_true(panel.contains("&lt;x&gt;"))
  assert_true(panel.contains("a&amp;b"))
  assert_false(panel.contains("\" autofocus="))
  assert_true(panel.contains("for=\"regular-2\""))
}
