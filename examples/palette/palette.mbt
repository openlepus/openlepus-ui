///|
using @css {type Literal}

///|
/// The complete OpenLepus dashboard palette.
pub struct Palette {
  page : Literal
  surface : Literal
  text : Literal
  sub : Literal
  muted : Literal
  border : Literal
  grid : Literal
  soft : Literal
  accent : Literal
  secondary : Literal
  positive : Literal
  control : Literal
  track : Literal
  dots : Literal
  glow : Literal
  warn : Literal
  negative : Literal
}

///|
pub let light : Palette = {
  page: Hex(0xffffff),
  surface: Hex(0xffffff),
  text: Hex(0x111b31),
  sub: Hex(0x44536d),
  muted: Hex(0x596980),
  border: Hex(0xdce3ee),
  grid: Hex(0xdce5f1),
  soft: Hex(0xf2f6fb),
  accent: Hex(0x3543e9),
  secondary: Hex(0x007e78),
  positive: Hex(0x007555),
  control: Hex(0x7f90a7),
  track: Hex(0xc2cfef),
  dots: Hex(0xacbee4),
  glow: Hex(0xe7edff),
  warn: Hex(0x914206),
  negative: Hex(0xfff4df),
}

///|
pub let dark : Palette = {
  page: Hex(0x0b101a),
  surface: Hex(0x101925),
  text: Hex(0xedf3ff),
  sub: Hex(0xb9c7de),
  muted: Hex(0x9cacc4),
  border: Hex(0x29364a),
  grid: Hex(0x2b394f),
  soft: Hex(0x192638),
  accent: Hex(0x95adff),
  secondary: Hex(0x47dfc4),
  positive: Hex(0x57e4ae),
  control: Hex(0x657a98),
  track: Hex(0x435579),
  dots: Hex(0x465f8e),
  glow: Hex(0x17284a),
  warn: Hex(0xffc482),
  negative: Hex(0x342617),
}
