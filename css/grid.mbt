///|
pub(all) enum GridTrack {
  Zero
  Auto
  None
  Subgrid
  MinContent
  MaxContent
  Px(Int32)
  Percent(Double)
  Rem(Double)
  Em(Double)
  Fr(Double)
  Min(Array[Expr])
  Max(Array[Expr])
  Calc(Expr)
  FitContent(Expr)
  MinMax(GridTrack, GridTrack)
  Repeat(Int32, Array[GridTrack])
  AutoFit(Array[GridTrack])
  AutoFill(Array[GridTrack])
}

///|
fn GridTrack::fixed(self : GridTrack) -> Bool {
  match self {
    Px(_) | Zero | Percent(_) | Em(_) | Rem(_) | Calc(_) | Min(_) | Max(_) =>
      true
    MinMax(a, b) => a.fixed() || b.fixed()
    _ => false
  }
}

///|
fn GridTrack::breadth(
  self : GridTrack,
  path : String,
  flex~ : Bool = true,
) -> String raise Invalid {
  match self {
    Zero => "0"
    Auto => "auto"
    MinContent => "min-content"
    MaxContent => "max-content"
    Px(n) if n >= 0 => "\{n}px"
    Rem(n) => positive_or_zero(n, path) + "rem"
    Em(n) => positive_or_zero(n, path) + "em"
    Percent(n) => positive_or_zero(n, path) + "%"
    Fr(n) if flex => positive_or_zero(n, path) + "fr"
    Min(a) => Expr::Min(a).size(path)
    Max(a) => Expr::Max(a).size(path)
    Calc(e) => e.emit(path, [Length, Percentage], calc=true)
    _ => raise Invalid(path + ": invalid track breadth")
  }
}

///|
fn tracks(
  xs : Array[GridTrack],
  path : String,
  nested~ : Bool = false,
  fixed~ : Bool = false,
) -> String raise Invalid {
  guard !xs.is_empty() else { raise Invalid(path + ": empty tracks") }
  if !nested {
    match xs {
      [None] => return "none"
      [Subgrid] => return "subgrid"
      _ => ()
    }
  }
  let automatic = xs.filter(x => x is AutoFit(_) || x is AutoFill(_)).length()
  guard automatic <= 1 else { raise Invalid(path + ": multiple auto repeats") }
  let limited = fixed || automatic > 0
  xs
  .map(x => {
    match x {
      Repeat(n, items) if !nested && n > 0 =>
        "repeat(\{n}," + tracks(items, path, nested=true, fixed=limited) + ")"
      AutoFit(items) | AutoFill(items) if !nested => {
        let mode = if x is AutoFit(_) { "auto-fit" } else { "auto-fill" }
        "repeat(" +
        mode +
        "," +
        tracks(items, path, nested=true, fixed=true) +
        ")"
      }
      _ => {
        guard !limited || x.fixed() else {
          raise Invalid(path + ": automatic repeat requires fixed tracks")
        }
        match x {
          FitContent(v) => "fit-content(" + v.size(path, nonnegative=true) + ")"
          MinMax(a, b) =>
            "minmax(" +
            a.breadth(path, flex=false) +
            "," +
            b.breadth(path) +
            ")"
          _ => x.breadth(path)
        }
      }
    }
  })
  .join(" ")
}
