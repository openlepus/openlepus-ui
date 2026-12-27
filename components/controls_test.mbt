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
            @components.button("submit", label, disabled=true),
            @components.feedback("result", inline=true),
          ]),
          @components.progress("progress", "A & B"),
        ]),
      ])
      let markup = @html.render([form.to_node().lower(registry)])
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
    let view = @components.confirmation(
      "review",
      prompt,
      confirm=("commit", "Go"),
      cancel=("back", "Cancel"),
    )
    let html = @html.render([view.to_node().lower(registry)])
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
    @components.field("counter", (n : Int32) => {
      calls.val += 1
      n
    }),
  ]
  let view = @components.readings("stats", fields, state="waiting")
  assert_eq(
    @html.render([view.to_node()]),
    "<div id=\"stats\" data-state=\"waiting\"><span id=\"counter\"></span></div>",
  )
  assert_eq(calls.val, 0)
}
