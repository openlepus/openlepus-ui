///|
/// Arithmetic nodes are also the implementation of the four operators.
pub(all) enum Expr {
  Var(Variable)
  Zero
  Env(EnvironmentInset)
  Px(Int32)
  Em(Double)
  Rem(Double)
  Vw(Double)
  Vh(Double)
  Percent(Double)
  Number(Double)
  AttrNumber(String, Double)
  Ms(Double)
  S(Double)
  Deg(Double)
  Rad(Double)
  Turn(Double)
  Add(Expr, Expr)
  Subtract(Expr, Expr)
  Multiply(Expr, Expr)
  Divide(Expr, Expr)
  Min(Array[Expr])
  Max(Array[Expr])
  Clamp(Expr, Expr, Expr)
}

///|
pub impl Add for Expr with fn add(a, b) {
  Add(a, b)
}

///|
pub impl Sub for Expr with fn sub(a, b) {
  Subtract(a, b)
}

///|
pub impl Mul for Expr with fn mul(a, b) {
  Multiply(a, b)
}

///|
pub impl Div for Expr with fn div(a, b) {
  Divide(a, b)
}

///|
#derive(Eq)
priv enum Kind {
  Scalar
  Length
  Percentage
  Time
  Angle
}

///|
priv struct MathContext {
  path : String
  allowed : Array[Kind]
}

///|
fn MathContext::literal(
  self : MathContext,
  n : Double,
  unit : String,
  kind : Kind,
) -> (String, Kind) raise Invalid {
  guard n.is_finite() else {
    raise Invalid(self.path + ": nonfinite CSS operand")
  }
  (n.to_string() + unit, kind)
}

///|
fn MathContext::group(
  self : MathContext,
  name : String,
  xs : Array[Expr],
) -> (String, Kind) raise Invalid {
  guard !xs.is_empty() else { raise Invalid(self.path + ": empty " + name) }
  let (head, kind) = self.render(xs[0])
  let args = [head]
  for i = 1; i < xs.length(); i = i + 1 {
    let (arg, k) = self.render(xs[i])
    guard k == kind else {
      raise Invalid(self.path + ": incompatible " + name + " arguments")
    }
    args.push(arg)
  }
  (name + "(" + args.join(",") + ")", kind)
}

///|
fn MathContext::render(
  self : MathContext,
  x : Expr,
  nested~ : Bool = true,
) -> (String, Kind) raise Invalid {
  match x {
    AttrNumber(name, fallback) => {
      guard name.has_prefix("data-") && name.length() > 5 else {
        raise Invalid(self.path + ": expected data attribute")
      }
      for ch in name {
        guard (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') || ch == '-' else {
          raise Invalid(self.path + ": unsafe data attribute")
        }
      }
      let (n, _) = self.literal(fallback, "", Scalar)
      ("attr(" + name + " number," + n + ")", Scalar)
    }
    Var(v) => {
      let kind = if v.kind == Percentage &&
        self.allowed.contains(Length) &&
        self.allowed.contains(Percentage) {
        Length
      } else {
        v.kind
      }
      ("var(" + v.reference(self.path) + ")", kind)
    }
    Zero =>
      if self.allowed.contains(Length) {
        ("0px", Length)
      } else {
        ("0", Scalar)
      }
    Env(inset) => ("env(" + inset.css() + ")", Length)
    Px(n) => ("\{n}px", Length)
    Em(n) => self.literal(n, "em", Length)
    Rem(n) => self.literal(n, "rem", Length)
    Vw(n) => self.literal(n, "vw", Length)
    Vh(n) => self.literal(n, "vh", Length)
    Percent(n) =>
      self.literal(
        n,
        "%",
        if self.allowed.contains(Length) && self.allowed.contains(Percentage) {
          Length
        } else {
          Percentage
        },
      )
    Number(n) => self.literal(n, "", Scalar)
    Ms(n) => self.literal(n, "ms", Time)
    S(n) => self.literal(n, "s", Time)
    Deg(n) => self.literal(n, "deg", Angle)
    Rad(n) => self.literal(n, "rad", Angle)
    Turn(n) => self.literal(n, "turn", Angle)
    Min(xs) => self.group("min", xs)
    Max(xs) => self.group("max", xs)
    Clamp(a, b, c) => self.group("clamp", [a, b, c])
    Add(a, b) | Subtract(a, b) | Multiply(a, b) | Divide(a, b) => {
      let (left, l) = self.render(a)
      let (right, r) = self.render(b)
      let (op, kind) = match x {
        Add(_, _) if l == r => (" + ", l)
        Subtract(_, _) if l == r => (" - ", l)
        Multiply(_, _) if r == Scalar => ("*", l)
        Multiply(_, _) if l == Scalar => ("*", r)
        Divide(_, Number(n)) if n == 0 =>
          raise Invalid(self.path + ": division by zero")
        Divide(_, _) if r == Scalar => ("/", l)
        _ => raise Invalid(self.path + ": incompatible CSS operands")
      }
      let text = left + op + right
      (if nested { "(" + text + ")" } else { text }, kind)
    }
  }
}

///|
fn Expr::emit(
  self : Expr,
  path : String,
  allowed : Array[Kind],
  calc~ : Bool = false,
) -> String raise Invalid {
  let ctx : MathContext = { path, allowed, }
  let (value, kind) = ctx.render(self, nested=false)
  guard allowed.contains(kind) else {
    raise Invalid(path + ": incompatible CSS result")
  }
  if calc {
    "calc(" + value + ")"
  } else {
    value
  }
}
