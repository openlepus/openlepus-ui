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
          let name = entry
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
