///|
test "static templates escape text, inputs and attributes" {
  let nodes : Array[@html.Node[String]] = [
    Element(Template, [Id("a")], [
      Element(Form, [Inert], [Void(Input, [Value("\"&")]), Text("<b>")]),
    ]),
  ]
  assert_eq(
    @html.render(nodes),
    "<template id=\"a\"><form inert><input value=\"&quot;&amp;\">&lt;b&gt;</form></template>",
  )
  let doc = @html.document(
    head=[],
    body=nodes,
    lang="ar",
    dir="rtl",
    css="",
    script="a < b",
  )
  assert_true(doc.contains("lang=\"ar\" dir=\"rtl\""))
  assert_true(doc.contains("<script type=\"module\">a < b</script>"))
  for asset in ["</ScRiPt >", "<!--"] {
    let bad = Some(@html.document(head=[], body=[], css="", script=asset)) catch {
      _ => None
    }
    assert_true(bad is None)
  }
}
