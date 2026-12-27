///|
test "observe invalidates a gap, skips unchanged fields and detaches" {
  let source : @signals.Signal[(Int32, Int32)?] = @signals.signal(None)
  let writes = []
  let stop = @components.observe(
    [@components.field("first", (p : (Int32, Int32)) => p.0)],
    () => source.get(),
    (k, v) => writes.push((k, v)),
  )
  source.set(Some((1, 2)))
  source.set(Some((1, 3)))
  source.set(None)
  source.set(Some((1, 3)))
  stop()
  source.set(Some((2, 3)))
  assert_eq(writes, [("first", 1), ("first", 1)])
}

///|
test "a missing snapshot can explicitly render an absent value" {
  let source : @signals.Signal[Int32??] = @signals.signal(Some(Some(4)))
  let writes = []
  let stop = @components.observe(
    [@components.field("value", v => v)],
    () => source.get(),
    (_, v) => writes.push(v),
    fallback=None,
  )
  defer stop()
  source.set(None)
  source.set(Some(None))
  source.set(Some(Some(4)))
  assert_eq(writes, [Some(4), None, Some(4)])
}

///|
test "publish one length after the draft is ready and detach on cleanup" {
  let data = []
  let rows = @components.rows(
    3,
    trim=n => {
      while data.length() > n {
        ignore(data.pop())
      }
    },
    read=i => data[i],
    write=(i, x) => data[i] = x,
  )
  let sizes = []
  let stop = @signals.watch_immediate(() => rows.length(), (n, _) => {
    sizes.push((n, rows.draft()))
  })
  rows.load([1, 2], create=_ => data.push(0))
  rows.load([3, 4], create=_ => data.push(0))
  ignore(rows.remove(0))
  stop()
  ignore(rows.add(_ => data.push(5)))
  assert_eq(sizes, [(0, []), (2, [1, 2]), (1, [4])])
}
