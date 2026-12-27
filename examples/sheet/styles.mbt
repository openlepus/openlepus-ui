///|
pub let icon : @css.Style = [Display(Block)]

///|
pub let card : @css.Style = [Display(Grid), Padding([Px(12)])]

///|
pub let sheet : @css.Stylesheet = [
  Global(@css.universal(), [BoxSizing(BorderBox)]),
  Global(@css.tag(Body), [Margin([Zero])]),
  Include(icon),
  Include(card),
  Group(
    [
      @css.tag(Details)
      .attr("open")
      .child(@css.Summary)
      .descendant(icon)
      .last_child(),
      @css.tag(Button).attr_eq("aria-expanded", "true").child(icon),
    ],
    [Display(None)],
  ),
  Media(MaxWidth(Px(800)), [
    Global(@css.selector(card).has([@css.child(icon)]), [Padding([Px(8)])]),
  ]),
]
