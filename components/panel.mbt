///|
fn cls(role : @html.Role) -> String {
  role.text()
}

///|
pub(all) enum Item {
  Status(String)
  Metric(String, String)
  Input(String, String)
  Button(String)
}

///|
pub fn panel(
  key : String,
  title : String,
  identifier : String,
  items : Array[Item],
  compact~ : Bool = false,
) -> String {
  let role = if compact { @html.Role::Compact } else { Comfortable }
  let style = role.text()
  let buf = StringBuilder()
  buf.write_string(
    "<section class=\"\{style}\"><header class=\"\{cls(Row)}\"><strong>\{@html.escape(title)}</strong><bdi dir=\"ltr\">\{@html.escape(identifier)}</bdi></header>",
  )
  for index, item in items {
    let id = "\{@html.escape(key)}-\{index}"
    let part = match item {
      Status(text) =>
        "<span id=\"\{id}\" class=\"\{cls(Status)}\">\{@html.escape(text)}</span>"
      Metric(label, value) =>
        "<div class=\"\{cls(Row)}\"><span>\{@html.escape(label)}</span><bdi dir=\"ltr\" id=\"\{id}\" class=\"\{cls(Metric)}\">\{@html.escape(value)}</bdi></div>"
      Input(label, value) =>
        "<div class=\"\{cls(Row)}\"><label for=\"\{id}\">\{@html.escape(label)}</label><input class=\"\{cls(Input)}\" id=\"\{id}\" dir=\"auto\" value=\"\{@html.escape(value)}\"></div>"
      Button(label) =>
        "<button type=\"button\" id=\"\{id}\" class=\"\{cls(Button)}\">\{@html.escape(label)}</button>"
    }
    buf.write_string(part)
  }
  buf.write_string("</section>")
  buf.to_string()
}

///|
pub fn page(locale : @i18n.Locale, css : String) -> String {
  let heading = locale.text(Overview)
  let blocks = [false, true].map(compact => {
    let title = locale.text(if compact { Compact } else { Comfortable })
    panel(
      if compact {
        "dense"
      } else {
        "regular"
      },
      title,
      "192.0.2.24",
      [
        Status(locale.text(Online)),
        Metric(locale.text(Speed), locale.number(128) + " Mbps"),
        Input(locale.text(Host), "edge-01"),
        Button(locale.text(Refresh)),
      ],
      compact~,
    )
  })
  let body = blocks.join("")
  "<!doctype html><html lang=\"\{locale.lang()}\" dir=\"\{locale.dir()}\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>\{heading}</title><style>\{css}</style></head><body class=\"\{cls(Page)}\"><h1>\{heading}</h1>\{body}</body></html>"
}
