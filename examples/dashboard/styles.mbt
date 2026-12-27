///|
pub let accent : @css.ColorVar = @css.color_var(
  Hex(0x3543e9),
  dark=Hex(0x95adff),
)

///|
pub let surface : @css.ColorVar = @css.color_var(
  Hex(0xffffff),
  dark=Hex(0x101925),
)

///|
pub let address : @css.Style = [OverflowWrap(Anywhere)]

///|
pub let card : @css.Style = [
  Display(Flex),
  FlexDirection(Column),
  Gap([Px(12)]),
  Width(Percent(100)),
  BoxSizing(BorderBox),
  Padding([Px(12), Px(16)]),
  BackgroundColor(Var(surface)),
  Child(address, [Color(Var(accent))]),
  Focus([PaddingLeft(Px(20))]),
  Media(MaxWidth(Px(800)), [Gap([Px(8)])]),
]
