///|
test "field projection skips unrelated updates and replays after a gap" {
  let writes : Array[(String, Int32?)] = []
  let fields : Array[@components.Field[String, (Int32, Int32?), Int32?]] = [
    @components.field("rate", r => Some(r.0)),
    @components.field("state", r => r.1),
  ]
  let paint = @components.bindings(fields, (id, v) => writes.push((id, v)))
  paint(Some((1, None)))
  paint(Some((2, None)))
  paint(Some((2, None)))
  paint(None)
  paint(Some((2, None)))
  assert_eq(writes, [
    ("rate", Some(1)),
    ("state", None),
    ("rate", Some(2)),
    ("rate", Some(2)),
    ("state", None),
  ])
}

///|
test "independent mounts never share comparison state" {
  let fields : Array[@components.Field[Int32, Int32, Int32]] = [
    @components.field(1, n => n),
  ]
  let seen = []
  for _ in 0..<2 {
    let paint = @components.bindings(fields, (_, n) => seen.push(n))
    paint(Some(4))
    paint(Some(4))
  }
  assert_eq(seen, [4, 4])
}

///|
test "bounded drafts retain the prefix and reject stale indices" {
  let dom = []
  let changes = []
  let create = fn(i : Int32) { dom.push(-i) }
  let rows : @components.Rows[Int32] = @components.rows(
    3,
    read=i => dom[i],
    write=(i, v) => {
      changes.push(i)
      dom[i] = v
    },
    trim=n => {
      while dom.length() > n {
        ignore(dom.pop())
      }
    },
  )
  rows.load([1, 2, 3, 4], create~)
  assert_eq(rows.draft(), [1, 2, 3])
  assert_true(rows.full())
  assert_eq(rows.add(create), None)
  changes.clear()
  dom[0] = 42
  assert_false(rows.remove(-1))
  assert_false(rows.remove(3))
  assert_true(rows.remove(1))
  assert_eq(changes, [1])
  assert_eq(rows.draft(), [42, 3])
  changes.clear()
  assert_true(rows.remove(1))
  assert_eq(changes, [])
  assert_eq(rows.add(create), Some(1))
  rows.load([], create~)
  assert_eq(rows.length(), 0)
  assert_eq(dom, [])
}

///|
test "static slots and live writes share a single field identity" {
  let value : @components.Field[String, String, String] = @components.field(
    "rate",
    s => s,
    tag=Strong,
    attrs=[Id("other"), Dir("ltr")],
  )
  let note : @components.Field[String, String, String] = @components.field(
    "note",
    s => s,
  )
  assert_eq(
    @html.render([value.node(placeholder="<"), note.node()]),
    "<strong id=\"rate\" dir=\"ltr\">&lt;</strong><span id=\"note\"></span>",
  )
  let writes = []
  let paint = @components.bindings([value, note], (id, _) => writes.push(id))
  paint(Some("sample"))
  assert_eq(writes, ["rate", "note"])
}
