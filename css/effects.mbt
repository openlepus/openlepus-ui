///|
pub(all) enum TransformValue {
  None
  TranslateX(Expr)
  TranslateY(Expr)
  Translate(Expr, Expr)
  Rotate(Expr)
  Scale(Double)
  ScaleX(Double)
  ScaleY(Double)
  Matrix(Double, Double, Double, Double, Double, Double)
}

///|
fn transforms(
  xs : Array[TransformValue],
  path : String,
) -> String raise Invalid {
  guard !xs.is_empty() else { raise Invalid(path + ": empty transform") }
  xs
  .map(x => {
    match x {
      None if xs.length() == 1 => "none"
      None => raise Invalid(path + ": none must stand alone")
      TranslateX(a) => "translateX(" + a.size(path) + ")"
      TranslateY(a) => "translateY(" + a.size(path) + ")"
      Translate(a, b) => "translate(" + a.size(path) + "," + b.size(path) + ")"
      Rotate(a) => "rotate(" + a.argument(path, [Angle]) + ")"
      Scale(n) => "scale(" + decimal(n, path) + ")"
      ScaleX(n) => "scaleX(" + decimal(n, path) + ")"
      ScaleY(n) => "scaleY(" + decimal(n, path) + ")"
      Matrix(a, b, c, d, e, f) =>
        "matrix(" +
        [a, b, c, d, e, f].map(n => decimal(n, path)).join(",") +
        ")"
    }
  })
  .join(" ")
}

///|
pub(all) enum FilterValue {
  None
  Brightness(Double)
  Invert(Double)
  Grayscale(Double)
  Contrast(Double)
  Saturate(Double)
  Sepia(Double)
  Opacity(Double)
  Blur(Expr)
  HueRotate(Expr)
  DropShadow(Expr, Expr, Expr, ColorValue)
}

///|
fn Context::filters(
  self : Context,
  xs : Array[FilterValue],
  path : String,
) -> String raise Invalid {
  guard !xs.is_empty() else { raise Invalid(path + ": empty filter") }
  xs
  .map(x => {
    match x {
      None if xs.length() == 1 => "none"
      None => raise Invalid(path + ": none must stand alone")
      Brightness(n) => "brightness(" + positive_or_zero(n, path) + ")"
      Invert(n) => "invert(" + positive_or_zero(n, path) + ")"
      Grayscale(n) => "grayscale(" + positive_or_zero(n, path) + ")"
      Contrast(n) => "contrast(" + positive_or_zero(n, path) + ")"
      Saturate(n) => "saturate(" + positive_or_zero(n, path) + ")"
      Sepia(n) => "sepia(" + positive_or_zero(n, path) + ")"
      Opacity(n) => "opacity(" + positive_or_zero(n, path) + ")"
      Blur(n) => "blur(" + n.distance(path, nonnegative=true) + ")"
      HueRotate(n) => "hue-rotate(" + n.argument(path, [Angle]) + ")"
      DropShadow(a, b, c, color) =>
        "drop-shadow(" +
        shadow_lengths(a, b, c, path) +
        " " +
        self.color(color, path) +
        ")"
    }
  })
  .join(" ")
}

///|
pub(all) enum BoxShadowValue {
  None
  Shadow(Expr, Expr, Expr, Expr, ColorValue)
  Inset(Expr, Expr, Expr, Expr, ColorValue)
}

///|
fn shadow_lengths(
  x : Expr,
  y : Expr,
  blur : Expr,
  path : String,
) -> String raise Invalid {
  x.distance(path) +
  " " +
  y.distance(path) +
  " " +
  blur.distance(path, nonnegative=true)
}

///|
fn Context::shadows(
  self : Context,
  xs : Array[BoxShadowValue],
  path : String,
) -> String raise Invalid {
  guard !xs.is_empty() else { raise Invalid(path + ": empty shadow") }
  xs
  .map(x => {
    match x {
      None if xs.length() == 1 => "none"
      None => raise Invalid(path + ": none must stand alone")
      Shadow(a, b, c, d, color) | Inset(a, b, c, d, color) => {
        let prefix = if x is Inset(_, _, _, _, _) { "inset " } else { "" }
        prefix +
        shadow_lengths(a, b, c, path) +
        " " +
        d.distance(path) +
        " " +
        self.color(color, path)
      }
    }
  })
  .join(",")
}
