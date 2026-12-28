///|
pub fn[I] operation_status(id : I) -> View[I] {
  Element(
    Div,
    [
      Class("ui-operation-status"),
      Inline(@design.operation_status),
      Id(id),
      Role("status"),
    ],
    [],
  )
}

///|
/// Shared between the static document and the upload handler.
pub(all) struct FilePicker[I] {
  input : I
  filename : I
  info : I
  progress : I
}

///|
/// Lift local part IDs into the page identifier type during static rendering.
pub fn[I, K] FilePicker::map(
  self : FilePicker[I],
  wrap : (I) -> K,
) -> FilePicker[K] {
  {
    input: wrap(self.input),
    filename: wrap(self.filename),
    info: wrap(self.info),
    progress: wrap(self.progress),
  }
}

///|
pub fn[I, M] FilePicker::view(
  self : FilePicker[I],
  text : (M) -> String,
  props : FilePickerProps[M],
  disabled~ : Bool = false,
  required~ : Bool = false,
) -> View[I] {
  let { label, hint, filename, progress, } = props
  let attrs : Array[@html.Attribute[I]] = [Type("file"), Id(self.input)]
  if disabled {
    attrs.push(Disabled)
  }
  if required {
    attrs.push(Required)
  }
  attrs.push(AriaLabel(text(label)))
  Element(Div, [Class("ui-file-transfer"), Inline(@design.file_transfer)], [
    Element(Label, [Class("ui-file-picker"), Inline(@design.file_picker)], [
      Element(
        Svg,
        [
          ViewBox("0 0 24 24"),
          Width("30"),
          Height("30"),
          Fill("none"),
          Stroke("currentColor"),
          StrokeWidth("1.7"),
          StrokeLinecap("round"),
          StrokeLinejoin("round"),
          AriaHidden(true),
        ],
        [
          Element(
            Path,
            [
              PathData(
                "M12 15V3m-5 5 5-5 5 5M4 14v5a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-5",
              ),
            ],
            [],
          ),
        ],
      ),
      Element(Span, [], [Text(text(hint))]),
      Element(Span, [Id(self.filename)], [Text(text(filename))]),
      Void(Input, attrs),
    ]),
    Element(Span, [Id(self.info)], []),
    Element(Progress, [Id(self.progress), Hidden, AriaLabel(text(progress))], []),
  ])
}
