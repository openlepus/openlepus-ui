///|
test "explicit placement and grouped nesting preserve specificity and order" {
  let a : @css.Style = [Padding([Px(2)])]
  let b : @css.Style = [Display(Grid)]
  let entries = [("one", "a", a), ("two", "b", b)]
  let sheet : @css.Stylesheet = [
    Include(b),
    Group([@css.selector(a), @css.tag(Button)], [
      Display(Block),
      Hover([Display(None)]),
      Child(b, [Margin([Auto])]),
      Display(Flex),
    ]),
    Include(a),
    Media(PrefersReducedMotion(NoPreference), [
      Global(@css.tag(Main).descendant(b), [Display(None)]),
    ]),
  ]
  for optimize in [true, false] {
    assert_eq(
      @css.compile(entries, sheet~, optimize~),
      ".b{display:grid}.a,button{display:block}.a:hover,button:hover{display:none}.a>.b,button>.b{margin:auto}.a,button{display:flex}.a{padding:2px}@media (prefers-reduced-motion:no-preference){main .b{display:none}}",
    )
  }
}

///|
test "global selectors retain lists and relative structure" {
  let extra = @css.tag(Li).nth_child(1, 4)
  let button = @css.id("more")
  let sheet : @css.Stylesheet = [
    Group(
      [
        @css.id("items").not([@css.has([extra])]).adjacent(button),
        @css.class_name("list")
        .has([button.attr_eq("aria-expanded", "false")])
        .descendant(extra),
      ],
      [Display(None)],
    ),
    Global(
      @css.tag(Body)
      .has([@css.id("status").not([@css.attr_eq("data-state", "fresh")])])
      .descendant(@css.is_any([@css.id("bar"), @css.class_name("plot")])),
      [Display(None)],
    ),
    Global(@css.tag(Li).nth_child(-1, 2).before(), [Display(Block)]),
  ]
  assert_eq(
    @css.compile([], sheet~),
    "#items:not(:has(li:nth-child(n+4)))+#more,.list:has(#more[aria-expanded=\"false\"]) li:nth-child(n+4){display:none}body:has(#status:not([data-state=\"fresh\"])) :is(#bar,.plot){display:none}li:nth-child(-n+2)::before{display:block}",
  )
}

///|
test "reject unresolved, duplicated or conditional placement and malformed selectors" {
  let s : @css.Style = [Display(Grid)]
  let entries = [("item", "a", s)]
  let cases : Array[@css.Stylesheet] = [
    [],
    [Include(s), Include(s)],
    [IncludeRemaining, IncludeRemaining],
    [Media(MaxWidth(Px(20)), [IncludeRemaining])],
    [Include([Display(Grid)])],
    [Media(MaxWidth(Px(20)), [Include(s)])],
    [Include(s), Group([], s)],
    [Include(s), Global(@css.id("bad,body"), s)],
    [Include(s), Global(@css.attr("x]"), s)],
    [Include(s), Global(@css.has([]), s)],
    [Include(s), Global(@css.child(s), s)],
    [Include(s), Global(@css.has([@css.has([@css.selector(s)])]), s)],
    [Include(s), Global(@css.tag(Li).before().last_child(), s)],
    [Include(s), Global(@css.selector([Display(Block)]), s)],
  ]
  for i, sheet in cases {
    try @css.compile(entries, sheet~) catch {
      @css.Invalid(_) => ()
      e => raise e
    } noraise {
      _ => fail("unexpected success \{i}")
    }
  }
}

///|
test "selectors quote values and keep reusable predicates immutable" {
  let state = @css.attr_eq("data-label", "a\"b\\c")
  let sheet : @css.Stylesheet = [
    Global(state, [Display(Block)]),
    Global(state.hover(), [Display(Flex)]),
  ]
  assert_eq(
    @css.compile([], sheet~),
    "[data-label=\"a\\\"b\\\\c\"]{display:block}[data-label=\"a\\\"b\\\\c\"]:hover{display:flex}",
  )
}

///|
test "automatic placement preserves explicit order on either side" {
  let a : @css.Style = [Display(Grid)]
  let b : @css.Style = [Display(Block)]
  let c : @css.Style = [Display(Flex)]
  let entries = [("a", "a", a), ("b", "b", b), ("c", "c", c)]
  for optimize in [true, false] {
    assert_eq(
      @css.compile(
        entries,
        sheet=[Include(c), IncludeRemaining, Include(a)],
        optimize~,
      ),
      ".c{display:flex}.b{display:block}.a{display:grid}",
    )
  }
}
