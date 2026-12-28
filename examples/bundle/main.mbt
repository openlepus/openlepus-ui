///|
fn entry_path(name : String) -> String {
  "_build/js/release/build/examples/" + name + "/" + name + ".js"
}

///|
async fn main {
  let dest = @env.args()[1]
  let console : Array[@html.Node[String]] = [
    Element(Span, [Id("wan-flow")], []),
    Element(Span, [Id("dhcp-status")], []),
    Element(Template, [Id("reservation-row")], [
      Element(Div, [], [Void(Input, []), Element(Button, [], [Text("Remove")])]),
    ]),
    Element(Div, [Id("reservation-list")], []),
    Void(Input, [Id("file"), Type("file")]),
    ..["language", "add-reservation", "apply", "send", "start", "dispose"].map(id => {
      @html.Node::Element(Button, [Id(id)], [Text(id)])
    }),
  ]
  @build.emit(
    dest + "/console",
    root=".",
    entry=entry_path("console"),
    children=[("extra", entry_path("child"))],
    lang="zh-CN",
    head=[],
    body=console,
  )
  for variant in ["history", "inline", "changed"] {
    @build.emit(
      dest + "/" + variant,
      inline_limit=if variant == "inline" { 1000000 } else { 0 },
      root=".",
      entry=entry_path("history"),
      lang="ar",
      dir="rtl",
      head=[],
      body=[
        Element(
          Svg,
          [Id("graph"), ViewBox("0 0 100 100"), Width("100"), Height("100")],
          [Element(Circle, [Cx(0), Cy(50), R(4)], [])],
        ),
        Element(
          Div,
          [
            Id("selected"),
            Inline(
              @css.create([
                @css.rule(@css.Property::Position, "relative"),
                @css.rule(
                  @css.Property::Left,
                  if variant == "changed" {
                    "calc(attr(data-x number, 1) * 1%)"
                  } else {
                    "calc(attr(data-x number, 0) * 1%)"
                  },
                ),
              ]),
            ),
          ],
          [],
        ),
        Void(Input, [Id("range")]),
        Element(Button, [Id("query")], [Text("Query")]),
        Element(Button, [Id("dispose")], [Text("Dispose")]),
      ],
    )
  }
}
