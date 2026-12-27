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
