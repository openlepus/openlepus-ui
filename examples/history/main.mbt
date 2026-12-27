///|
fn main {
  let graph = @browser.by_id("graph")
  let plot = if graph.matches("svg") { graph } else { graph.find("svg") }
  let point = plot.find("circle")
  let label = @browser.by_id("selected")
  let pending = @browser.Scope::new()
  let listeners = @browser.Scope::new()
  label.set_text(@browser.load_local("range", "ready"))
  listeners.keep(
    plot.listen("pointerdown", event => {
      event.prevent()
      let x = event.svg_x(plot)
      plot.set_attr("data-x", x.to_string())
      if point.exists() {
        point.set_attr("cx", x.to_string())
      }
    }),
  )
  listeners.keep(
    @browser.by_id("query").listen("click", event => {
      event.prevent()
      pending.clear()
      let range = @browser.by_id("range").value()
      ignore(@browser.save_local("range", range))
      let req = @browser.request("GET", "/history?q=" + @browser.encode(range))
      pending.keep(
        req.send("", 3000, 64, (_, text, ok) => {
          pending.keep(
            @browser.frame(_ => label.set_text(if ok { text } else { "failed" })),
          )
        }),
      )
    }),
  )
  ignore(
    @browser.by_id("dispose").listen("click", event => {
      event.prevent()
      pending.clear()
      listeners.clear()
    }),
  )
}
