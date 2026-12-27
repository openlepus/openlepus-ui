///|
test "language changes reformat evidence without resubmission" {
  let f = @reactive.Follow::new("firmware")
  let sent = []
  f.command("install", (_, ticket) => sent.push(ticket))
  let rows : Array[(String, String?, @i18n.Message)] = [
    ("firmware", Some("op"), Writing(42)),
  ]
  assert_true(f.ack(sent[0], Some("op")))
  let display = fn(locale : @i18n.Locale) {
    f.related(rows, r => (r.0, r.1)).map(row => locale.text(row.2))
  }
  assert_eq(display(En), ["Writing 42%"])
  assert_eq(display(Ar), ["جارٍ الكتابة ٤٢٪"])
  rows.push(("firmware", Some("op"), Failed))
  assert_eq(display(Zh), ["写入中 42%", "失败"])
  assert_eq(sent.length(), 1)
}
