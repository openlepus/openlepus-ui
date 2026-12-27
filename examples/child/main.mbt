///|
fn main {
  let scope = @browser.Scope::new()
  let data = @browser.buffer(1)
  data.set_byte(0, 255)
  @browser.request("POST", "/echo").binary(data, 5000, 1, (status, result) => {
    if status == 200 && result.size() == 1 && result.byte(0) == 255 {
      @browser.request("GET", "/oversize").binary(data, 5000, 1, (code, extra) => {
        if code == 200 && extra.size() == 0 {
          scope.clear()
          @browser.by_id("dhcp-status").set_text(@browser.language())
        }
      })
      |> r => { scope.keep(r) }
    }
  })
  |> r => { scope.keep(r) }
}
