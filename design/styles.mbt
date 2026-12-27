///|
let row : @css.Style = [
  Display(Flex),
  FlexWrap(Wrap),
  AlignItems(Center),
  JustifyContent(SpaceBetween),
  Gap([Px(12)]),
]

///|
pub fn stack(space : Int32) -> @css.Style {
  [Display(Grid), Gap([Px(space)]), MinWidth(Zero)]
}

///|
pub fn surface(space : Int32) -> @css.Style {
  [
    ..stack(space),
    subtle_border,
    Padding([Px(space)]),
    BorderRadius([Px(16)]),
    Background([Var(c_surface)]),
  ]
}

///|
let control : @css.Style = [
  Font([Inherit]),
  MinWidth(Zero),
  PaddingInline([Px(14)]),
  PaddingBlock([Px(10)]),
  Border([Px(1), Solid, Var(c_control)]),
  control_radius,
  Color(Var(c_text)),
  Background([Var(c_surface)]),
  Focus([Outline([Px(3), Solid, Var(c_accent)]), OutlineOffset(Px(3))]),
]

///|
pub let primary_button : @css.Style = [
  ..control,
  control_height,
  Color(Var(c_surface)),
  Background([Var(c_accent)]),
  BorderColor([Var(c_accent)]),
  Cursor(Pointer),
]

///|
pub let disabled_control : @css.Style = [
  Color(Var(c_muted)),
  Background([Var(c_soft)]),
  BorderColor([Var(c_border)]),
  Cursor(NotAllowed),
]

///|
pub fn stylesheet(
  usage : @html.Usage,
  optimize~ : Bool = false,
  sheet~ : @css.Stylesheet = [],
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
        Color(Var(c_text)),
        Background([Var(c_soft)]),
      ],
    ),
    ("comfortable", @html.Role::Comfortable, surface(24)),
    ("compact", @html.Role::Compact, surface(12)),
    ("row", @html.Role::Row, row),
    ("metric", @html.Role::Metric, [FontSize(Px(32)), FontWeight(700)]),
    ("status", @html.Role::Status, [Color(Var(c_accent)), FontWeight(600)]),
    ("input", @html.Role::Input, control),
    ("button", @html.Role::Button, primary_button),
  ]
  let active = entries.filter_map(entry => {
    usage.lookup(entry.1).map(name => (entry.0, name, entry.2))
  })
  let base : @css.Stylesheet = active.map(entry => Include(entry.2))
  @css.compile(active, sheet=[..base, ..sheet], colors~, optimize~)
}

///|
pub let muted_caption : @css.Style = [caption, Color(Var(c_sub))]

///|
/// Apply to an existing flex row.
pub fn spread(space : Int32) -> @css.Style {
  [FlexWrap(Wrap), JustifyContent(SpaceBetween), Gap([Px(space)])]
}

///|
pub let metric : @css.Style = [
  FontSize(Px(22)),
  FontWeight(630),
  LetterSpacing(Em(-0.03)),
  OverflowWrap(Anywhere),
]

///|
pub fn columns(min_width : Int32) -> @css.StyleItem {
  GridTemplateColumns([
    AutoFit([MinMax(Min([Percent(100), Px(min_width)]), Fr(1))]),
  ])
}

///|
pub let form_grid : @css.Style = [
  Display(Grid),
  GridTemplateColumns([Repeat(2, [MinMax(Zero, Fr(1))])]),
  Gap([Px(10)]),
]
