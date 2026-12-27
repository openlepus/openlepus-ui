///|
fn main {
  let scope = @browser.Scope::new()
  let status = @browser.by_id("dhcp-status")
  let flow = @browser.by_id("wan-flow")
  let feed = @browser.request("GET", "/events")
  feed.header("Accept", "text/event-stream")
  let mut data = ""
  scope.keep(
    feed.stream(
      "",
      0,
      res => {
        res.status() == 200 &&
        res.header("content-type").has_prefix("text/event-stream")
      },
      chunk => {
        if data.length() + chunk.length() > 65536 {
          data = ""
        }
        data = data + chunk
        flow.set_text(chunk)
      },
      (_, ok) => if ok { flow.set_text(data) },
    ),
  )
  let list = @browser.by_id("reservation-list")
  scope.keep(
    @browser.on("add-reservation", "click", true, () => {
      let row = @browser.by_id("reservation-row").clone_template()
      row.set_attr("data-row", "")
      list.append(row)
      row.find("input").focus()
    }),
  )
  scope.keep(
    list.listen("click", event => {
      let button = event.target().closest("button")
      if button.exists() {
        event.prevent()
        button.closest("[data-row]").remove()
      }
    }),
  )
  if @browser.has("dispose") {
    scope.keep(
      @browser.on("apply", "click", true, () => {
        let command = @browser.request("POST", "/apply")
        command.header("Content-Type", "text/plain")
        scope.keep(
          command.send(list.find("input").value(), 3000, 256, (res, text, ok) => {
            status.set_text(
              if ok {
                res.header("x-id") + text
              } else {
                "failed"
              },
            )
          }),
        )
      }),
    )
    scope.keep(
      @browser.on("start", "click", true, () => {
        scope.keep(
          @browser.load("extra", 3000, ok => {
            if !ok {
              status.set_text("failed")
            }
          }),
        )
      }),
    )
    scope.keep(
      @browser.on("send", "click", true, () => {
        let file = @browser.file("file")
        if file.size() > 0 {
          scope.keep(
            @browser.request("POST", "/upload").upload(
              file,
              3000,
              (_, _) => status.set_text("sending"),
              (res, text, complete) => {
                if complete && res.status() == 200 {
                  status.set_text(text)
                }
              },
            ),
          )
        }
      }),
    )
    ignore(@browser.on("dispose", "click", true, () => scope.clear()))
  }
}
