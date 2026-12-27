///|
fn panel(
  locale : @i18n.Locale,
  usage : @html.Usage,
  compact~ : Bool,
  identifier~ : String,
  host~ : String,
  title~ : String,
) -> @components.View[String] {
  let key = if compact { "dense" } else { "regular" }
  let style = usage.register(if compact { Compact } else { Comfortable })
  let row = usage.register(Row)
  let input = key + "-2"
  Element(Section, [Class(style)], [
    Element(Header, [Class(row)], [
      Element(Strong, [DataBind(key)], [Text(title)]),
      Element(Bdi, [Dir("ltr")], [Text(identifier)]),
    ]),
    Element(
      Span,
      [DataBind("status"), Id(key + "-0"), Class(usage.register(Status))],
      [Text(locale.text(Online))],
    ),
    Element(Div, [Class(row)], [
      Element(Span, [DataBind("speed")], [Text(locale.text(Speed))]),
      Element(
        Bdi,
        [
          DataBind("rate"),
          Dir("ltr"),
          Id(key + "-1"),
          Class(usage.register(Metric)),
        ],
        [Text(locale.number(128) + " Mbps")],
      ),
    ]),
    Element(Div, [Class(row)], [
      Element(Label, [DataBind("host"), For(input)], [Text(locale.text(Host))]),
      Void(Input, [
        Class(usage.register(Input)),
        Id(input),
        Dir("auto"),
        Value(host),
      ]),
    ]),
    Element(
      Button,
      [
        DataBind("button"),
        Type("button"),
        Id(key + "-3"),
        Class(usage.register(Button)),
      ],
      [Text(locale.text(Refresh))],
    ),
  ])
}
