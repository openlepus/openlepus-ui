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
  usage~ : @html.Usage = @html.Usage::new(),
  compact~ : Bool = false,
) -> String {
  let role = if compact { @html.Role::Compact } else { Comfortable }
  let style = usage.register(role)
  let buf = StringBuilder()
  buf.write_string(
    "<section class=\"\{style}\"><header class=\"\{usage.register(Row)}\"><strong data-bind=\"\{@html.escape(key)}\">\{@html.escape(title)}</strong><bdi dir=\"ltr\">\{@html.escape(identifier)}</bdi></header>",
  )
  for index, item in items {
    let id = "\{@html.escape(key)}-\{index}"
    let part = match item {
      Status(text) =>
        "<span data-bind=\"status\" id=\"\{id}\" class=\"\{usage.register(Status)}\">\{@html.escape(text)}</span>"
      Metric(label, value) =>
        "<div class=\"\{usage.register(Row)}\"><span data-bind=\"speed\">\{@html.escape(label)}</span><bdi data-bind=\"rate\" dir=\"ltr\" id=\"\{id}\" class=\"\{usage.register(Metric)}\">\{@html.escape(value)}</bdi></div>"
      Input(label, value) =>
        "<div class=\"\{usage.register(Row)}\"><label data-bind=\"host\" for=\"\{id}\">\{@html.escape(label)}</label><input class=\"\{usage.register(Input)}\" id=\"\{id}\" dir=\"auto\" value=\"\{@html.escape(value)}\"></div>"
      Button(label) =>
        "<button data-bind=\"button\" type=\"button\" id=\"\{id}\" class=\"\{usage.register(Button)}\">\{@html.escape(label)}</button>"
    }
    buf.write_string(part)
  }
  buf.write_string("</section>")
  buf.to_string()
}

///|
pub fn page(
  locale : @i18n.Locale,
  usage : @html.Usage,
  emit : (@html.Usage) -> String,
) -> String {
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
      usage~,
    )
  })
  let body = blocks.join("")
  let page = usage.register(Page)
  let css = emit(usage)
  "<!doctype html><html lang=\"\{locale.lang()}\" dir=\"\{locale.dir()}\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>\{heading}</title><style>\{css}</style></head><body class=\"\{page}\"><h1 data-bind=\"heading\">\{heading}</h1>\{body}</body></html>"
}
