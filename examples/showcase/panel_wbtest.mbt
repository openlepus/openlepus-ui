///|
test "escape interpolations and preserve isolated labels" {
  let panel = @html.render([
    panel(
      @i18n.locale("en"),
      key="regular",
      style=comfortable,
      title="<x>",
      identifier="a&b",
      host="\" autofocus=\"",
    ).lower({ entries: [], }),
  ])
  assert_true(panel.contains("&lt;x&gt;"))
  assert_true(panel.contains("a&amp;b"))
  assert_false(panel.contains("\" autofocus="))
  assert_true(panel.contains("for=\"regular-2\""))
}
