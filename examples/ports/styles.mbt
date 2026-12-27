///|
using @css {type Style, type Element}

///|
pub let row : Style = [
  FlexWrap(Wrap),
  JustifyContent(SpaceBetween),
  Gap([Px(6)]),
]

///|
let stacked : Style = [AlignItems(FlexStart), FlexDirection(Column)]

///|
pub let port : Style = [
  ..@shared.grid(6),
  Adjacent(Element::Self, [
    BorderInlineStart([Px(1), Solid, Paint(@theme.border)]),
    PaddingInlineStart(Clamp(Px(16), Vw(2), Px(32))),
  ]),
  Has(Adjacent(Element::Self), [Padding([Px(20), Px(22), Px(20), Zero])]),
  Descendant(Element::H2, [FontSize(Px(15))]),
  Descendant(Element::Strong, [
    FontSize(Px(22)),
    FontWeight(630),
    LetterSpacing(Em(-0.03)),
    OverflowWrap(Anywhere),
  ]),
  Descendant(
    Element::Span,
    [..@shared.caption, OverflowWrap(Anywhere), WhiteSpace(PreLine)],
  ),
  Media(MaxWidth(Px(1040)), [
    Child(row, [..stacked, Gap([Px(3)])]),
    Has(Adjacent(Element::Self), [Padding([Px(16), Px(12), Px(16), Zero])]),
    Adjacent(Element::Self, [Padding([Px(16), Zero, Px(16), Px(12)])]),
    Descendant(Element::Strong, [FontSize(Px(18))]),
  ]),
  Media(MaxWidth(Px(550)), [
    Child(row, [
      FlexDirection(Row),
      AlignItems(Center),
      Descendant(Element::Svg, [Width(Px(16))]),
    ]),
    Descendant(Element::H2, [Gap([Px(4)]), FontSize(Px(14))]),
    Descendant(Element::Strong, [FontSize(Clamp(Px(15), Vw(4.4), Px(20)))]),
    Gap([Px(4)]),
    Descendant(Element::Span, [FontSize(Px(12))]),
    Has(Adjacent(Element::Self), [Padding([Px(12), Px(8), Px(12), Zero])]),
    Adjacent(Element::Self, [Padding([Px(12), Zero, Px(12), Px(10)])]),
  ]),
  Media(MaxWidth(Px(420)), [Lang(En, [Child(row, stacked)])]),
  Media(MaxWidth(Px(374)), [Child(row, stacked)]),
]

///|
pub let evidence : Style = [
  Color(@theme.muted),
  FontSize(Px(13)),
  OverflowWrap(Anywhere),
  FlexWrap(Wrap),
  Gap([Px(2), Px(12)]),
  Media(MaxWidth(Px(550)), [FontSize(Px(12))]),
]

///|
pub let network : Style = [
  ColumnGap(Zero),
  AlignItems(Stretch),
  Child(port, [GridTemplateRows([Subgrid]), GridRow(Span(3))]),
  Child(evidence, [GridColumn(Full), PaddingBottom(Px(6))]),
]

///|
pub let link : Style = [
  DataState(Up, [Color(@theme.positive)]),
  DataState(Down, [Color(@theme.warn)]),
]
