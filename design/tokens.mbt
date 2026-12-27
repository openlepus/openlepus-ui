///|
pub let c_page : @css.ColorVar = @css.color_var(
  Hex(0xffffff),
  dark=Hex(0x0b101a),
)

///|
pub let c_surface : @css.ColorVar = @css.color_var(
  Hex(0xffffff),
  dark=Hex(0x101925),
)

///|
pub let c_text : @css.ColorVar = @css.color_var(
  Hex(0x111b31),
  dark=Hex(0xedf3ff),
)

///|
pub let c_sub : @css.ColorVar = @css.color_var(
  Hex(0x44536d),
  dark=Hex(0xb9c7de),
)

///|
pub let c_muted : @css.ColorVar = @css.color_var(
  Hex(0x596980),
  dark=Hex(0x9cacc4),
)

///|
pub let c_border : @css.ColorVar = @css.color_var(
  Hex(0xdce3ee),
  dark=Hex(0x29364a),
)

///|
pub let c_grid : @css.ColorVar = @css.color_var(
  Hex(0xdce5f1),
  dark=Hex(0x2b394f),
)

///|
pub let c_soft : @css.ColorVar = @css.color_var(
  Hex(0xf2f6fb),
  dark=Hex(0x192638),
)

///|
pub let c_accent : @css.ColorVar = @css.color_var(
  Hex(0x3543e9),
  dark=Hex(0x95adff),
)

///|
pub let c_secondary : @css.ColorVar = @css.color_var(
  Hex(0x007e78),
  dark=Hex(0x47dfc4),
)

///|
pub let c_positive : @css.ColorVar = @css.color_var(
  Hex(0x007555),
  dark=Hex(0x57e4ae),
)

///|
pub let c_control : @css.ColorVar = @css.color_var(
  Hex(0x7f90a7),
  dark=Hex(0x657a98),
)

///|
pub let c_track : @css.ColorVar = @css.color_var(
  Hex(0xc2cfef),
  dark=Hex(0x435579),
)

///|
pub let c_dots : @css.ColorVar = @css.color_var(
  Hex(0xacbee4),
  dark=Hex(0x465f8e),
)

///|
pub let c_glow : @css.ColorVar = @css.color_var(
  Hex(0xe7edff),
  dark=Hex(0x17284a),
)

///|
pub let c_warn : @css.ColorVar = @css.color_var(
  Hex(0x914206),
  dark=Hex(0xffc482),
)

///|
pub let c_negative : @css.ColorVar = @css.color_var(
  Hex(0xfff4df),
  dark=Hex(0x342617),
)

///|
pub let colors : Array[(String, @css.ColorVar)] = [
  ("page", c_page),
  ("surface", c_surface),
  ("text", c_text),
  ("sub", c_sub),
  ("muted", c_muted),
  ("border", c_border),
  ("grid", c_grid),
  ("soft", c_soft),
  ("accent", c_accent),
  ("secondary", c_secondary),
  ("positive", c_positive),
  ("control", c_control),
  ("track", c_track),
  ("dots", c_dots),
  ("glow", c_glow),
  ("warn", c_warn),
  ("negative", c_negative),
]

///|
pub const TOUCH = 44

///|
pub const GAP = 8

///|
pub let control_height : @css.StyleItem = MinHeight(Px(TOUCH))

///|
pub let field_gap : @css.StyleItem = Gap([Px(GAP)])

///|
pub let touch_square : @css.Style = [Width(Px(TOUCH)), Height(Px(TOUCH))]

///|
pub let centered_row : @css.Style = [Display(Flex), AlignItems(Center)]

///|
pub let icon_control : @css.Style = [..touch_square, Color(Var(c_sub))]

///|
pub let scope_hint : @css.Style = [
  Gap([Px(6)]),
  FontSize(Px(13)),
  Color(Var(c_sub)),
]

///|
pub let separator : @css.Style = [
  Height(Px(18)),
  Width(Px(1)),
  Background([Var(c_border)]),
  Margin([Px(0), Px(GAP), Px(0), Px(2 * GAP)]),
]

///|
pub let control_radius : @css.StyleItem = BorderRadius([Px(6)])

///|
pub let subtle_border : @css.StyleItem = Border([Px(1), Solid, Var(c_border)])

///|
pub let caption : @css.StyleItem = FontSize(Px(13))

///|
pub let card : @css.Style = [MinWidth(Px(0)), Padding([Px(20), Px(0)])]

///|
pub let settings_panel : @css.Style = [
  Display(Grid),
  Gap([Px(4)]),
  Padding([Px(10), Px(0)]),
]

///|
pub let split_row : @css.Style = [
  ..centered_row,
  JustifyContent(SpaceBetween),
  field_gap,
]

///|
/// A distinct identity lets contextual selectors target actions alone.
pub let actions : @css.Style = [..centered_row]

///|
pub let editor_panel : @css.Style = [
  Display(Grid),
  Gap([Px(12)]),
  Padding([Px(10), Px(0)]),
  MinWidth(Px(0)),
]
