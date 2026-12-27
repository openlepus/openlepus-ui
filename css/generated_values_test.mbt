///|
test "references, units and list separators from the upstream grammar" {
  let sheet = @css.compile([
    (
      "sample",
      "a",
      [
        Position(Sticky),
        Height(Rem(2.5)),
        BorderRadius([Px(4), Percent(10.0)]),
        Overflow([Hidden, Auto]),
        TransitionDuration([Ms(120.0), S(0.25)]),
        GridColumnStart(Integer(-1)),
        GridColumnEnd(Integer(2)),
        Opacity(Number(0.75)),
        ZIndex(Integer(-4)),
      ],
    ),
  ])
  assert_eq(
    sheet, ".a{position:sticky;height:2.5rem;border-radius:4px 10%;overflow:hidden auto;transition-duration:120ms,0.25s;grid-column-start:-1;grid-column-end:2;opacity:0.75;z-index:-4}",
  )
}

///|
test "reject invalid generated ranges, list lengths and nonfinite values" {
  let invalid : @css.Style = [
    Height(Px(-1)),
    GridColumnStart(Integer(0)),
    Overflow([]),
    Overflow([Scroll, Auto, Visible]),
    TransitionDuration([Ms(-1.0)]),
    FlexGrow(Number(-1.0)),
    Opacity(Number(0.0 / 0.0)),
  ]
  for rule in invalid {
    try @css.compile([("test", "a", [rule])]) catch {
      @css.Invalid(msg) => assert_true(msg.contains("test[0]"))
      e => raise e
    } noraise {
      _ => fail("invalid generated rule was accepted")
    }
  }
}

///|
test "generated color properties can share a typed palette reference" {
  let c = @css.color_var(Hex(0x123456))
  let sheet = @css.compile(
    [
      (
        "test",
        "a",
        [OutlineColor(Var(c)), BorderColor([Var(c), Hex(0x112233)])],
      ),
    ],
    colors=[("b", c)],
  )
  assert_true(
    sheet.contains(".a{outline-color:var(--b);border-color:var(--b) #112233}"),
  )
}
