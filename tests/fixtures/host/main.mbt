///|
fn report(value : String) -> Unit = "probe" "report"

///|
fn main {
  let scope = @browser.Scope::new()
  let labels = scope.labels()
  let mut language = "one"
  labels.localized("label", () => language)
  labels.localized("literal", () => language)
  labels.set_text("literal", "one")
  language = "two"
  labels.refresh()
  scope.clear()
  language = "three"
  labels.refresh()
  let source = @signals.signal(0)
  let mut writes = 0
  for i in 1..<101 {
    scope.observe(
      [@components.field("count", n => n)],
      () => Some(source.get()),
      (_, _) => writes += 1,
    )
    source.set(i)
    scope.clear()
    scope.clear()
    source.set(0)
  }
  report("writes=\{writes}")
  scope.on_click("start", () => {
    scope.clear()
    scope.keep(
      @browser.events("/events", text => report(text), () => report("error")),
    )
    scope.keep(@browser.timer(60000, () => report("late")))
    scope.keep(
      @browser.page(persisted => if persisted { report("hide") }, () => {
        report("restore")
      }),
    )
    scope.on_file("upload", () => report(@browser.file("upload").name()))
    scope.on_click("stop", () => scope.clear())
  })
}
