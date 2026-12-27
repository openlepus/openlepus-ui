///|
fn main {
  for optimize in [true, false] {
    for tag in ["en", "zh-CN", "ar"] {
      let usage = @html.Usage::new(compact=optimize)
      let locale = @i18n.locale(tag)
      let heading = locale.text(Overview)
      let variants : Array[(String, @html.Role, @i18n.Message)] = [
        ("regular", Comfortable, Comfortable),
        ("dense", Compact, Compact),
      ]
      let panels = variants.map(variant => {
        let (key, style, title) = variant
        panel(
          locale,
          usage,
          key~,
          style~,
          title=locale.text(title),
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
          body=gallery(locale, panels),
          css=@design.stylesheet(usage, optimize~, sheet=gallery_rules()),
        ),
      )
    }
  }
}
