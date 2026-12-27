///|
fn report(value : String) -> Unit = "probe" "report"

///|
fn main {
  let scope = @browser.Scope::new()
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
