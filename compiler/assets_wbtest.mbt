///|
test "field selection is scoped and rejects ambiguous providers" {
  let requested = Map([(("a", "same"), false), (("b", "same"), false)])
  let input = "// @field same\nkeep\n// @field unused\ndrop\n"
  assert_eq(select_fields(input, "a", requested), "keep\n")
  assert_eq(requested.get(("b", "same")), Some(false))
  let rejected = try {
    ignore(select_fields(input, "a", requested))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "asset cache keys change with final bytes" {
  assert_true(fingerprint(b"abc") != fingerprint(b"abd"))
  assert_eq(fingerprint(b"abc"), "e71fa2190541574b")
}

///|
test "binding names preserve acronym runs" {
  assert_eq(binding_name("PoolEmpty"), "pool-empty")
  assert_eq(binding_name("AAAA"), "aaaa")
  assert_true((Some(binding_name("bad name")) catch { _ => None }) is None)
}
