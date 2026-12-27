///|
pub fn[I] operation_status(id : I) -> View[I] {
  from_node(
    Element(Div, [Inline(@design.operation_status), Id(id), Role("status")], []),
  )
}

///|
/// A local file, its selection label, metadata and upload progress.
/// Validation and transfer policy belong to the caller.
pub fn[I] file_picker(
  id : I,
  label : String,
  hint~ : String,
  filename~ : (I, String),
  info~ : I,
  progress~ : (I, String),
  disabled~ : Bool = false,
  required~ : Bool = false,
) -> View[I] {
  let attrs : Array[@html.Attribute[I]] = [Type("file"), Id(id)]
  if disabled {
    attrs.push(Disabled)
  }
  if required {
    attrs.push(Required)
  }
  attrs.push(AriaLabel(label))
  from_node(
    Element(Div, [Inline(@design.file_transfer)], [
      Element(Label, [Inline(@design.file_picker)], [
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
        Element(Span, [], [Text(hint)]),
        Element(Span, [Id(filename.0)], [Text(filename.1)]),
        Void(Input, attrs),
      ]),
      Element(Span, [Id(info)], []),
      Element(Progress, [Id(progress.0), Hidden, AriaLabel(progress.1)], []),
    ]),
  )
}
