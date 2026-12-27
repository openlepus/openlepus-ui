///|
test "spread, fallback, nested scope and returning to parent" {
  let base : Array[@css.StyleItem] = [
    Display(Block),
    Display(Flex),
    Padding([Px(12)]),
  ]
  let s = @css.style(
    [
      ..base,
      PaddingLeft(Px(16)),
      Hover([Padding([Px(8)])]),
      FlexDirection(Column),
    ],
  )
  let entries = [("panel", "a", s)]
  assert_eq(
    @css.compile(entries),
    ".a{display:block;display:flex;padding:12px;padding-left:16px}.a:hover{padding:8px}.a{flex-direction:column}",
  )
  assert_true(@css.compile(entries, pretty=true).contains("display: flex"))
}

///|
test "invalid padding points to its owner" {
  let s = @css.style([Padding([Px(-1)])])
  try @css.compile([("panel", "a", s)]) catch {
    @css.Invalid(message) => assert_true(message.contains("panel"))
    e => raise e
  } noraise {
    _ => fail("accepted negative padding")
  }
}

///|
test "equal defaults remain independently assignable" {
  let a = @css.color_var(Hex(0), dark=Hex(1))
  let b = @css.color_var(Hex(0), dark=Hex(2))
  let parent = @css.style([Margin([Px(-1), Auto]), Width(Auto)])
  let child = @css.style([
    Parent(parent, [Color(Var(a)), BackgroundColor(Var(b))]),
  ])
  let sheet = @css.compile([("parent", "a", parent), ("child", "b", child)], colors=[
    ("a", a),
    ("b", b),
  ])
  assert_true(sheet.contains("--a:#000001;--b:#000002"))
  assert_true(sheet.contains(".a>.b{color:var(--a);background-color:var(--b)}"))
  assert_true(sheet.contains("margin:-1px auto;width:auto"))
}

///|
test "reject unknown style and variable references" {
  let missing = @css.style([])
  let token = @css.color_var(Hex(0))
  for
    rule in [
      @css.StyleItem::Child(missing, []),
      Color(Var(token)),
      Gap([]),
      Margin([]),
      Width(Px(-1)),
    ] {
    try @css.compile([("fixture", "a", @css.style([rule]))]) catch {
      @css.Invalid(msg) => assert_true(msg.contains("fixture"))
      e => raise e
    } noraise {
      _ => fail("accepted invalid input")
    }
  }
}

///|
test "reject ambiguous references to the same array" {
  let a : @css.Style = [Display(Grid)]
  try
    @css.compile([("a", "a", a), ("b", "b", a), ("parent", "c", [Child(a, a)])])
  catch {
    @css.Invalid(msg) => assert_true(msg.contains("ambiguous"))
    e => raise e
  } noraise {
    _ => fail("accepted ambiguous reference")
  }
}

///|
test "relative selectors keep the styled element and its sibling distinct" {
  let port : @css.Style = [
    Adjacent(@css.Self, [Display(Grid)]),
    Has(Adjacent(@css.Self), [Padding([Px(8)])]),
    Child(@css.Button, [Enabled([Color(Hex(0x123456))])]),
    Descendant(@css.Ul, [Empty([Display(None)])]),
  ]
  assert_eq(
    @css.compile([("port", "p", port)]),
    ".p+.p{display:grid}.p:has(+.p){padding:8px}.p>button:enabled{color:#123456}.p ul:empty{display:none}",
  )
}

///|
test "relative targets resolve style identity, including matching declarations" {
  let a : @css.Style = [Display(Grid)]
  let b : @css.Style = [..a]
  let root : @css.Style = [
    Adjacent(a, [Display(Flex)]),
    Has(Child(b), [Display(Block)]),
    Descendant(a, [Display(None)]),
  ]
  assert_eq(
    @css.compile(
      [("a", "a", a), ("b", "b", b), ("r", "r", root)],
      optimize=true,
    ),
    ".a,.b{display:grid}.r+.a{display:flex}.r:has(>.b){display:block}.r .a{display:none}",
  )
  try @css.compile([("r", "r", root)]) catch {
    @css.Invalid(msg) => assert_true(msg.contains("r[0]"))
    e => raise e
  } noraise {
    _ => fail("missing style accepted")
  }
}

///|
test "merge exact neighbors without crossing media, fallback order or has" {
  let a : @css.Style = [
    Display(Block),
    Display(Grid),
    Hover([Display(Block), Display(Grid)]),
    Focus([Display(Grid), Display(Block)]),
    Media(MaxWidth(Px(400)), [Display(Grid), Display(Block)]),
    Display(Grid),
    Display(Block),
    Has(Child(@css.Element::Span), [Display(Grid), Display(Block)]),
  ]
  let args = [("a", "a", a)]
  assert_false(@css.compile(args).contains(".a,.a:hover"))
  assert_eq(
    @css.compile(args, optimize=true),
    ".a,.a:hover{display:block;display:grid}.a:focus{display:grid;display:block}@media (max-width:400px){.a{display:grid;display:block}}.a{display:grid;display:block}.a:has(>span){display:grid;display:block}",
  )
}

///|
test "direct style targets compose with element targets in the same rule list" {
  let row : @css.Style = [Display(Grid)]
  let panel : @css.Style = [
    Child(row, [Display(Flex)]),
    Child(@css.Button, [Display(Block)]),
    Parent(row, [Display(None)]),
    Has(Adjacent(row), [Display(Grid)]),
    Has(Descendant(row), [Display(Flex)]),
    Parent(@css.Div, [Display(Block)]),
  ]
  assert_eq(
    @css.compile([("row", "a", row), ("panel", "b", panel)]),
    ".a{display:grid}.b>.a{display:flex}.b>button{display:block}.a>.b{display:none}.b:has(+.a){display:grid}.b:has(.a){display:flex}div>.b{display:block}",
  )
}
