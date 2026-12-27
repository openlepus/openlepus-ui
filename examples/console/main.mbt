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
    @browser.by_id("add-reservation").listen("click", event => {
      event.prevent()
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
  if @browser.by_id("dispose").exists() {
    scope.keep(
      @browser.by_id("language").listen("click", _ => {
        status.set_text("مرحبا")
        status.set_attr("aria-valuetext", "42")
        status.remove_attr("aria-label")
        if !@browser.swap_language("ar", "rtl") {
          @browser.set_language("ar", "rtl")
        }
      }),
    )
    scope.keep(list.listen("keydown", event => status.set_text(event.key())))
    scope.keep(
      @browser.by_id("apply").listen("click", event => {
        event.prevent()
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
      @browser.by_id("start").listen("click", event => {
        event.prevent()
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
      @browser.by_id("send").listen("click", event => {
        event.prevent()
        let file = @browser.by_id("file").file()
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
    ignore(
      @browser.by_id("dispose").listen("click", event => {
        event.prevent()
        scope.clear()
      }),
    )
  }
}
