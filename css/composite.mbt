///|
pub(all) enum EnvironmentInset {
  SafeAreaInsetTop
  SafeAreaInsetRight
  SafeAreaInsetBottom
  SafeAreaInsetLeft
}

///|
fn EnvironmentInset::css(self : EnvironmentInset) -> String {
  match self {
    SafeAreaInsetTop => "safe-area-inset-top"
    SafeAreaInsetRight => "safe-area-inset-right"
    SafeAreaInsetBottom => "safe-area-inset-bottom"
    SafeAreaInsetLeft => "safe-area-inset-left"
  }
}

///|
#derive(Eq)
priv enum LinePart {
  StrokeWidth
  StrokeStyle
  StrokeColor
}

///|
fn check_line(parts : Array[LinePart], path : String) -> Unit raise Invalid {
  for i, part in parts {
    for j = 0; j < i; j = j + 1 {
      guard parts[j] != part else {
        raise Invalid(path + ": duplicate line component")
      }
    }
  }
}

///|
fn hex8(n : UInt32) -> String {
  let digits = n.to_string(radix=16)
  "#" + "00000000"[digits.length():].to_owned() + digits
}

///|
fn decimal(n : Double, path : String) -> String raise Invalid {
  guard n.is_finite() else {
    raise Invalid(path + ": expected a finite number")
  }
  n.to_string()
}

///|
fn positive_or_zero(n : Double, path : String) -> String raise Invalid {
  guard n >= 0 else { raise Invalid(path + ": negative value") }
  decimal(n, path)
}

///|
fn Expr::argument(
  self : Expr,
  path : String,
  kinds : Array[Kind],
  nonnegative~ : Bool = false,
) -> String raise Invalid {
  if self is Zero && kinds.contains(Length) {
    return "0"
  }
  if nonnegative {
    match self {
      Px(n) if n < 0 => raise Invalid(path + ": negative length")
      Rem(n) | Em(n) | Percent(n) | Vh(n) | Vw(n) | Number(n) if n < 0 =>
        raise Invalid(path + ": negative value")
      _ => ()
    }
  }
  let calc = match self {
    Add(_, _) | Subtract(_, _) | Multiply(_, _) | Divide(_, _) => true
    _ => false
  }
  self.emit(path, kinds, calc~)
}

///|
fn Expr::distance(
  self : Expr,
  path : String,
  nonnegative~ : Bool = false,
) -> String raise Invalid {
  self.argument(path, [Length], nonnegative~)
}

///|
fn Expr::size(
  self : Expr,
  path : String,
  nonnegative~ : Bool = false,
) -> String raise Invalid {
  self.argument(path, [Length, Percentage], nonnegative~)
}

///|
/// Quote strings as CSS data. Hex escapes terminate before a following digit.
fn quoted(s : String) -> String {
  let b = StringBuilder()
  b.write_char('"')
  for c in s {
    if c == '\u0000' {
      b.write_char('�')
    } else if c < ' ' || c == '\u007f' || c == '<' {
      b.write_string("\\" + c.to_int().to_string(radix=16) + " ")
    } else {
      if c == '"' || c == '\\' {
        b.write_char('\\')
      }
      b.write_char(c)
    }
  }
  b.write_char('"')
  b.to_string()
}

///|
pub(all) enum ContentValue {
  Normal
  None
  Contents
  OpenQuote
  CloseQuote
  NoOpenQuote
  NoCloseQuote
  Disc
  Circle
  Square
  DisclosureOpen
  DisclosureClosed
  Text(String)
}

///|
pub fn ContentValue::css(self : ContentValue) -> String {
  match self {
    Normal => "normal"
    None => "none"
    Contents => "contents"
    OpenQuote => "open-quote"
    CloseQuote => "close-quote"
    NoOpenQuote => "no-open-quote"
    NoCloseQuote => "no-close-quote"
    Disc => "disc"
    Circle => "circle"
    Square => "square"
    DisclosureOpen => "disclosure-open"
    DisclosureClosed => "disclosure-closed"
    Text(s) => quoted(s)
  }
}

///|
pub(all) enum FontValue {
  Caption
  Icon
  Menu
  MessageBox
  SmallCaption
  StatusBar
  Inherit
  Px(Int32)
  Em(Double)
  Rem(Double)
  Percent(Double)
  Weight(Int32)
  Italic
  LineHeight(Expr)
  Family(Array[FontFamilyValue])
}

///|
fn font(xs : Array[FontValue], path : String) -> String raise Invalid {
  match xs {
    [Caption] => "caption"
    [Icon] => "icon"
    [Menu] => "menu"
    [MessageBox] => "message-box"
    [SmallCaption] => "small-caption"
    [StatusBar] => "status-bar"
    [Inherit] => "inherit"
    _ => {
      let prefix = []
      let mut italic = false
      let mut weight = false
      let mut size = ""
      let mut height = ""
      for i, x in xs {
        match x {
          Italic if !italic && size == "" => {
            italic = true
            prefix.push("italic")
          }
          Weight(n) if !weight && size == "" && n >= 1 && n <= 1000 => {
            weight = true
            prefix.push(n.to_string())
          }
          Px(n) if size == "" && n >= 0 => size = "\{n}px"
          Em(n) if size == "" => size = positive_or_zero(n, path) + "em"
          Rem(n) if size == "" => size = positive_or_zero(n, path) + "rem"
          Percent(n) if size == "" => size = positive_or_zero(n, path) + "%"
          LineHeight(v) if size != "" && height == "" =>
            height = "/" +
              v.argument(path, [Scalar, Length, Percentage], nonnegative=true)
          Family(names) if i == xs.length() - 1 &&
            size != "" &&
            !names.is_empty() => {
            prefix.push(size + height)
            prefix.push(names.map(n => n.css()).join(","))
            return prefix.join(" ")
          }
          _ => raise Invalid(path + ": invalid font sequence")
        }
      }
      raise Invalid(path + ": expected font size and family")
    }
  }
}
