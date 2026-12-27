///|
fn gallery(
  locale : @i18n.Locale,
  panels : Array[@components.View[String]],
) -> Array[@components.View[String]] {
  let t = key => locale.text(key)
  [
    Element(Header, [Id("mast")], [
      Element(Div, [], [
        Element(Strong, [], [Text("OpenLepus UI")]),
        Element(H1, [DataBind("heading")], [Text(t(Overview))]),
      ]),
      Element(Label, [], [
        Void(Input, [Type("checkbox"), Id("stack")]),
        Element(Span, [DataBind("stack")], [Text(t(StackPanels))]),
      ]),
    ]),
    Element(Main, [Id("samples")], panels),
    Element(Section, [Id("palette")], [
      Element(H2, [DataBind("palette")], [Text(t(Palette))]),
      Element(
        Div,
        [Id("swatches")],
        @design.colors.map(entry => {
          let name = entry.0
          Element(Span, [Dir("ltr")], [
            Element(Span, [Id("color-" + name), AriaHidden(true)], []),
            Text(name),
          ])
        }),
      ),
    ]),
    Element(Details, [Id("controls")], [
      Element(Summary, [DataBind("controls")], [Text(t(Controls))]),
      Element(Div, [], [
        Element(Label, [], [
          Void(Input, [Type("checkbox"), Checked]),
          Element(Span, [DataBind("available")], [Text(t(Available))]),
        ]),
        Element(Button, [Type("button"), Disabled, DataBind("disabled")], [
          Text(t(Disabled)),
        ]),
      ]),
    ]),
  ]
}

///|
fn gallery_rules() -> @css.Stylesheet {
  let samples = @css.id("samples")
  let mast = @css.id("mast")
  let swatches = @css.id("swatches")
  let controls = @css.id("controls")
  let rules : @css.Stylesheet = [
    Global(@css.id("stack").focus_visible(), [
      Outline([Px(3), Solid, Var(@design.c_accent)]),
      OutlineOffset(Px(3)),
    ]),
    Global(@css.tag(Body), [MarginBlock([Px(0)]), PaddingBlock([Px(36)])]),
    Global(mast, [..@design.centered_row, ..@design.spread(12)]),
    Global(mast.descendant(@css.tag(Strong)), [
      Color(Var(@design.c_accent)),
      FontSize(Px(14)),
    ]),
    Global(@css.tag(H1), [
      Margin([Px(6), Zero, Zero]),
      FontSize(Px(30)),
      LetterSpacing(Em(-0.03)),
    ]),
    Global(@css.tag(H2), [Margin([Zero]), FontSize(Px(17))]),
    Group(
      [mast.descendant(@css.tag(Label)), controls.descendant(@css.tag(Label))],
      [
        ..@design.centered_row,
        Gap([Px(8)]),
        @design.control_height,
        Cursor(Pointer),
      ],
    ),
    Global(
      samples,
      [..@design.stack(16), @design.columns(320), AlignItems(Start)],
    ),
    Global(
      @css.tag(Body).has([@css.id("stack").checked()]).descendant(samples),
      [GridTemplateColumns([MinMax(Zero, Fr(1))])],
    ),
    Global(samples.descendant(@css.tag(Input)), [
      MaxWidth(Percent(100)),
      BoxSizing(BorderBox),
    ]),
    Global(@css.id("palette"), @design.surface(20)),
    Global(swatches, [..@design.stack(12), @design.columns(104)]),
    Global(
      swatches.child(@css.tag(Span)),
      [..@design.stack(6), @design.caption],
    ),
    Global(swatches.child(@css.tag(Span)).child(@css.tag(Span)), [
      Height(Px(42)),
      @design.control_radius,
      @design.subtle_border,
    ]),
    Global(controls, [
      Background([Var(@design.c_surface)]),
      @design.subtle_border,
      BorderRadius([Px(16)]),
      Padding([Px(20)]),
    ]),
    Global(controls.child(@css.tag(Summary)), [FontWeight(600), Cursor(Pointer)]),
    Global(
      controls.child(@css.tag(Div)),
      [..@design.centered_row, ..@design.spread(16), PaddingTop(Px(16))],
    ),
    Global(
      controls.descendant(@css.tag(Button).disabled()),
      [..@design.primary_button, ..@design.disabled_control],
    ),
  ]
  for entry in @design.colors {
    rules.push(
      Global(@css.id("color-" + entry.0), [Background([Var(entry.1)])]),
    )
  }
  rules
}
