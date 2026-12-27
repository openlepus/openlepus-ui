///|
fn report(value : String) -> Unit = "probe" "report"

///|
fn main {
  let scope = @browser.Scope::new()
  let source = @signals.signal(0)
  let mut writes = 0
  for i in 1..<101 {
    scope.on_clear(
      @components.observe(
        [@components.field("count", n => n)],
        () => Some(source.get()),
        (_, _) => writes += 1,
      ),
    )
    source.set(i)
    scope.clear()
    scope.clear()
    source.set(0)
  }
  report("writes=\{writes}")
  scope.keep(
    @browser.by_id("start").listen("click", _ => {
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
    }),
  )
  ignore(@browser.by_id("stop").listen("click", _ => scope.clear()))
}
