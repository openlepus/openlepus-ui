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

///|
test "template and ordinary nodes share Luna rules and resolve conflicts locally" {
  let base = @css.create([@css.rule("display", "grid")])
  let panel = @css.create([
    @css.rule("display", "flex"),
    @css.rule_on(":hover", "display", "block"),
  ])
  let styles : @html.StyleRegistry = { entries: [], }
  let tree : @html.Node[String] = Element(Template, [], [
    Element(Div, [Class("shell"), Inline(base), Inline(panel)], []),
  ])
  let first = @html.render([tree.lower(styles)])
  assert_eq(first, @html.render([tree.lower(styles)]))
  assert_true(first.contains("shell " + @css.attrs([panel]).class_name))
  assert_eq(styles.compile(), @css.stylesheet([panel]))
  assert_true(styles.compile().contains(":hover"))
}

///|
test "bindings check serialized names and separate template scopes" {
  let item : @html.Node[String] = Void(Input, [Id("entry")])
  let page : @html.Node[String] = Element(Div, [], [
    item,
    Element(Template, [], [item]),
  ])
  assert_eq(page.binding_ids(identify=x => x).length(), 2)
  let bad : @html.Node[String] = Element(Div, [Id("ENTRY")], [item])
  assert_true(
    (Some(bad.binding_ids(identify=x => x.to_lower())) catch { _ => None })
    is None,
  )
}
