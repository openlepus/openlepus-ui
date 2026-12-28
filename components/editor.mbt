///|
pub struct Editor[I, M] {
  list : I
  inputs : Array[M]
  remove : M
  add : M
}

///|
pub fn[I, M] editor(
  list : I,
  inputs : Array[M],
  remove~ : M,
  add~ : M,
) -> Editor[I, M] {
  { list, inputs, remove, add, }
}

///|
pub fn[I, M] Editor::nodes(
  self : Editor[I, M],
  text : (M) -> String,
  style? : @css.Style,
  ltr~ : Bool = false,
) -> Array[@html.Node[I]] {
  [
    Element(Ul, [Id(self.list)], []),
    Element(Template, [], [
      Element(Li, [], [
        Element(
          Div,
          if style is Some(value) {
            [Class("ui-form-grid"), Inline(value)]
          } else {
            []
          },
          self.inputs.map(col => {
            Element(Label, [], [
              Text(text(col)),
              Void(
                Input,
                if ltr {
                  [Type("text"), Dir("ltr")]
                } else {
                  [Type("text")]
                },
              ),
            ])
          }),
        ),
        Element(Button, [Type("button")], [Text(text(self.remove))]),
      ]),
    ]),
    Element(Button, [Type("button"), Disabled], [Text(text(self.add))]),
  ]
}

///|
/// A titled row editor with a persistent hint and one inert row template.
pub fn[I, M] Editor::section(
  self : Editor[I, M],
  text : (M) -> String,
  props : EditorProps[I, M],
  state? : String,
  ltr~ : Bool = false,
) -> View[I] {
  let { id, title, hint, } = props
  let attrs : Array[@html.Attribute[I]] = [Id(id)]
  if state is Some(value) {
    attrs.push(DataState(value))
  }
  Element(
    Div,
    attrs,
    [
      Element(Strong, [], [Text(text(title))]),
      Element(Span, [Id(hint.0)], [Text(text(hint.1))]),
      ..self.nodes(text, style=@design.form_grid, ltr~),
    ],
  )
}
