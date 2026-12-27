///|
/// Components compose directly into the static document. No second view tree.
struct View[I] {
  root : @html.Node[I]
}

///|
/// Adapt a custom static node at the boundary of a component.
pub fn[I] from_node(root : @html.Node[I]) -> View[I] {
  { root, }
}

///|
pub fn[I] View::to_node(self : View[I]) -> @html.Node[I] {
  self.root
}

///|
fn[I] layout(
  attrs : Array[@html.Attribute[I]],
  children : Array[View[I]],
) -> View[I] {
  from_node(Element(Div, attrs, children.map(view => view.root)))
}

///|
pub fn[I] group(children : Array[View[I]]) -> View[I] {
  layout([], children)
}

///|
pub fn[I] reading(id : I, placeholder~ : String = "") -> View[I] {
  from_node(
    Element(
      Span,
      [Id(id)],
      if placeholder.is_empty() {
        []
      } else {
        [Text(placeholder)]
      },
    ),
  )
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
  from_node(Element(Div, attrs, fields.map(field => field.node())))
}

///|
pub fn[I] settings_panel(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.card), Inline(@design.settings_panel)], children)
}

///|
pub fn[I] split_row(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.split_row)], children)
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
  from_node(Element(Button, attrs, [Text(label)]))
}

///|
pub fn[I] feedback(id : I, inline~ : Bool = false) -> View[I] {
  from_node(
    Element(if inline { Span } else { P }, [Id(id), Role("status")], []),
  )
}

///|
pub fn[I] progress(id : I, label : String) -> View[I] {
  from_node(Element(Progress, [Id(id), Hidden, AriaLabel(label)], []))
}

///|
pub fn[I] form_grid(children : Array[View[I]]) -> View[I] {
  layout([Inline(@design.form_grid)], children)
}

///|
pub fn[I] checkbox(id : I, label : String) -> View[I] {
  from_node(
    Element(Label, [], [Void(Input, [Type("checkbox"), Id(id)]), Text(label)]),
  )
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
  from_node(Element(Label, [], [Text(label), Void(Input, attrs)]))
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
    Message(label) => from_node(Element(P, [], [Text(label)]))
    Live(target) => from_node(Element(P, [Id(target)], []))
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
  from_node(Element(Span, [], [Text(label)]))
}

///|
pub fn[I, S, V] Field::view(
  self : Field[I, S, V],
  placeholder? : String,
) -> View[I] {
  from_node(self.node(placeholder?))
}
