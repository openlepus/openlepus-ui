///|
/// A pure component can be passed directly as a renderer.
pub type Component[P, I] = (P) -> View[I]

///|
pub(all) struct ButtonProps[I] {
  id : I
  label : String
}

///|
pub(all) struct ConfirmationProps[I] {
  id : I
  prompt : Prompt[I]
  confirm : ButtonProps[I]
  cancel : ButtonProps[I]
}

///|
pub(all) struct ReadingsProps[I, S, V] {
  id : I
  fields : Array[Field[I, S, V]]
}

///|
pub(all) struct EditorProps[I, M] {
  id : I
  title : M
  hint : (I, M)
}

///|
pub(all) struct FilePickerProps[M] {
  label : M
  hint : M
  filename : M
  progress : M
}
