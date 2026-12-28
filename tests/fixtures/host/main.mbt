///|
#module("fixture")
extern "js" fn report(value : String) -> Unit = "report"

///|
fn main {
  on_finish(() => @coverage.end())
  let scope = @browser.Scope::new()
  check_mount(scope)
  @browser.remove_form("submit")
  @browser.remove_form("submit")
  @browser.activate("done")
  @browser.activate("done")
  @browser.status("#state", "ok", "Saved")
  guard @browser.reveal_link("#details") == "http://localhost/details" else {
    abort("Unexpected details URL")
  }
  let table = @browser.by_id("report")
  table.table([["old"], ["stale"]])
  table.table([["<router>", "192.0.2.1"]])
  table.table_labels("الأجهزة", ["名称", "地址"])
  let labels = scope.labels()
  let fields = ["label", "missing"].map(id => {
    @components.field(id, (s : String) => s)
  })
  labels.fields(fields, id => id)
  labels.fields(fields, id => id)
  labels.set_text("missing", "optional")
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

///|
fn check_mount(scope : @browser.Scope) -> Unit {
  let busy = @signals.signal(false)
  let ping = @components.action("ping", on_click=1, key=x => x)
  let list = @browser.by_id("items")
  let button = @browser.select("[data-bind=ping]")
  let fields : @components.ReadingsProps[
    String,
    Bool,
    @components.Reading[String],
  ] = {
    id: "metrics",
    fields: [flag => if flag { Label("busy") } else { Blank }],
  }
  let mut calls = 0
  for cycle in 1..<101 {
    let mut prefix = "en"
    let mount = scope.mount(identify=(id : String) => id, text=(key : String) => {
      prefix + key
    })
    mount.action(ping, n => calls += n, disabled=() => busy.get())
    mount.readings(fields, source=() => Some(busy.get()))
    let editor = mount.editor(
      @components.editor("items", ["name"], remove="remove", add="add"),
      label=(key, i) => prefix + key + i.to_string(),
    )
    editor.bind(on_add=() => editor.append(0), on_remove=_ => editor.trim(0))
    click(list.next().next())
    let input = editor.input(0, "name")
    input.set_value("draft")
    click(button)
    busy.set(true)
    click(button)
    prefix = "ar"
    mount.labels.refresh()
    guard calls == cycle &&
      input.value() == "draft" &&
      input.attr("aria-label") == "arname0" &&
      @browser.by_id("metrics").text() == "arbusy" else {
      abort("Stale mount")
    }
    click(list.child(0).find("button"))
    scope.clear()
    busy.set(false)
    click(list.next().next())
    guard list.length() == 0 && button.has_attr("disabled") else {
      abort("Retained bindings")
    }
  }
}

///|
#module("fixture")
extern "js" fn click(node : @browser.Node) -> Unit = "click"

///|
/// Include callbacks that ran after startup.
#module("fixture")
extern "js" fn on_finish(flush : () -> Unit) -> Unit = "on_finish"
