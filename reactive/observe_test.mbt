///|
test "a repeated selection still rejects the first completion" {
  let q = @reactive.Query::new()
  let cancelled = Ref(0)
  let a = q.begin(() => cancelled.val += 1)
  let b = q.begin(() => cancelled.val += 1)
  let again = q.begin(() => cancelled.val += 1)
  assert_false(q.finish(a))
  assert_false(q.finish(b))
  assert_true(q.finish(again))
  assert_false(q.finish(again))
  q.cancel()
  assert_eq(cancelled.val, 2)
}

///|
test "dispose invalidates before abort" {
  let q = @reactive.Query::new()
  let id = Ref(0)
  let accepted = Ref(true)
  id.val = q.begin(() => accepted.val = q.finish(id.val))
  q.cancel()
  assert_false(accepted.val)
}

///|
test "pinned history keeps advancing the bounded live window" {
  let q = @reactive.Query::new()
  let history = q.begin(() => ())
  let live : Array[Int32] = []
  let mut pinned : Int32? = None
  for tick in 0..<200 {
    live.push(tick)
    if live.length() > 60 {
      ignore(live.remove(0))
    }
    if tick == 8 && q.finish(history) {
      pinned = Some(tick)
    }
  }
  assert_eq(pinned, Some(8))
  assert_eq(live.length(), 60)
  assert_eq(live[0], 140)
  assert_eq(live[59], 199)
}

///|
test "a synchronous replacement from abort owns its ticket and cancellation" {
  let q = @reactive.Query::new()
  let stopped = []
  let inner = Ref(0)
  ignore(q.begin(() => inner.val = q.begin(() => stopped.push("inner"))))
  let outer = q.begin(() => stopped.push("outer"))
  assert_true(inner.val > outer)
  assert_false(q.finish(outer))
  assert_eq(stopped, ["outer"])
  q.cancel()
  assert_eq(stopped, ["outer", "inner"])
  assert_false(q.finish(inner.val))
}
