///|
test "dynamic roots survive and unused component rules are absent" {
  let refs = @html.Usage::new()
  let button = refs.register(Button)
  assert_eq(refs.register(Button), button)
  assert_eq(refs.lookup(Compact), None)
  let css = @design.stylesheet(refs, optimize=true)
  assert_true(css.contains("." + button + ":focus"))
  assert_false(css.contains("display:grid"))
}
