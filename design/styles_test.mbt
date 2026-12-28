///|
test "Luna emits only the composed component, with one declaration per slot" {
  let block = @css.compose([@design.card, @design.settings_panel])
  let css = @css.stylesheet([block, block])
  assert_eq(css, @css.stylesheet([block]))
  assert_false(css.contains("20px"))
  assert_true(css.contains("10px"))
  assert_false(css.contains("dashed"))
}
