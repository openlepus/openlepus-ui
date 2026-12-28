///|
/// A pure component can be passed directly as a renderer.
pub type Component[P, I] = (P) -> View[I]

///|
pub(all) struct ButtonProps[I, M] {
  id : I
  label : M
}

///|
pub(all) struct ConfirmationProps[I, M] {
  id : I
  prompt : Prompt[I, M]
  confirm : ButtonProps[I, M]
  cancel : ButtonProps[I, M]
}

///|
pub(all) struct ReadingsProps[I, S, V] {
  id : I
  fields : Array[(S) -> V]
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

///|
pub fn[I, M] ButtonProps::view(
  self : ButtonProps[I, M],
  text : (M) -> String,
  disabled~ : Bool = false,
) -> View[I] {
  button({ id: self.id, label: text(self.label), }, disabled~)
}

///|
pub fn[I, M] ConfirmationProps::view(
  self : ConfirmationProps[I, M],
  text : (M) -> String,
) -> View[I] {
  let prompt : Prompt[I, String] = match self.prompt {
    Message(key) => Message(text(key))
    Live(target) => Live(target)
    TextEntry(target, key) => TextEntry(target, text(key))
  }
  confirmation({
    id: self.id,
    prompt,
    confirm: { id: self.confirm.id, label: text(self.confirm.label), },
    cancel: { id: self.cancel.id, label: text(self.cancel.label), },
  })
}

///|
pub fn[I, S, V] ReadingsProps::view(
  self : ReadingsProps[I, S, V],
  state? : String,
) -> View[I] {
  readings(self, state?)
}

///|
/// The event payload is portable across static rendering and client mounting.
pub struct Action[M, E] {
  label : M
  on_click : E
  binding : String
}

///|
pub fn[M, E] action(
  label : M,
  on_click~ : E,
  key~ : (M) -> String,
) -> Action[M, E] {
  let binding = key(label)
  guard !binding.is_empty() else { abort("Empty action key") }
  for c in binding {
    match c {
      '0'..<='9' | 'a'..<='z' | 'A'..<='Z' | '_' | '-' => ()
      _ => abort("Invalid action key")
    }
  }
  { label, on_click, binding, }
}

///|
pub fn[I, M, E] Action::view(
  self : Action[M, E],
  text : (M) -> String,
) -> View[I] {
  Element(Button, [Type("button"), DataBind(self.binding)], [
    Text(text(self.label)),
  ])
}

///|
/// A projected value is translated only when it changes or the locale changes.
#derive(Eq)
pub(all) enum Reading[M] {
  Status(String, M)
  Label(M)
  Blank
}
