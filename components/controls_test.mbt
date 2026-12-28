///|
test "views share a stylesheet across locales and escape once at delivery" {
  for optimize in [false, true] {
    let registry : @html.StyleRegistry = { entries: [], optimize, }
    for label in ["Apply", "提交", "تطبيق"] {
      let form = @components.settings_panel([
        @components.split_row([@components.reading("title", placeholder=label)]),
        @components.editor_panel("form", labelled_by="title", [
          @components.form_grid([
            @components.text_input("address", "<MAC>", ltr=true),
            @components.text_input("secret", "Password", password=true),
          ]),
          @components.checkbox("enabled", label),
          @components.actions([
            @components.button({ id: "submit", label, }, disabled=true),
            @components.feedback("result"),
          ]),
          @components.progress("progress", "A & B"),
        ]),
      ])
      let markup = @html.render([form.lower(registry)])
      assert_true(markup.contains("aria-labelledby=\"title\""))
      assert_true(markup.contains("dir=\"ltr\""))
      assert_true(markup.contains("type=\"password\""))
      assert_true(markup.contains("aria-label=\"A &amp; B\""))
      assert_true(markup.contains("&lt;MAC&gt;"))
      assert_true(markup.contains(">" + label + "</button>"))
      assert_true(markup.contains("role=\"status\""))
      assert_false(markup.contains(" style="))
      assert_eq(registry.entries.length(), 6)
    }
    let css = registry.compile([IncludeRemaining])
    assert_true(css.contains("display:grid"))
  }
}

///|
test "confirmation keeps cancel enabled and separates dynamic and typed prompts" {
  let registry : @html.StyleRegistry = { entries: [], optimize: true, }
  for
    prompt in [
      @components.Prompt::Message("<review>"),
      Live("summary"),
      TextEntry("token", "Verify"),
    ] {
    let review : @components.Component[
      @components.ConfirmationProps[String, String],
      String,
    ] = @components.confirmation
    let view = review({
      id: "review",
      prompt,
      confirm: { id: "commit", label: "Go", },
      cancel: { id: "back", label: "Cancel", },
    })
    let html = @html.render([view.lower(registry)])
    assert_true(
      html.contains("id=\"commit\" type=\"button\" disabled>Go</button>"),
    )
    assert_true(html.contains("id=\"back\" type=\"button\">Cancel</button>"))
    match prompt {
      Message(_) => assert_true(html.contains("&lt;review&gt;"))
      Live(_) => assert_true(html.contains("<p id=\"summary\"></p>"))
      TextEntry(_, _) =>
        assert_true(
          html.contains(
            "<label>Verify<input type=\"text\" id=\"token\"></label>",
          ),
        )
    }
  }
}

///|
test "static readings do not evaluate live selectors" {
  let calls = Ref(0)
  let fields = [
    (n : Int32) => {
      calls.val += 1
      n
    },
  ]
  let view = @components.readings({ id: "stats", fields, }, state="waiting")
  assert_eq(
    @html.render([view]),
    "<div id=\"stats\" data-state=\"waiting\"><span></span></div>",
  )
  assert_eq(calls.val, 0)
}

///|
test "embedded sheets see styles in the body and template before serialization" {
  for label in ["Choose file", "选择文件", "اختر ملفًا"] {
    let refs : @components.FilePicker[String] = {
      input: "file",
      filename: "name",
      info: "info",
      progress: "progress",
    }
    let picker = refs.view(
      x => x,
      { label, hint: "Drop & choose", filename: label, progress: label, },
      disabled=true,
      required=true,
    )
    let document : @html.Node[String] = Element(Html, [], [
      Element(Head, [], [Sheet(@design.file_rules())]),
      Element(Body, [], [Element(Template, [], [picker])]),
    ])
    let markup = document.static_html(identify=id => id, colors=@design.colors)
    assert_true(markup.contains("<style>"))
    assert_true(markup.contains("dashed"))
    assert_true(markup.contains("data-drag"))
    assert_true(markup.contains("Drop &amp; choose"))
    assert_true(markup.contains("disabled required"))
    assert_true(markup.contains("aria-label=\"" + label + "\""))
    assert_true(markup.contains("id=\"progress\" hidden"))
  }
}

///|
test "disclosure, icon commands, table and pager retain accessible targets" {
  let marker = @components.icon("#mark", use_id="symbol")
  let page = @components.group([
    @components.heading("Details", id="title", icon=marker),
    @components.disclosure(
      "toggle",
      ("label", "Show"),
      heading="title",
      panel="body",
      title="Settings",
      indicator=@components.icon("#arrow"),
    ),
    @components.icon_button(
      ShowModal("dialog"),
      "Help",
      icon=@components.icon("#help"),
    ),
    @components.action_grid([
      @components.button({ id: "refresh", label: "Refresh", }),
    ]),
    @components.data_table("body", status="summary", ltr=true),
    @components.pagination(previous=("previous", "Back"), next=("next", "Next")),
    @components.operation_status("live"),
  ])
  let styles : @html.StyleRegistry = { entries: [], optimize: true, }
  let html = @html.render([page.lower(styles)])
  assert_true(html.contains("aria-labelledby=\"label title\""))
  assert_true(html.contains("aria-expanded=\"false\" aria-controls=\"body\""))
  assert_true(html.contains("commandfor=\"dialog\" command=\"show-modal\""))
  assert_true(
    html.contains("aria-labelledby=\"summary\"></div><template><table>"),
  )
  assert_true(html.contains("id=\"live\" role=\"status\""))
  let css = styles.compile(
    [
      IncludeRemaining,
      ..@design.navigation_rules(),
      ..@design.table_rules(),
      ..@design.operation_rules(),
    ],
    colors=@design.colors,
  )
  assert_true(css.contains("overflow:auto"))
  assert_true(css.contains("border-inline-start"))
}

///|
test "custom children and projected readings share one tree" {
  let id : @components.Field[String, String, String] = @components.field(
    "id",
    value => value,
    ltr=true,
  )
  let caption : @html.Node[String] = Element(Span, [], [Text("عنوان & ")])
  let nodes : Array[@components.View[String]] = [
    caption,
    id.view(placeholder="<"),
  ]
  let row = @components.inline_text([..nodes, @components.reading("status")])
  assert_eq(
    @html.render([Element(Div, [], [row])]),
    "<div><span><span>عنوان &amp; </span><span id=\"id\" dir=\"ltr\"><!--t:0-->&lt;<!--/t--></span><span id=\"status\"></span></span></div>",
  )
}

///|
test "confirmation references survive locale changes and independent instances" {
  fn dialog(prefix : String) -> @components.ConfirmationProps[String, Int32] {
    {
      id: prefix,
      prompt: TextEntry(prefix + "-input", 0),
      confirm: { id: prefix + "-ok", label: 1, },
      cancel: { id: prefix + "-back", label: 2, },
    }
  }
  let first = dialog("one")
  let second = dialog("two")
  for
    labels in [
      ["Enter", "Apply", "Cancel"],
      ["输入", "应用", "取消"],
      ["إدخال", "تطبيق", "إلغاء"],
    ] {
    let text = key => labels[key]
    let page : @html.Node[String] = Element(Div, [], [
      first.view(text),
      second.view(text),
    ])
    let ids = page.binding_ids(identify=x => x)
    assert_eq(ids.length(), 8)
    assert_eq(ids[2], first.confirm.id)
    assert_eq(ids[7], second.cancel.id)
    let registry : @html.StyleRegistry = { entries: [], optimize: true, }
    let markup = @html.render([page.lower(registry)])
    for label in labels {
      assert_true(markup.contains(label))
    }
  }
}

///|
test "action identity is independent of translation and carries a typed event" {
  let action = @components.action("reload", on_click=42, key=x => x)
  let node : @html.Node[String] = action.view(_ => "刷新")
  assert_eq(action.on_click, 42)
  assert_eq(
    @html.render([node]),
    "<button type=\"button\" data-bind=\"reload\">刷新</button>",
  )
  let duplicate : @html.Node[String] = Element(Div, [], [node, node])
  assert_true(
    (Some(duplicate.binding_ids(identify=x => x)) catch { _ => None }) is None,
  )
}
