///|
test "typed global resets, transitions and shared anchor identity" {
  let a = @css.anchor()
  let s : @css.Style = [
    Inherit(Color),
    Unset(Padding),
    Initial(Width),
    Revert(Display),
    RevertLayer(Font),
    WebkitFontSmoothing(Antialiased),
    WebkitUserSelect(None),
    AnchorName(Named(a)),
    PositionAnchor(Named(a)),
    Top(Anchor(Bottom)),
    Right(Anchor(Right)),
    Transition([On(Color, Ms(150)), Timed(Transform, S(1), EaseIn, Ms(-20))]),
  ]
  assert_eq(
    @css.compile([("s", "a", s)]),
    ".a{color:inherit;padding:unset;width:initial;display:revert;font:revert-layer;-webkit-font-smoothing:antialiased;-webkit-user-select:none;anchor-name:--a0;position-anchor:--a0;top:anchor(bottom);right:anchor(right);transition:color 150ms,transform 1s ease-in -20ms}",
  )
}

///|
test "variable exports are scoped to one build" {
  let y = @css.percent_var()
  let x = @css.length_var(name="--x")
  let n = @css.number_var()
  let angle = @css.angle_var()
  let t = @css.time_var()
  let s : @css.Style = [
    Top(Var(y)),
    Width(Calc(Var(y) + Var(x) * Var(n))),
    Transform([Rotate(Var(angle))]),
    TransitionDelay([Var(t)]),
  ]
  for _ in 0..<2 {
    assert_eq(
      @css.compile([("s", "a", s)], variables=[y, n, angle, t]),
      ".a{top:var(--v0);width:calc(var(--v0) + (var(--x) * var(--v1)));transform:rotate(var(--v2));transition-delay:var(--v3)}",
    )
  }
}

///|
test "reject ambiguous names and invalid dimensions before emission" {
  let y = @css.percent_var()
  let bad : @css.Style = [
    Top(Var(@css.time_var(name="--t"))),
    Width(Var(@css.length_var(name="--x);color:red"))),
    Top(Var(@css.percent_var())),
    Top(Anchor(Left)),
    Transition([None, On(Color, S(1))]),
    Transition([On(Color, Ms(-1))]),
    AnchorName(Named(@css.anchor(name="bad"))),
  ]
  for i, r in bad {
    try @css.compile([("s", "a", [r])], variables=[y]) catch {
      @css.Invalid(_) => ()
      e => raise e
    } noraise {
      _ => fail("accepted invalid case \{i}")
    }
  }
  try @css.compile([], variables=[y, @css.length_var(name="--v0")]) catch {
    @css.Invalid(_) => ()
    e => raise e
  } noraise {
    _ => fail("duplicate name")
  }
  assert_eq(@css.compile([], variables=[y]), "")
}

///|
test "standalone anchor values keep keyword spellings" {
  let none : @css.AnchorNameValue = None
  let auto : @css.PositionAnchorValue = Auto
  let named : @css.PositionAnchorValue = Named(@css.anchor(name="--tip"))
  assert_eq(none.css(), "none")
  assert_eq(auto.css(), "auto")
  assert_eq(named.css(), "--tip")
}
