///|
/// Component results and custom elements compose without adapters.
pub type View[I] = @html.Node[I]

///|
fn[I] layout(
  attrs : Array[@html.Attribute[I]],
  children : Array[View[I]],
) -> View[I] {
  Element(Div, attrs, children)
}

///|
pub fn[I] group(children : Array[View[I]]) -> View[I] {
  layout([], children)
}

///|
pub fn[I] reading(
  id : I,
  placeholder~ : String = "",
  strong~ : Bool = false,
  ltr~ : Bool = false,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Id(id)]
  if ltr {
    attrs.push(Dir("ltr"))
  }
  Element(
    if strong {
      Strong
    } else {
      Span
    },
    attrs,
    if placeholder.is_empty() {
      []
    } else {
      [Text(placeholder)]
    },
  )
}

///|
pub fn[I] inline_text(children : Array[View[I]]) -> View[I] {
  Element(Span, [], children)
}

///|
pub fn[I, S, V] readings(
  id : I,
  fields : Array[Field[I, S, V]],
  state? : String,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Id(id)]
  if state is Some(value) {
    attrs.push(DataState(value))
  }
  Element(Div, attrs, fields.map(field => field.view()))
}

///|
pub fn[I] settings_panel(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.card), Inline(@design.settings_panel)], children)
}

///|
pub fn[I] split_row(children : Array[View[I]], style? : @css.Style) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Inline(@design.split_row)]
  if style is Some(extra) {
    attrs.push(Inline(extra))
  }
  layout(attrs, children)
}

///|
pub fn[I] actions(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.actions)], children)
}

///|
pub fn[I] editor_panel(
  id : I,
  children : Array[View[I]],
  labelled_by? : I,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Id(id), Inline(@design.editor_panel)]
  if labelled_by is Some(title) {
    attrs.push(Tabindex(-1))
    attrs.push(AriaLabelledby([title]))
  }
  layout(attrs, children)
}

///|
pub fn[I] button(id : I, label : String, disabled~ : Bool = false) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Id(id), Type("button")]
  if disabled {
    attrs.push(Disabled)
  }
  Element(Button, attrs, [Text(label)])
}

///|
pub fn[I] feedback(id : I, inline~ : Bool = false) -> View[I] {
  Element(if inline { Span } else { P }, [Id(id), Role("status")], [])
}

///|
pub fn[I] progress(id : I, label : String) -> View[I] {
  Element(Progress, [Id(id), Hidden, AriaLabel(label)], [])
}

///|
pub fn[I] form_grid(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.form_grid)], children)
}

///|
pub fn[I] checkbox(id : I, label : String) -> View[I] {
  Element(Label, [], [Void(Input, [Type("checkbox"), Id(id)]), Text(label)])
}

///|
pub fn[I] text_input(
  id : I,
  label : String,
  password~ : Bool = false,
  ltr~ : Bool = false,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [
    Type(if password { "password" } else { "text" }),
    Id(id),
  ]
  if ltr {
    attrs.push(Dir("ltr"))
  }
  Element(Label, [], [Text(label), Void(Input, attrs)])
}

///|
pub(all) enum Prompt[I] {
  Message(String)
  Live(I)
  TextEntry(I, String)
}

///|
/// Confirmation starts disabled until the owner has validated the request.
pub fn[I] confirmation(
  id : I,
  prompt : Prompt[I],
  confirm~ : (I, String),
  cancel~ : (I, String),
) -> View[I] {
  let content : View[I] = match prompt {
    Message(label) => Element(P, [], [Text(label)])
    Live(target) => Element(P, [Id(target)], [])
    TextEntry(target, label) => text_input(target, label)
  }
  editor_panel(id, [
    content,
    actions([
      button(confirm.0, confirm.1, disabled=true),
      button(cancel.0, cancel.1),
    ]),
  ])
}

///|
pub fn[I] card(children : Array[View[I]], style? : @css.Style) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Inline(@design.card)]
  if style is Some(extra) {
    attrs.push(Inline(extra))
  }
  layout(attrs, children)
}

///|
pub fn[I] hint(label : String) -> View[I] {
  Element(Span, [], [Text(label)])
}
