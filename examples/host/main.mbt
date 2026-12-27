///|
fn report(value : String) -> Unit = "probe" "report"

///|
fn main {
  let scope = @browser.Scope::new()
  scope.keep(
    @browser.on("start", "click", true, () => {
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
  ignore(@browser.on("stop", "click", true, () => scope.clear()))
}
