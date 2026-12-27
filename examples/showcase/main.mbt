///|
fn main {
  for optimize in [true, false] {
    for tag in ["en", "zh-CN", "ar"] {
      let usage = @html.Usage::new(compact=optimize)
      let locale = @i18n.locale(tag)
      let heading = locale.text(Overview)
      let panels = [false, true].map(compact => {
        panel(
          locale,
          usage,
          compact~,
          title=locale.text(if compact { Compact } else { Comfortable }),
          identifier="192.0.2.24",
          host="edge-01",
        )
      })
      let page = usage.register(Page)
      println(
        @html.document(
          lang=locale.lang(),
          dir=locale.dir(),
          head=[
            Void(Meta, [
              Name("viewport"),
              Content("width=device-width,initial-scale=1"),
            ]),
            Element(Title, [], [Text(heading)]),
          ],
          body_attrs=[Class(page)],
          body=[Element(H1, [DataBind("heading")], [Text(heading)]), ..panels],
          css=@design.stylesheet(usage, optimize~),
        ),
      )
    }
  }
}
