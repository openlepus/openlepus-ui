///|
test "firmware evidence may precede an acknowledgement" {
  let f = @reactive.Follow::new("system")
  let sent = []
  f.command("install", (body, t) => sent.push((body, t)))
  let rows = [("system", Some("1"), "writing"), ("other", Some("1"), "done")]
  let read = fn() { f.related(rows, row => (row.0, row.1)).map(row => row.2) }
  assert_eq(read(), [])
  assert_true(f.ack(sent[0].1, Some("1")))
  assert_false(f.ack(sent[0].1, Some("2")))
  assert_eq(read(), ["writing"])
  rows.clear()
  assert_eq(read(), [])
  rows.push(("system", Some("1"), "failed"))
  assert_eq(read(), ["failed"])
  assert_eq(sent.length(), 1)
}

///|
test "confirmation cannot inherit an activation rollback or another receipt" {
  let f = @reactive.Follow::new("wired")
  let tickets = []
  let send = fn(_body : String, t : Int32) { tickets.push(t) }
  f.command("apply", send)
  assert_true(f.ack(tickets[0], Some("a")))
  let rows = [("wired", Some("a"), "trial"), ("wired", Some("a"), "rollback")]
  assert_eq(f.related(rows, r => (r.0, r.1)).length(), 2)
  f.command("confirm", send)
  assert_false(f.ack(tickets[0], Some("a")))
  assert_true(f.ack(tickets[1], None))
  assert_false(f.ack(tickets[1], Some("a")))
  assert_true(f.related(rows, r => (r.0, r.1)).is_empty())
}
