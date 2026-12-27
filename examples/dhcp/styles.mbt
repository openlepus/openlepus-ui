///|
using @css {type Style, type Element}

///|
pub let warning : Style = [Color(@theme.warn)]

///|
fn section(gap : Int32) -> Style {
  [
    DataState(Absent, @shared.hidden),
    ..@shared.grid(gap),
    OverflowWrap(Anywhere),
  ]
}

///|
pub let status : Style = [
  ..section(5),
  ..@shared.caption,
  Descendant(Element::Span, [Empty(@shared.hidden)]),
]

///|
pub let storage : Style = [NotState(Ready, warning)]

///|
fn button(colors : Style) -> @css.StyleItem {
  Child(Element::Button, [Enabled([..colors, Hover(colors)])])
}

///|
pub let editor : Style = [
  ..section(8),
  BorderTop([Px(1), Solid, Paint(@theme.border)]),
  PaddingTop(Px(12)),
  DataState(Saved, [Child(Element::Button, @shared.hidden)]),
  Child(Element::Span, @shared.caption),
  button([Color(@theme.accent), BackgroundColor(@theme.soft)]),
  Descendant(Element::Ul, [
    ListStyle(None),
    Padding([Zero]),
    Empty(@shared.hidden),
  ]),
  Descendant(Element::Li, [
    Padding([Px(6), Zero]),
    BorderBottom([Px(1), Solid, Paint(@theme.border)]),
    Child(Element::Div, [
      GridTemplateColumns([
        AutoFit([MinMax(Min([Percent(100), Px(180)]), Fr(1))]),
      ]),
    ]),
    button([..warning, BackgroundColor(@theme.page)]),
  ]),
]
