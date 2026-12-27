///|
let surface : @css.ColorVar = @css.color_var(Hex(0xffffff), dark=Hex(0x172839))

///|
let ink : @css.ColorVar = @css.color_var(Hex(0x172f46), dark=Hex(0xe9f3ff))

///|
let canvas : @css.ColorVar = @css.color_var(Hex(0xf1f5f8), dark=Hex(0x0e1925))

///|
let accent : @css.ColorVar = @css.color_var(Hex(0x006759), dark=Hex(0x65e4ca))

///|
let edge : @css.ColorVar = @css.color_var(Hex(0x687e90), dark=Hex(0x8da3b7))

///|
let row : @css.Style = [
  Display(Flex),
  FlexWrap(Wrap),
  AlignItems(Center),
  JustifyContent(SpaceBetween),
  Gap([Px(12)]),
]

///|
fn stack(space : Int32) -> @css.Style {
  [Display(Grid), Gap([Px(space)]), MinWidth(Zero)]
}

///|
fn panel(space : Int32) -> @css.Style {
  [
    ..stack(space),
    Padding([Px(space)]),
    BorderRadius([Px(16)]),
    Background([Var(surface)]),
  ]
}

///|
let control : @css.Style = [
  Font([Inherit]),
  MinWidth(Zero),
  PaddingInline([Px(14)]),
  PaddingBlock([Px(10)]),
  Border([Px(1), Solid, Var(edge)]),
  BorderRadius([Px(8)]),
  Color(Var(ink)),
  Background([Var(surface)]),
  Focus([Outline([Px(3), Solid, Var(accent)]), OutlineOffset(Px(3))]),
]

///|
pub fn stylesheet(
  usage : @html.Usage,
  optimize~ : Bool = false,
) -> String raise {
  let entries : Array[(String, @html.Role, @css.Style)] = [
    (
      "page",
      @html.Role::Page,
      [
        ..stack(22),
        MarginInline([Auto]),
        MaxWidth(Px(820)),
        Padding([Px(20)]),
        FontFamily([SystemUi, SansSerif]),
        Color(Var(ink)),
        Background([Var(canvas)]),
      ],
    ),
    ("comfortable", @html.Role::Comfortable, panel(24)),
    ("compact", @html.Role::Compact, panel(12)),
    ("row", @html.Role::Row, row),
    ("metric", @html.Role::Metric, [FontSize(Px(32)), FontWeight(700)]),
    ("status", @html.Role::Status, [Color(Var(accent)), FontWeight(600)]),
    ("input", @html.Role::Input, control),
    (
      "button",
      @html.Role::Button,
      [
        ..control,
        Color(Var(surface)),
        Background([Var(accent)]),
        Cursor(Pointer),
      ],
    ),
  ]
  @css.compile(
    entries.filter_map(entry => {
      usage.lookup(entry.1).map(name => (entry.0, name, entry.2))
    }),
    colors=[
      ("surface", surface),
      ("ink", ink),
      ("canvas", canvas),
      ("accent", accent),
      ("edge", edge),
    ],
    optimize~,
  )
}
