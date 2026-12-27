///|
test "operators and explicit nodes have identical CSS" {
  let a : @css.Style = [
    Width(Calc((Percent(100) - Px(24)) / Number(2))),
    Padding([Calc(Number(2) * (Em(1) + Px(4)))]),
  ]
  let b : @css.Style = [
    Width(Calc(Divide(Subtract(Percent(100), Px(24)), Number(2)))),
    Padding([Calc(Multiply(Number(2), Add(Em(1), Px(4))))]),
  ]
  let css = @css.compile([("card", "a", a)])
  assert_eq(css, @css.compile([("card", "a", b)]))
  assert_eq(
    css, ".a{width:calc((100% - 24px)/2);padding:calc(2 * (1em + 4px))}",
  )
}

///|
test "comparison functions and generated dimensions" {
  let rules : @css.Style = [
    Height(Min([Vh(80), Px(640)])),
    FontSize(Clamp(Px(14), Vw(2), Rem(2))),
    Margin([Max([Px(0), Percent(10) - Px(4)])]),
    TransitionDuration([Calc(S(1) - Ms(100))]),
    Opacity(Calc(Number(1) / Number(2))),
    Rotate(Calc(Deg(10) + Turn(1))),
    FrontLimit(Max),
    FrontLimit(Calc(Max([Px(2), Px(4)]))),
  ]
  assert_eq(
    @css.compile([("card", "a", rules)]),
    ".a{height:min(80vh,640px);font-size:clamp(14px,2vw,2rem);margin:max(0px,(10% - 4px));transition-duration:calc(1s - 100ms);opacity:calc(1/2);rotate:calc(10deg + 1turn);front-limit:max;front-limit:calc(max(2px,4px))}",
  )
}

///|
test "reject invalid expressions before returning CSS" {
  let bad : @css.Style = [
    Height(Calc(Px(1) + S(2))),
    Width(Calc(Px(1) * Px(2))),
    Margin([Calc(Px(1) / Number(0))]),
    Height(Calc(Number(1))),
    FontSize(Clamp(Px(1), Number(2), Px(3))),
    Height(Min([])),
    Width(Max([])),
    TransitionDuration([Calc(Px(2))]),
    BorderTop([Calc(Percent(10)), Solid, Hex(0)]),
    Media(MaxWidth(Calc(Percent(50))), [Width(Auto)]),
    Padding([Calc(Em(0.0 / 0.0))]),
  ]
  for rule in bad {
    try @css.compile([("card", "a", [rule])]) catch {
      @css.Invalid(msg) => assert_true(msg.contains("card"))
      e => raise e
    } noraise {
      _ => fail("expected invalid math")
    }
  }
}

///|
test "numeric attributes are bounded to data names and compose as scalars" {
  let rules : @css.Style = [Left(Calc(AttrNumber("data-x", 0) * Percent(1)))]
  let out = @css.compile([("point", "a", rules)], optimize=true)
  assert_true(out.contains("attr(data-x number,0)"))
  for name in ["data-", "data-a);color:red", "style"] {
    let bad : @css.Style = [Left(Calc(AttrNumber(name, 0) * Percent(1)))]
    let rejected = try {
      ignore(@css.compile([("point", "a", bad)]))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
}
