///|
/// Elements, selector chains and style references share a target interface.
pub trait SelectorTarget {
  fn selector_target(Self) -> Element
}

///|
pub impl SelectorTarget for Element with fn selector_target(self) {
  self
}

///|
pub impl SelectorTarget for Array[StyleItem] with fn selector_target(self) {
  Class(self)
}

///|
/// Experimental subset used by the interface layout.
pub(all) enum Element {
  Self
  Complex(Selector)
  Article
  Aside
  B
  Nav
  Option
  Select
  Small
  Table
  Tbody
  Thead
  Tr
  Img
  A
  Dialog
  H3
  Th
  Td
  SvgCircle
  I
  Body
  Main
  Details
  Summary
  Dl
  Dt
  Dd
  Label
  Header
  Section
  Form
  Input
  H1
  P
  Html
  Class(Style)
  Ul
  Li
  Div
  Button
  ProgressTag
  H2
  Strong
  Span
  Svg
}

///|
pub(all) enum Alignment {
  Start
  End
  Baseline
  FlexStart
  Center
  SpaceBetween
  Stretch
}

///|
pub(all) enum Wrapping {
  Wrap
}

///|
pub(all) enum WhiteSpaceValue {
  Nowrap
  PreLine
}

///|
pub(all) enum Line {
  Auto
  Integer(Int32)
  Span(Int32)
  Full
}

///|
pub(all) enum Language {
  En
}

///|
pub(all) enum State {
  Up
  Down
  Saved
  Ready
  Absent
}

///|
pub(all) enum Measure {
  Px(Int32)
  Em(Double)
  Var(Variable)
  Calc(Expr)
  Min(Array[Expr])
  Max(Array[Expr])
  Clamp(Expr, Expr, Expr)
}

///|
fn Element::css(
  self : Element,
  selector : String,
  ctx : Context,
  path : String,
) -> String raise Invalid {
  match self {
    Class(style) => ctx.ref_name(style, path)
    Self => selector
    Complex(s) => {
      let sc : SelectorContext = { ctx, path, inside_has: false, }
      sc.resolve(s)
    }
    Article => "article"
    Aside => "aside"
    B => "b"
    Nav => "nav"
    Option => "option"
    Select => "select"
    Small => "small"
    Table => "table"
    Tbody => "tbody"
    Thead => "thead"
    Tr => "tr"
    Img => "img"
    A => "a"
    Dialog => "dialog"
    H3 => "h3"
    Th => "th"
    Td => "td"
    SvgCircle => "circle"
    I => "i"
    Body => "body"
    Main => "main"
    Details => "details"
    Summary => "summary"
    Dl => "dl"
    Dt => "dt"
    Dd => "dd"
    Label => "label"
    Header => "header"
    Section => "section"
    Form => "form"
    Input => "input"
    H1 => "h1"
    P => "p"
    Html => "html"
    Ul => "ul"
    Li => "li"
    Div => "div"
    Button => "button"
    ProgressTag => "progress"
    H2 => "h2"
    Strong => "strong"
    Span => "span"
    Svg => "svg"
  }
}

///|
fn Measure::css(self : Measure, owner : String) -> String raise Invalid {
  let kinds : Array[Kind] = [Length, Percentage]
  match self {
    Var(v) => Expr::Var(v).emit(owner, kinds)
    Calc(x) => x.emit(owner, kinds, calc=true)
    Min(xs) => Expr::Min(xs).emit(owner, kinds)
    Max(xs) => Expr::Max(xs).emit(owner, kinds)
    Clamp(a, b, c) => Expr::Clamp(a, b, c).emit(owner, kinds)
    Px(n) => "\{n}px"
    Em(n) => "\{n}em"
  }
}

///|
fn Alignment::css(self : Alignment) -> String {
  match self {
    Start => "start"
    End => "end"
    Baseline => "baseline"
    FlexStart => "flex-start"
    Center => "center"
    SpaceBetween => "space-between"
    Stretch => "stretch"
  }
}

///|
fn Line::css(self : Line, path : String) -> String raise Invalid {
  match self {
    Auto => "auto"
    Integer(n) if n != 0 => n.to_string()
    Integer(_) => raise Invalid(path + ": zero grid line")
    Span(n) if n <= 0 => raise Invalid(path + ": invalid grid span")
    Span(n) => "span \{n}"
    Full => "1/-1"
  }
}

///|
pub(all) enum Relative {
  Child(&SelectorTarget)
  Adjacent(&SelectorTarget)
  Descendant(&SelectorTarget)
}

///|
fn Relative::css(
  self : Relative,
  selector : String,
  ctx : Context,
  path : String,
) -> String raise Invalid {
  let (op, target) = match self {
    Child(tag) => (">", tag)
    Adjacent(tag) => ("+", tag)
    Descendant(tag) => (" ", tag)
  }
  let element = target.selector_target()
  if element is Complex(s) {
    let sc : SelectorContext = { ctx, path, inside_has: true, }
    op + sc.resolve(s)
  } else {
    op + element.css(selector, ctx, path)
  }
}

///|
pub(all) enum ListMarker {
  None
}

///|
fn State::css(self : State) -> String {
  let value = match self {
    Up => "up"
    Down => "down"
    Ready => "ready"
    Saved => "saved"
    Absent => "absent"
  }
  "[data-state=" + value + "]"
}
