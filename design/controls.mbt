///|
pub let icon : @css.Style = [
  Width(Px(19)),
  Height(Px(19)),
  Stroke(Paint(CurrentColor)),
  Fill(None),
  StrokeWidth([Number(1.85)]),
  StrokeLinecap(Round),
  StrokeLinejoin(Round),
  FlexShrink(Number(0)),
]

///|
pub let disclosure : @css.Style = [
  Gap([Px(4)]),
  FontSize(Px(14)),
  Padding([Px(0), Px(4)]),
]

///|
pub let action_grid : @css.Style = [
  Display(Grid),
  GridTemplateColumns([Repeat(2, [MinMax(Zero, Fr(1))])]),
  Gap([Px(4), Px(8)]),
]

///|
pub let pagination : @css.Style = [..action_grid]

///|
pub fn navigation_rules() -> @css.Stylesheet {
  [
    Include(action_grid),
    Include(pagination),
    Group(
      [
        @css.selector(action_grid).descendant(@css.tag(Button)),
        @css.selector(pagination).descendant(@css.tag(Button)),
      ],
      [control_height, Color(Var(c_accent))],
    ),
    Global(
      @css.selector(pagination).not([@css.has([@css.tag(Button).enabled()])]),
      [Display(None)],
    ),
  ]
}

///|
pub let operation_status : @css.Style = [
  WhiteSpace(PreLine),
  BorderInlineStart([Px(3), Solid, Var(c_accent)]),
  Padding([Px(4), Px(10)]),
  FontSize(Px(14)),
  LineHeight(Number(1.6)),
  OverflowWrap(Anywhere),
]

///|
pub fn operation_rules() -> @css.Stylesheet {
  let steps = @css.selector(operation_status)
  [
    Global(steps.empty(), [Display(None)]),
    Include(operation_status),
    Group(
      [
        steps.attr_eq("data-state", "warning"),
        steps.attr_eq("data-state", "error"),
      ],
      [BorderInlineStart([Px(3), Solid, Var(c_warn)])],
    ),
    Global(steps.attr_eq("data-state", "error"), [Background([Var(c_negative)])]),
  ]
}

///|
pub let file_transfer : @css.Style = [
  Display(Grid),
  Gap([Px(6)]),
  MinWidth(Px(0)),
  OverflowWrap(Anywhere),
]

///|
pub let file_picker : @css.Style = [
  Position(Relative),
  Display(Grid),
  JustifyItems(Center),
  AlignContent(Center),
  TextAlign(Center),
  Gap([Px(6)]),
  MinHeight(Px(152)),
  Padding([Px(18), Px(12)]),
  Border([Px(2), Dashed, Var(c_control)]),
  BorderRadius([Px(12)]),
  Background([Var(c_surface)]),
  Color(Var(c_accent)),
  MinWidth(Px(0)),
]

///|
pub fn file_rules() -> @css.Stylesheet {
  let group = @css.selector(file_transfer)
  let zone = @css.selector(file_picker)
  let input = zone.child(@css.tag(Input))
  let enabled = zone.has([@css.tag(Input).enabled()])
  [
    Include(file_transfer),
    Global(group.child(@css.tag(Span)), [caption, Color(Var(c_sub))]),
    Group([group.child(@css.tag(ProgressTag)), input], [
      Width(Percent(100)),
      MinWidth(Px(0)),
    ]),
    Include(file_picker),
    Global(zone.child(@css.tag(Span)), [
      FontSize(Px(14)),
      Color(Var(c_sub)),
      MaxWidth(Percent(100)),
      OverflowWrap(Anywhere),
    ]),
    Global(zone.child(@css.tag(Span).attr("id")), [
      FontWeight(600),
      Color(Var(c_accent)),
    ]),
    Group([enabled.hover(), zone.focus_within()], [
      BorderColor([Var(c_accent)]),
      Background([Var(c_soft)]),
    ]),
    Global(enabled.attr_eq("data-drag", "over"), [
      BorderStyle([Solid]),
      BorderColor([Var(c_accent)]),
      Background([Var(c_soft)]),
      Outline([Px(2), Solid, Var(c_accent)]),
      OutlineOffset(Px(2)),
    ]),
    Global(zone.has([@css.tag(Input).disabled()]), [Opacity(Number(0.65))]),
    Global(input, [
      Position(Absolute),
      Inset(Px(0)),
      Height(Percent(100)),
      Opacity(Number(0)),
      Cursor(Pointer),
    ]),
    Global(input.disabled(), [Cursor(Default)]),
  ]
}

///|
pub let table_region : @css.Style = [
  MaxHeight(Min([Rem(24), Vh(50)])),
  Overflow([Auto]),
  Font([Px(12), LineHeight(Number(1.5)), Family([Monospace])]),
]

///|
pub fn table_rules() -> @css.Stylesheet {
  let region = @css.selector(table_region)
  [
    Global(region.empty(), [Display(None)]),
    Include(table_region),
    Global(region.descendant(@css.is_any([@css.tag(Th), @css.tag(Td)])), [
      WhiteSpace(Nowrap),
      TextAlign(Start),
      Padding([Px(6), Px(8)]),
      BorderTop([Px(1), Solid, Var(c_border)]),
    ]),
  ]
}
