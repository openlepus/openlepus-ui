///|
pub let panel : @css.Style = [
  Display(Grid),
  Width(Px(200)),
  GridTemplateColumns([Repeat(2, [MinMax(Zero, Fr(1))])]),
  Transform([TranslateY(Percent(-50)), Rotate(Deg(180))]),
  Background([
    Layer(
      LinearGradient(ToRight, [
        Stop(Hex(0x112233), Px(1)),
        Stop(Transparent, Px(1)),
      ]),
      [Zero, Zero],
      [Percent(12.5), Percent(100)],
    ),
    Hex8(0xff000080),
  ]),
  Border([Px(1), Solid, CurrentColor]),
  BorderTop([Zero]),
  Font([
    Px(14),
    LineHeight(Number(1.5)),
    Family([Named("Example Sans"), SystemUi, SansSerif]),
  ]),
  PaddingBottom(Max([Px(32), Env(SafeAreaInsetBottom)])),
  Filter([Brightness(0), Invert(1)]),
  BoxShadow([
    Shadow(
      Zero,
      Zero,
      Zero,
      Px(4),
      ColorMix(Srgb, CurrentColor, 14, Transparent),
    ),
  ]),
]

///|
pub let sheet : @css.Stylesheet = [
  Include(panel),
  Include(pin),
  Global(@css.selector(panel).before(), [Content(Text("</style>"))]),
]

///|
pub let offset : @css.Variable = @css.percent_var()

///|
pub let delay : @css.Variable = @css.time_var(name="--delay")

///|
let tip : @css.Anchor = @css.anchor()

///|
pub let pin : @css.Style = [
  AnchorName(Named(tip)),
  Background([
    RepeatingLinearGradient(ToRight, [
      Range(CurrentColor, Zero, Px(4)),
      Range(Transparent, Px(4), Px(8)),
    ]),
  ]),
  Top(Calc(Var(offset) + Px(4))),
  TransitionDelay([Var(delay)]),
  Transition([
    On(BackgroundColor, Ms(150)),
    Timed(Transform, Ms(200), EaseOut, Ms(50)),
  ]),
  WebkitFontSmoothing(Antialiased),
  Inherit(Color),
]
