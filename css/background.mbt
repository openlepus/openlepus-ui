///|
pub(all) enum GradientDirection {
  ToTop
  ToRight
  ToBottom
  ToLeft
  Angle(Expr)
}

///|
pub(all) enum RadialShape {
  Circle
  Ellipse(Expr, Expr)
}

///|
pub(all) enum ColorStop {
  Color(ColorValue)
  Stop(ColorValue, Expr)
  Range(ColorValue, Expr, Expr)
}

///|
pub(all) enum BackgroundValue {
  None
  Var(ColorVar)
  Hex(Int32)
  Hex8(UInt32)
  Transparent
  CurrentColor
  Paint(ColorValue)
  RepeatingLinearGradient(GradientDirection, Array[ColorStop])
  LinearGradient(GradientDirection, Array[ColorStop])
  RadialGradient(RadialShape, Array[Expr], Array[ColorStop])
  Layer(BackgroundValue, Array[Expr], Array[Expr])
}

///|
fn Context::stops(
  self : Context,
  stops : Array[ColorStop],
  path : String,
) -> String raise Invalid {
  guard stops.length() >= 2 else {
    raise Invalid(path + ": gradient needs at least two stops")
  }
  stops
  .map(stop => {
    match stop {
      Color(c) => self.color(c, path)
      Range(c, a, b) =>
        self.color(c, path) + " " + a.size(path) + " " + b.size(path)
      Stop(c, x) => self.color(c, path) + " " + x.size(path)
    }
  })
  .join(",")
}

///|
fn coordinates(
  xs : Array[Expr],
  path : String,
  size~ : Bool = false,
) -> String raise Invalid {
  guard xs.length() >= 1 && xs.length() <= 2 else {
    raise Invalid(path + ": expected one or two coordinates")
  }
  xs.map(x => x.size(path, nonnegative=size)).join(" ")
}

///|
fn Context::image(
  self : Context,
  x : BackgroundValue,
  path : String,
) -> String raise Invalid {
  match x {
    None => "none"
    LinearGradient(dir, stops) | RepeatingLinearGradient(dir, stops) => {
      let prefix = if x is RepeatingLinearGradient(_, _) {
        "repeating-"
      } else {
        ""
      }
      let d = match dir {
        ToTop => "to top"
        ToRight => "to right"
        ToBottom => "to bottom"
        ToLeft => "to left"
        Angle(v) => v.argument(path, [Angle])
      }
      prefix + "linear-gradient(" + d + "," + self.stops(stops, path) + ")"
    }
    RadialGradient(shape, at, stops) => {
      let d = match shape {
        Circle => "circle"
        Ellipse(w, h) =>
          "ellipse " +
          w.size(path, nonnegative=true) +
          " " +
          h.size(path, nonnegative=true)
      }
      let pos = if at.is_empty() { "" } else { " at " + coordinates(at, path) }
      "radial-gradient(" + d + pos + "," + self.stops(stops, path) + ")"
    }
    _ => raise Invalid(path + ": expected a background image")
  }
}

///|
fn Context::background(
  self : Context,
  xs : Array[BackgroundValue],
  path : String,
) -> String raise Invalid {
  guard !xs.is_empty() else { raise Invalid(path + ": empty background") }
  let layers = []
  for i, x in xs {
    let layer = match x {
      Layer(image, pos, size) =>
        self.image(image, path) +
        " " +
        coordinates(pos, path) +
        " / " +
        coordinates(size, path, size=true)
      RepeatingLinearGradient(_, _)
      | LinearGradient(_, _)
      | RadialGradient(_, _, _)
      | None => self.image(x, path)
      _ => {
        guard i == xs.length() - 1 else {
          raise Invalid(path + ": background color must be last")
        }
        let c : ColorValue = match x {
          Hex(v) => Hex(v)
          Hex8(v) => Hex8(v)
          Transparent => Transparent
          CurrentColor => CurrentColor
          Var(v) => Var(v)
          Paint(v) => v
          _ => abort("unreachable")
        }
        self.color(c, path)
      }
    }
    layers.push(layer)
  }
  layers.join(",")
}
