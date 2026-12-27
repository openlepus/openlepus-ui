///|
pub struct Editor[I, M] {
  list : I
  template : I
  inputs : Array[(M, (Int32) -> I)]
  remove : (M, (Int32) -> I)
  add : (M, I)
}

///|
pub fn[I, M] editor(
  list : I,
  template : I,
  inputs : Array[(M, (Int32) -> I)],
  remove~ : (M, (Int32) -> I),
  add~ : (M, I),
) -> Editor[I, M] {
  { list, template, inputs, remove, add, }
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
    Element(Template, [Id(self.template)], [
      Element(Li, [], [
        Element(
          Div,
          if style is Some(value) {
            [Inline(value)]
          } else {
            []
          },
          self.inputs.map(col => {
            Element(Label, [], [
              Text(text(col.0)),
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
        Element(Button, [Type("button")], [Text(text(self.remove.0))]),
      ]),
    ]),
    Element(Button, [Id(self.add.1), Type("button"), Disabled], [
      Text(text(self.add.0)),
    ]),
  ]
}

///|
pub fn[I, M] Editor::labels(
  self : Editor[I, M],
  index : Int32,
  write : (I, M) -> Unit,
) -> Unit {
  for (key, id) in self.inputs {
    write(id(index), key)
  }
  write((self.remove.1)(index), self.remove.0)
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
