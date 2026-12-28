///|
/// Decorative SVG sprite. The containing control supplies its accessible name.
pub fn[I] icon(href : String, use_id? : I) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Href(href)]
  if use_id is Some(id) {
    attrs.push(Id(id))
  }
  Element(Svg, [Class("ui-icon"), Inline(@design.icon), AriaHidden(true)], [
    Element(Use, attrs, []),
  ])
}

///|
pub fn[I] heading(title : String, icon~ : View[I], id? : I) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = []
  if id is Some(target) {
    attrs.push(Id(target))
  }
  Element(H2, attrs, [icon, Text(title)])
}

///|
pub(all) enum IconAction[I] {
  Invoke(I)
  Toggle(I, Bool)
  ShowModal(I)
  Close(I)
  Popover(I)
}

///|
pub fn[I] icon_button(
  action : IconAction[I],
  label : String,
  icon~ : View[I],
  disabled~ : Bool = false,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [
    Inline(@design.icon_control),
    Type("button"),
    AriaLabel(label),
    Title(label),
  ]
  match action {
    Invoke(id) => attrs.push(Id(id))
    Toggle(id, pressed) => {
      attrs.push(Id(id))
      attrs.push(AriaPressed(pressed))
    }
    ShowModal(id) => {
      attrs.push(Commandfor(id))
      attrs.push(Command("show-modal"))
    }
    Close(id) => {
      attrs.push(Commandfor(id))
      attrs.push(Command("close"))
    }
    Popover(id) => attrs.push(Popovertarget(id))
  }
  if disabled {
    attrs.push(Disabled)
  }
  Element(Button, attrs, [icon])
}

///|
/// The accessible name combines the visible action and its section heading.
pub fn[I] disclosure(
  id : I,
  label : (I, String),
  title~ : String,
  heading~ : I,
  panel~ : I,
  indicator~ : View[I],
) -> View[I] {
  Element(
    Button,
    [
      Type("button"),
      Class("ui-disclosure"),
      Inline(@design.disclosure),
      Id(id),
      AriaLabelledby([label.0, heading]),
      Title(title),
      AriaExpanded(false),
      AriaControls(panel),
    ],
    [Element(Span, [Id(label.0)], [Text(label.1)]), indicator],
  )
}

///|
pub fn[I] action_grid(children : Array[View[I]]) -> View[I] {
  layout([Class("ui-action-grid"), Inline(@design.action_grid)], children)
}

///|
pub fn[I] pagination(previous~ : (I, String), next~ : (I, String)) -> View[I] {
  layout([Class("ui-pagination"), Inline(@design.pagination)], [
    button({ id: previous.0, label: previous.1, }, disabled=true),
    button({ id: next.0, label: next.1, }, disabled=true),
  ])
}

///|
/// Keep the template beside the scroll region used by browser.table.
pub fn[I] data_table(id : I, status~ : I, ltr~ : Bool = false) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [
    Id(id),
    Class("ui-table-region"),
    Inline(@design.table_region),
  ]
  if ltr {
    attrs.push(Dir("ltr"))
  }
  attrs.push(Tabindex(0))
  attrs.push(AriaLabelledby([status]))
  Element(Div, [], [
    Element(P, [Id(status), AriaLive("polite")], []),
    Element(Div, attrs, []),
    Element(Template, [], [
      Element(Table, [], [
        Element(Thead, [], [Element(Tr, [], [Element(Th, [], [])])]),
        Element(Tbody, [], [Element(Tr, [], [Element(Td, [], [])])]),
      ]),
    ]),
  ])
}
