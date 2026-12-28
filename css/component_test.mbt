///|
test "isolated components share atoms and ordered overlaps stay intact" {
  let (names, css) = @css.component_styles([
    [Display(Flex), Padding([Px(8)])],
    [Display(Flex)],
  ])
  assert_true(names[0].contains(names[1]))
  assert_true(names[1].has_prefix("_"))
  assert_eq(css.split("display:flex").count(), 2)
  let (fallback, css) = @css.component_styles([
    [PaddingLeft(Px(24)), Padding([Px(8)])],
    [Padding([Px(8)]), PaddingLeft(Px(24))],
  ])
  assert_eq(fallback, ["u0", "u1"])
  assert_eq(
    css, ".u0{padding-left:24px;padding:8px}.u1{padding:8px;padding-left:24px}",
  )
}

///|
test "fold physical sides without moving later overrides" {
  let a : @css.Style = [
    PaddingTop(Px(4)),
    PaddingRight(Px(8)),
    PaddingBottom(Px(4)),
    PaddingLeft(Px(8)),
    PaddingLeft(Px(1)),
  ]
  assert_eq(
    @css.compile([("a", "a", a)], optimize=true),
    ".a{padding:4px 8px;padding-left:1px}",
  )
  let (names, css) = @css.component_styles([
    [Hover([Display(Grid)])],
    [Display(Grid), Display(Flex)],
  ])
  assert_eq(names, ["u0", "u1"])
  assert_eq(css, ".u0:hover{display:grid}.u1{display:grid;display:flex}")
}
