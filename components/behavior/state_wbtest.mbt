///|
test "cancel drag retains selection" {
  let p : Picker[String] = { name: "original", dragging: false, }
  let active = p.next(Drag(true))
  assert_true(active.dragging)
  assert_eq(active.next(Drag(false)).name, "original")
  let replaced = active.next(Choose("new"))
  assert_false(replaced.dragging)
  assert_eq(replaced.name, "new")
}

///|
test "bounded row operations focus next or add" {
  for n = 0; n <= 32; n = n + 1 {
    match edit(n, 32, None) {
      Some(e) => {
        assert_eq(e.length, n + 1)
        assert_eq(e.focus, n)
        assert_true(e.length <= 32)
      }
      None => assert_eq(n, 32)
    }
    for i = -1; i <= n; i = i + 1 {
      match edit(n, 32, Some(i)) {
        Some(e) => {
          assert_eq(e.length, n - 1)
          assert_eq(e.focus, i)
          assert_true(i >= 0 && i <= e.length)
        }
        None => assert_true(i < 0 || i >= n)
      }
    }
  }
}
