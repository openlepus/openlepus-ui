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
test "local styles survive repeated trees, template lowering and ordered placement" {
  let base : @css.Style = [Display(Grid)]
  let panel : @css.Style = [..base, Gap([Px(6)]), Hover([Display(Block)])]
  let other : @css.Style = [Display(Flex)]
  let tree : @html.Node[String] = Element(
    Div,
    [Class("shell"), Inline(panel)],
    [Element(Template, [], [Element(Span, [Inline(other)], [])])],
  )
  for optimize in [true, false] {
    let styles : @html.StyleRegistry = { optimize, entries: [], }
    let first = @html.render([tree.lower(styles)])
    let second = @html.render([tree.lower(styles)])
    assert_eq(first, second)
    assert_eq(styles.entries.length(), 2)
    let prefix = if optimize { "u" } else { "ui-inline-" }
    assert_true(first.contains("class=\"shell " + prefix + "0\""))
    let sheet = styles.compile([IncludeRemaining, Include(panel)])
    assert_eq(
      sheet,
      "." +
      prefix +
      "1{display:flex}." +
      prefix +
      "0{display:grid;gap:6px}." +
      prefix +
      "0:hover{display:block}",
    )
  }
}

///|
test "shared and component classes retain independent placement" {
  let shared : @css.Style = [Display(Grid)]
  let component : @css.Style = [Display(Flex)]
  let styles : @html.StyleRegistry = { optimize: true, entries: [], }
  let tree : @html.Node[String] = Element(
    Div,
    [Inline(component), Inline(shared), Inline(component)],
    [],
  )
  assert_eq(@html.render([tree.lower(styles)]), "<div class=\"u0 u1\"></div>")
  assert_eq(
    styles.compile([Include(shared), Include(component)]),
    ".u1{display:grid}.u0{display:flex}",
  )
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
