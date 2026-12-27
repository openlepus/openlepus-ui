///|
test "diagnose original property name" {
  try @css.compile([("card", "a", [Height(Px(-1))])]) catch {
    @css.Invalid(msg) => assert_true(msg.contains("height range"))
    e => raise e
  } noraise {
    _ => fail("negative")
  }
}
