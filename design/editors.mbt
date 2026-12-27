///|
/// Extra input selectors let a confirmation share the form controls' appearance.
pub fn editor_rules(
  extra_inputs~ : Array[@css.Selector] = [],
) -> @css.Stylesheet {
  [
    Include(disclosure),
    Global(
      @css.selector(settings_panel).descendant(@css.selector(disclosure)),
      [Color(Var(c_accent))],
    ),
    Global(@css.selector(disclosure).descendant(@css.selector(icon)), [
      Width(Px(16)),
      Height(Px(16)),
    ]),
    Group(
      [
        @css.selector(disclosure).disabled(),
        @css.selector(settings_panel)
        .has([@css.attr_eq("aria-expanded", "false")])
        .child(@css.selector(editor_panel)),
      ],
      [Display(None)],
    ),
    Include(editor_panel),
    Global(@css.selector(editor_panel).child(@css.tag(Span)), [
      Color(Var(c_sub)),
      caption,
      OverflowWrap(Anywhere),
    ]),
    Include(form_grid),
    Global(@css.selector(form_grid).descendant(@css.tag(Label)), [
      Display(Flex),
      FlexDirection(Column),
      JustifyContent(SpaceBetween),
      Gap([Px(6)]),
      caption,
      Color(Var(c_sub)),
      MinWidth(Px(0)),
    ]),
    Global(
      @css.selector(editor_panel).child(
        @css.tag(Label).has([@css.attr_eq("type", "checkbox")]),
      ),
      [
        Display(Flex),
        field_gap,
        AlignItems(Center),
        control_height,
        Cursor(Pointer),
      ],
    ),
    Global(@css.tag(Input).attr_eq("type", "checkbox"), [
      Margin([Px(0)]),
      Width(Px(18)),
      Height(Px(18)),
      FlexShrink(Number(0)),
    ]),
    Group(
      [@css.selector(form_grid).descendant(@css.tag(Input)), ..extra_inputs],
      [
        MinWidth(Px(0)),
        Width(Percent(100)),
        control_height,
        Background([Var(c_page)]),
        FontSize(Px(16)),
        Color(Var(c_text)),
        Padding([Px(9)]),
        Border([Px(1), Solid, Var(c_control)]),
        control_radius,
      ],
    ),
    Global(@css.selector(settings_panel).descendant(@css.selector(actions)), [
      Gap([Px(10)]),
      FlexWrap(Wrap),
    ]),
    Global(@css.selector(editor_panel).descendant(@css.tag(Button)), [
      Color(Var(c_page)),
      Background([Var(c_accent)]),
      Flex(Number(1)),
      Padding([Px(8), Px(12)]),
      FontSize(Px(14)),
      MinWidth(Min([Percent(100), Px(116)])),
    ]),
    Global(
      @css.selector(editor_panel).descendant(@css.tag(Button).enabled().hover()),
      [Color(Var(c_page)), Background([Var(c_text)])],
    ),
    Global(
      @css.selector(editor_panel).descendant(@css.tag(Button).disabled()),
      [Color(Var(c_muted)), Background([Var(c_soft)]), Opacity(Number(1))],
    ),
    Global(
      @css.selector(settings_panel)
      .descendant(@css.selector(actions))
      .descendant(@css.tag(Span)),
      [Width(Percent(100)), OverflowWrap(Anywhere), Color(Var(c_sub))],
    ),
    Group(
      [
        @css.selector(settings_panel)
        .descendant(@css.selector(actions))
        .descendant(@css.tag(Span).empty()),
      ],
      [Display(None)],
    ),
    Global(
      @css.selector(settings_panel)
      .has([@css.selector(disclosure).disabled()])
      .descendant(@css.selector(actions))
      .descendant(@css.attr_eq("role", "status")),
      [Color(Var(c_warn)), FontWeight(600)],
    ),
  ]
}

///|
/// List, row and action styles. The caller owns the section and its state.
pub fn editable_rows(
  list : @css.Selector,
  add~ : @css.Selector,
) -> @css.Stylesheet {
  [
    Global(list, [ListStyle(None), Padding([Px(0)])]),
    Global(list.empty(), [Display(None)]),
    Global(list.descendant(@css.tag(Li)), [
      Padding([Px(6), Px(0)]),
      BorderBottom([Px(1), Solid, Var(c_border)]),
    ]),
    Global(list.descendant(@css.selector(form_grid)), [columns(180)]),
    Global(list.descendant(@css.tag(Button).enabled()), [
      Color(Var(c_warn)),
      Background([Var(c_page)]),
    ]),
    Global(add.enabled(), [Color(Var(c_accent)), Background([Var(c_soft)])]),
  ]
}

///|
/// Compact status summary and its optional editable section.
pub fn summary_rules(
  summary : @css.Selector,
  editor : @css.Selector,
) -> @css.Stylesheet {
  [
    Group([summary, editor], [..stack(5), OverflowWrap(Anywhere)]),
    Group([summary, editor.child(@css.tag(Span))], muted_caption),
    Group(
      [
        summary.attr_eq("data-state", "absent"),
        summary.descendant(@css.tag(Span).empty()),
        editor.attr_eq("data-state", "absent"),
      ],
      [Display(None)],
    ),
  ]
}

///|
pub let separated_section : @css.Style = [
  BorderTop([Px(1), Solid, Var(c_border)]),
  PaddingTop(Px(12)),
  field_gap,
]
