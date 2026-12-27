///|
/// A selector stores structure until the build has assigned class names.
enum Selector {
  UniversalSelector
  RootSelector
  Target(Element)
  Named(String, String)
  Combine(Selector, String, Element)
  Qualify(Selector?, String, String?)
  Pseudo(Selector?, String, Array[Selector])
  Suffix(Selector, String)
  Terminal(Selector, String)
  RelativeStart(String, Element)
}

///|
pub impl SelectorTarget for Selector with fn selector_target(self) {
  Complex(self)
}

///|
pub fn universal() -> Selector {
  UniversalSelector
}

///|
pub fn tag(element : Element) -> Selector {
  Target(element)
}

///|
pub fn selector(style : Style) -> Selector {
  Target(Class(style))
}

///|
pub fn id(name : String) -> Selector {
  Named("#", name)
}

///|
pub fn class_name(name : String) -> Selector {
  Named(".", name)
}

///|
pub fn attr(name : String) -> Selector {
  Qualify(None, name, None)
}

///|
pub fn attr_eq(name : String, value : String) -> Selector {
  Qualify(None, name, Some(value))
}

///|
pub fn has(items : Array[Selector]) -> Selector {
  Pseudo(None, "has", items.copy())
}

///|
pub fn is_any(items : Array[Selector]) -> Selector {
  Pseudo(None, "is", items.copy())
}

///|
pub fn adjacent(target : &SelectorTarget) -> Selector {
  RelativeStart("+", target.selector_target())
}

///|
pub fn child(target : &SelectorTarget) -> Selector {
  RelativeStart(">", target.selector_target())
}

///|
pub fn sibling(target : &SelectorTarget) -> Selector {
  RelativeStart("~", target.selector_target())
}

///|
pub fn Selector::child(self : Selector, target : &SelectorTarget) -> Selector {
  Combine(self, ">", target.selector_target())
}

///|
pub fn Selector::descendant(
  self : Selector,
  target : &SelectorTarget,
) -> Selector {
  Combine(self, " ", target.selector_target())
}

///|
pub fn Selector::adjacent(
  self : Selector,
  target : &SelectorTarget,
) -> Selector {
  Combine(self, "+", target.selector_target())
}

///|
pub fn Selector::sibling(self : Selector, target : &SelectorTarget) -> Selector {
  Combine(self, "~", target.selector_target())
}

///|
pub fn Selector::attr(self : Selector, name : String) -> Selector {
  Qualify(Some(self), name, None)
}

///|
pub fn Selector::attr_eq(
  self : Selector,
  name : String,
  value : String,
) -> Selector {
  Qualify(Some(self), name, Some(value))
}

///|
pub fn Selector::has(self : Selector, items : Array[Selector]) -> Selector {
  Pseudo(Some(self), "has", items.copy())
}

///|
pub fn Selector::not(self : Selector, items : Array[Selector]) -> Selector {
  Pseudo(Some(self), "not", items.copy())
}

///|
pub fn Selector::is_any(self : Selector, items : Array[Selector]) -> Selector {
  Pseudo(Some(self), "is", items.copy())
}

///|
pub fn Selector::where_any(
  self : Selector,
  items : Array[Selector],
) -> Selector {
  Pseudo(Some(self), "where", items.copy())
}

///|
pub fn Selector::first_child(self : Selector) -> Selector {
  Suffix(self, ":first-child")
}

///|
pub fn Selector::last_child(self : Selector) -> Selector {
  Suffix(self, ":last-child")
}

///|
pub fn Selector::before(self : Selector) -> Selector {
  Terminal(self, "::before")
}

///|
pub fn Selector::after(self : Selector) -> Selector {
  Terminal(self, "::after")
}

///|
pub fn Selector::nth_child(self : Selector, a : Int32, b : Int32) -> Selector {
  let factor = match a {
    1 => "n"
    -1 => "-n"
    _ => "\{a}n"
  }
  let formula = if a == 0 {
    b.to_string()
  } else if b == 0 {
    factor
  } else if b > 0 {
    factor + "+\{b}"
  } else {
    factor + b.to_string()
  }
  Suffix(self, ":nth-child(" + formula + ")")
}

///|
fn identifier(name : String, path : String) -> String raise Invalid {
  guard name != "" && name != "-" else {
    raise Invalid(path + ": empty or invalid identifier")
  }
  for i, c in name {
    let digit = c >= '0' && c <= '9'
    guard (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      c == '_' ||
      c == '-' ||
      (digit && i > 0 && !(i == 1 && name.has_prefix("-"))) else {
      raise Invalid(path + ": invalid selector identifier " + name)
    }
  }
  name
}

///|
priv struct SelectorContext {
  ctx : Context
  path : String
  inside_has : Bool
}

///|
fn SelectorContext::target(
  self : SelectorContext,
  target : Element,
  terminal~ : Bool,
) -> String raise Invalid {
  match target {
    Self => raise Invalid(self.path + ": Self needs a nested style")
    Complex(s) => self.resolve(s, terminal~)
    _ => target.css("", self.ctx, self.path)
  }
}

///|
fn SelectorContext::resolve(
  self : SelectorContext,
  s : Selector,
  relative~ : Bool = false,
  terminal~ : Bool = false,
) -> String raise Invalid {
  match s {
    UniversalSelector => "*"
    RootSelector => ":root"
    Target(el) => self.target(el, terminal~)
    Named(prefix, name) => prefix + identifier(name, self.path)
    Combine(base, op, el) =>
      self.resolve(base, relative~) + op + self.target(el, terminal~)
    RelativeStart(op, el) => {
      guard relative else {
        raise Invalid(self.path + ": relative selector outside :has")
      }
      op + self.target(el, terminal=false)
    }
    Qualify(base, name, value) => {
      let head = if base is Some(b) { self.resolve(b, relative~) } else { "" }
      let key = identifier(name, self.path)
      match value {
        None => head + "[" + key + "]"
        Some(v) => {
          for c in v {
            guard c >= ' ' && c != '\u007f' else {
              raise Invalid(self.path + ": control character in attribute")
            }
          }
          let escaped = v
            .replace_all(old="\\", new="\\\\")
            .replace_all(old="\"", new="\\\"")
          head + "[" + key + "=\"" + escaped + "\"]"
        }
      }
    }
    Pseudo(base, name, items) => {
      guard !items.is_empty() && !(name == "has" && self.inside_has) else {
        raise Invalid(self.path + ": invalid :" + name)
      }
      let head = if base is Some(b) { self.resolve(b, relative~) } else { "" }
      let inner = { ..self, inside_has: self.inside_has || name == "has", }
      head +
      ":" +
      name +
      "(" +
      items.map(x => inner.resolve(x, relative=name == "has")).join(",") +
      ")"
    }
    Suffix(base, text) => self.resolve(base, relative~) + text
    Terminal(base, text) => {
      guard terminal else {
        raise Invalid(self.path + ": misplaced pseudo-element")
      }
      self.resolve(base, relative~) + text
    }
  }
}

///|
pub fn root() -> Selector {
  RootSelector
}

///|
pub fn Selector::only_child(self : Selector) -> Selector {
  Suffix(self, ":only-child")
}

///|
pub fn Selector::focus_visible(self : Selector) -> Selector {
  Suffix(self, ":focus-visible")
}

///|
pub fn Selector::focus_within(self : Selector) -> Selector {
  Suffix(self, ":focus-within")
}

///|
pub fn Selector::disabled(self : Selector) -> Selector {
  Suffix(self, ":disabled")
}

///|
pub fn Selector::enabled(self : Selector) -> Selector {
  Suffix(self, ":enabled")
}

///|
pub fn Selector::hover(self : Selector) -> Selector {
  Suffix(self, ":hover")
}

///|
pub fn Selector::active(self : Selector) -> Selector {
  Suffix(self, ":active")
}

///|
pub fn Selector::empty(self : Selector) -> Selector {
  Suffix(self, ":empty")
}

///|
pub fn Selector::checked(self : Selector) -> Selector {
  Suffix(self, ":checked")
}

///|
pub fn Selector::focus(self : Selector) -> Selector {
  Suffix(self, ":focus")
}

///|
pub fn Selector::backdrop(self : Selector) -> Selector {
  Terminal(self, "::backdrop")
}

///|
pub fn Selector::lang(self : Selector, language : Language) -> Selector {
  match language {
    En => Suffix(self, ":lang(en)")
  }
}
