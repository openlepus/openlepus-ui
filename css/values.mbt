///|
pub(all) enum Dimension {
  FitContent
  Zero
  Px(Int32)
  Percent(Int32)
  Auto
  Var(Variable)
  Calc(Expr)
  Min(Array[Expr])
  Max(Array[Expr])
  Clamp(Expr, Expr, Expr)
}

///|
pub(all) enum Query {
  MaxWidth(PaddingValue)
  PrefersReducedMotion(MotionPreference)
  PrefersColorScheme(SchemePreference)
}

///|
pub(all) enum Literal {
  Hex(Int32)
}

///|
pub(all) enum ColorSpace {
  Srgb
}

///|
pub(all) enum ColorValue {
  Hex8(UInt32)
  CurrentColor
  Transparent
  ColorMix(ColorSpace, ColorValue, Double, ColorValue)
  Hex(Int32)
  Var(ColorVar)
}

///|
struct ColorVar {
  light : Literal
  dark : Literal
  identity : Ref[Int32]
}

///|
/// Equal initial colors still have independent identities.
pub fn color_var(light : Literal, dark? : Literal) -> ColorVar {
  { light, dark: dark.unwrap_or(light), identity: Ref(0), }
}

///|
fn Literal::css(self : Literal) -> String raise Invalid {
  let Hex(n) = self
  guard n >= 0 && n <= 0xffffff else {
    raise Invalid("Expected a 24-bit RGB literal")
  }
  let digits = n.to_string(radix=16)
  "#" + "000000"[digits.length():].to_owned() + digits
}

///|
fn Dimension::css(self : Dimension, owner : String) -> String raise Invalid {
  let kinds : Array[Kind] = [Length, Percentage]
  match self {
    Var(v) => Expr::Var(v).emit(owner, kinds)
    Calc(x) => x.emit(owner, kinds, calc=true)
    Min(xs) => Expr::Min(xs).emit(owner, kinds)
    Max(xs) => Expr::Max(xs).emit(owner, kinds)
    Clamp(a, b, c) => Expr::Clamp(a, b, c).emit(owner, kinds)
    Zero => "0"
    FitContent => "fit-content"
    Auto => "auto"
    Px(n) => "\{n}px"
    Percent(n) => "\{n}%"
  }
}

///|
priv struct Context {
  anchors : Array[(Anchor, String)]
  entries : Array[(String, String, Style)]
  colors : Array[(String, ColorVar)]
}

///|
fn Context::ref_name(
  self : Context,
  target : Style,
  path : String,
) -> String raise Invalid {
  let mut found : String? = None
  for entry in self.entries {
    if physical_equal(entry.2, target) {
      guard found is None else {
        raise Invalid(path + ": ambiguous style reference")
      }
      found = Some("." + entry.1)
    }
  }
  if found is Some(name) {
    return name
  }
  raise Invalid(path + ": referenced style is missing from this build")
}

///|
fn Context::color(
  self : Context,
  value : ColorValue,
  path : String,
) -> String raise Invalid {
  match value {
    Hex8(v) => hex8(v)
    CurrentColor => "currentColor"
    Transparent => "transparent"
    ColorMix(Srgb, a, n, b) => {
      guard n >= 0 && n <= 100 else {
        raise Invalid(path + ": color percentage")
      }
      "color-mix(in srgb," +
      self.color(a, path) +
      " " +
      n.to_string() +
      "%," +
      self.color(b, path) +
      ")"
    }
    Hex(n) => Literal::Hex(n).css()
    Var(v) => {
      for pair in self.colors {
        if physical_equal(pair.1.identity, v.identity) {
          return "var(--" + pair.0 + ")"
        }
      }
      raise Invalid(path + ": unregistered color")
    }
  }
}
