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
pub fn stylesheet(optimize~ : Bool = false) -> String raise {
  @css.compile(
    [
      (
        "page",
        @html.Role::Page.text(),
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
      ("comfortable", @html.Role::Comfortable.text(), panel(24)),
      ("compact", @html.Role::Compact.text(), panel(12)),
      ("row", @html.Role::Row.text(), row),
      ("metric", @html.Role::Metric.text(), [FontSize(Px(32)), FontWeight(700)]),
      (
        "status",
        @html.Role::Status.text(),
        [Color(Var(accent)), FontWeight(600)],
      ),
      ("input", @html.Role::Input.text(), control),
      (
        "button",
        @html.Role::Button.text(),
        [
          ..control,
          Color(Var(surface)),
          Background([Var(accent)]),
          Cursor(Pointer),
        ],
      ),
    ],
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
