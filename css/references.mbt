///|
struct Variable {
  kind : Kind
  name : String?
  binding : Ref[String?]
}

///|
pub fn length_var(name? : String) -> Variable {
  { kind: Length, name, binding: Ref(None), }
}

///|
pub fn percent_var(name? : String) -> Variable {
  { kind: Percentage, name, binding: Ref(None), }
}

///|
pub fn number_var(name? : String) -> Variable {
  { kind: Scalar, name, binding: Ref(None), }
}

///|
pub fn time_var(name? : String) -> Variable {
  { kind: Time, name, binding: Ref(None), }
}

///|
pub fn angle_var(name? : String) -> Variable {
  { kind: Angle, name, binding: Ref(None), }
}

///|
fn dashed(s : String, path : String) -> String raise Invalid {
  guard s.has_prefix("--") && s.length() > 2 else {
    raise Invalid(path + ": expected dashed identifier")
  }
  identifier(s, path)
}

///|
/// The host runner uses the same export order as compile.
pub fn Variable::build_name(
  self : Variable,
  index : Int32,
) -> String raise Invalid {
  dashed(self.name.unwrap_or("--v\{index}"), "variable")
}

///|
fn Variable::reference(self : Variable, path : String) -> String raise Invalid {
  if self.binding.val is Some(n) {
    return n
  }
  if self.name is Some(n) {
    return dashed(n, path)
  }
  raise Invalid(path + ": missing variable export")
}

///|
struct Anchor {
  name : String?
  identity : Ref[Int32]
}

///|
pub fn anchor(name? : String) -> Anchor {
  { name, identity: Ref(0), }
}

///|
fn Context::anchor_name(
  self : Context,
  a : Anchor,
  path : String,
) -> String raise Invalid {
  for pair in self.anchors {
    if physical_equal(pair.0.identity, a.identity) {
      return pair.1
    }
  }
  let n = dashed(a.name.unwrap_or("--a\{self.anchors.length()}"), path)
  for pair in self.anchors {
    guard pair.1 != n else { raise Invalid(path + ": duplicate anchor " + n) }
  }
  self.anchors.push((a, n))
  n
}

///|
pub(all) enum AnchorSide {
  Top
  Bottom
  Left
  Right
  Center
  Start
  End
}

///|
fn AnchorSide::position(
  self : AnchorSide,
  vertical : Bool,
  path : String,
) -> String raise Invalid {
  match self {
    Top if vertical => "anchor(top)"
    Bottom if vertical => "anchor(bottom)"
    Left if !vertical => "anchor(left)"
    Right if !vertical => "anchor(right)"
    Center => "anchor(center)"
    Start => "anchor(start)"
    End => "anchor(end)"
    _ => raise Invalid(path + ": incompatible anchor axis")
  }
}

///|
pub(all) enum Duration {
  Ms(Double)
  S(Double)
}

///|
pub(all) enum Easing {
  Linear
  Ease
  EaseIn
  EaseOut
  EaseInOut
  StepStart
  StepEnd
}

///|
fn Easing::timing(self : Easing) -> String {
  match self {
    Linear => "linear"
    Ease => "ease"
    EaseIn => "ease-in"
    EaseOut => "ease-out"
    EaseInOut => "ease-in-out"
    StepStart => "step-start"
    StepEnd => "step-end"
  }
}

///|
fn Duration::duration(
  self : Duration,
  path : String,
  delay : Bool,
) -> String raise Invalid {
  let (n, unit) = match self {
    Ms(v) => (v, "ms")
    S(v) => (v, "s")
  }
  guard n.is_finite() && (delay || n >= 0) else {
    raise Invalid(path + ": invalid transition time")
  }
  n.to_string() + unit
}

///|
/// Standalone serialization uses an isolated name scope. A malformed name
/// has no standalone spelling. Stylesheet compilation reports the error.
pub fn AnchorNameValue::css(self : AnchorNameValue) -> String {
  self.scoped_css({ entries: [], colors: [], anchors: [], }, "anchor-name") catch {
    Invalid(_) => ""
  }
}

///|
/// See AnchorNameValue::css for standalone name resolution.
pub fn PositionAnchorValue::css(self : PositionAnchorValue) -> String {
  self.scoped_css({ entries: [], colors: [], anchors: [], }, "position-anchor") catch {
    Invalid(_) => ""
  }
}
