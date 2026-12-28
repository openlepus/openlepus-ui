///|
fn panel(
  locale : @i18n.Locale,
  key~ : String,
  style~ : @css.Style,
  identifier~ : String,
  host~ : String,
  title~ : String,
) -> @components.View[String] {
  let input_id = key + "-2"
  Element(Section, [Inline(style)], [
    Element(Header, [Inline(row)], [
      Element(Strong, [DataBind(key)], [Text(title)]),
      Element(Bdi, [Dir("ltr")], [Text(identifier)]),
    ]),
    Element(Span, [DataBind("status"), Id(key + "-0"), Inline(status)], [
      Text(locale.text(Online)),
    ]),
    Element(Div, [Inline(row)], [
      Element(Span, [DataBind("speed")], [Text(locale.text(Speed))]),
      Element(
        Bdi,
        [DataBind("rate"), Dir("ltr"), Id(key + "-1"), Inline(metric)],
        [Text(locale.number(128) + " Mbps")],
      ),
    ]),
    Element(Div, [Inline(row)], [
      Element(Label, [DataBind("host"), For(input_id)], [
        Text(locale.text(Host)),
      ]),
      Void(Input, [Inline(input), Id(input_id), Dir("auto"), Value(host)]),
    ]),
    Element(
      Button,
      [DataBind("button"), Type("button"), Id(key + "-3"), Inline(button)],
      [Text(locale.text(Refresh))],
    ),
  ])
}
