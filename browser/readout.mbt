///|
fn Scope::readout(self : Scope, id : String) -> (String) -> Unit {
  guard @dom.document().getElementById(id) is Some(container) else {
    return _ => ()
  }
  let value = @signals.signal(by_id(id).text())
  let (_, dispose) = @client.hydrate_with_dispose(
    container,
    @html.live_text(() => value.get()),
  )
  self.on_clear(dispose)
  next => value.set(next)
}
