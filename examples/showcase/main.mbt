///|
fn main {
  for optimize in [true, false] {
    for tag in ["en", "zh-CN", "ar"] {
      let registry : @html.StyleRegistry = { entries: [page], }
      let locale = @i18n.locale(tag)
      let heading = locale.text(Overview)
      let variants : Array[(String, @css.Style, @i18n.Message)] = [
        ("regular", comfortable, Comfortable),
        ("dense", compact, Compact),
      ]
      let panels = variants.map(variant => {
        let (key, style, title) = variant
        panel(
          locale,
          key~,
          style~,
          title=locale.text(title),
          identifier="192.0.2.24",
          host="edge-01",
        )
      })
      let body = gallery(locale, panels).map(n => n.lower(registry))
      let atoms = if optimize {
        registry.compile()
      } else {
        registry.entries.map(s => @css.stylesheet([s])).join("")
      }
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
          body_attrs=[Class(@css.attrs([page]).class_name)],
          body~,
          css=(@design.theme + atoms + context).replace_all(old="\n", new=""),
        ),
      )
    }
  }
}
