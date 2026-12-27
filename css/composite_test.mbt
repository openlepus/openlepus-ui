///|
test "grid functions, transforms and environment operands" {
  let s : @css.Style = [
    GridTemplateColumns([Repeat(2, [MinMax(Zero, Fr(1.75))]), Auto]),
    GridTemplateRows([FitContent(Percent(48)), Px(80)]),
    GridColumn(Integer(-2)),
    PaddingBottom(Max([Px(32), Env(SafeAreaInsetBottom)])),
    Transform([TranslateY(Percent(-50)), Rotate(Deg(180))]),
  ]
  assert_eq(
    @css.compile([("panel", "a", s)]),
    ".a{grid-template-columns:repeat(2,minmax(0,1.75fr)) auto;grid-template-rows:fit-content(48%) 80px;grid-column:-2;padding-bottom:max(32px,env(safe-area-inset-bottom));transform:translateY(-50%) rotate(180deg)}",
  )
}

///|
test "ordered shorthands retain their resets and quote text" {
  let s : @css.Style = [
    Border([Px(1), Solid, Hex(0xfedcba)]),
    BorderTop([Zero]),
    Outline([Px(3), Dashed, CurrentColor]),
    Font([
      Italic,
      Weight(600),
      Px(14),
      LineHeight(Number(1.5)),
      Family([Named("A B"), SystemUi, SansSerif]),
    ]),
    Content(Text("")),
  ]
  assert_eq(
    @css.compile([("type", "a", s)]),
    ".a{border:1px solid #fedcba;border-top:0;outline:3px dashed currentColor;font:italic 600 14px/1.5 \"A B\",system-ui,sans-serif;content:\"\"}",
  )
  let output = @css.compile([
    ("safe", "a", [Content(Text("x\";display:none;\\\n</style>"))]),
  ])
  assert_false(output.contains("</style>"))
  assert_true(output.contains("x\\\";display:none;"))
}

///|
test "gradient layers, filters and multiple shadows" {
  let s : @css.Style = [
    Background([
      Layer(
        LinearGradient(ToRight, [Stop(Hex(0), Px(1)), Stop(Transparent, Px(1))]),
        [Zero, Zero],
        [Percent(12.5), Percent(100)],
      ),
      Hex8(0x001122ff),
    ]),
    Filter([
      Brightness(0),
      Invert(1),
      DropShadow(Px(0), Px(15), Px(12), Hex8(0x1415301c)),
    ]),
    BoxShadow([
      Shadow(
        Zero,
        Zero,
        Zero,
        Px(4),
        ColorMix(Srgb, CurrentColor, 14, Transparent),
      ),
      Inset(Px(-1), Zero, Px(1), Zero, Hex(0)),
    ]),
  ]
  assert_eq(
    @css.compile([("art", "a", s)]),
    ".a{background:linear-gradient(to right,#000000 1px,transparent 1px) 0 0/12.5% 100%,#001122ff;filter:brightness(0) invert(1) drop-shadow(0px 15px 12px #1415301c);box-shadow:0 0 0 4px color-mix(in srgb,currentColor 14%,transparent),inset -1px 0 1px 0 #000000}",
  )
}

///|
test "reject malformed composite values before emitting a stylesheet" {
  let cases : @css.Style = [
    GridTemplateRows([]),
    GridTemplateColumns([Repeat(0, [Auto])]),
    GridTemplateColumns([MinMax(Fr(1), Auto)]),
    GridTemplateColumns([AutoFit([Fr(1)])]),
    GridTemplateColumns([AutoFill([Px(1)]), AutoFit([Px(1)])]),
    GridTemplateColumns([Repeat(2, [Repeat(2, [Px(1)])])]),
    GridRow(Integer(0)),
    GridColumn(Span(0)),
    Transform([None, Rotate(Deg(10))]),
    Transform([Rotate(Px(1))]),
    Filter([Blur(Px(-1))]),
    Filter([Invert(0.0 / 0.0)]),
    BoxShadow([Shadow(Zero, Zero, Px(-1), Zero, CurrentColor)]),
    Border([Solid, Dashed]),
    BorderTop([Px(1), Px(2)]),
    Outline([Transparent, Hex(0)]),
    Font([]),
    Font([Px(12), Family([])]),
    Font([Inherit, Caption]),
    Font([LineHeight(Number(1)), Px(12), Family([Serif])]),
    Background([CurrentColor, Transparent]),
    Background([
      RepeatingLinearGradient(ToRight, [
        Range(Transparent, Px(2), Ms(3)),
        Color(CurrentColor),
      ]),
    ]),
    MaskImage([
      RepeatingLinearGradient(Angle(Px(3)), [
        Color(CurrentColor),
        Color(Transparent),
      ]),
    ]),
    Background([Layer(Transparent, [Zero], [Px(2)])]),
    Background([LinearGradient(ToLeft, [Color(CurrentColor)])]),
    Background([Paint(ColorMix(Srgb, Transparent, 101, CurrentColor))]),
  ]
  for i, x in cases {
    try @css.compile([("bad", "a", [x])]) catch {
      @css.Invalid(_) => ()
      e => raise e
    } noraise {
      _ => fail("accepted invalid case \{i}")
    }
  }
}

///|
test "double stops serialize consistently across image consumers" {
  let stops : Array[@css.ColorStop] = [
    Range(Hex(0x123456), Zero, Percent(6)),
    Range(Transparent, Percent(6), Percent(13)),
  ]
  let image = "repeating-linear-gradient(90deg,#123456 0 6%,transparent 6% 13%)"
  let style : @css.Style = [
    Background([RepeatingLinearGradient(Angle(Deg(90)), stops)]),
    BackgroundImage([RepeatingLinearGradient(Angle(Deg(90)), stops)]),
    MaskImage([RepeatingLinearGradient(Angle(Deg(90)), stops)]),
  ]
  assert_eq(
    @css.compile([("x", "a", style)]),
    ".a{background:" +
    image +
    ";background-image:" +
    image +
    ";mask-image:" +
    image +
    "}",
  )
}

///|
test "semantic element selectors and display values" {
  let tags : Array[@css.Element] = [
    Article,
    Aside,
    B,
    Nav,
    Option,
    Select,
    Small,
    Table,
    Tbody,
    Thead,
    Tr,
  ]
  assert_eq(
    @css.compile([], sheet=[
      Group(tags.map(t => @css.tag(t)), [Display(InlineBlock)]),
      Global(@css.tag(Section), [Display(Contents)]),
    ]),
    "article,aside,b,nav,option,select,small,table,tbody,thead,tr{display:inline-block}section{display:contents}",
  )
}
