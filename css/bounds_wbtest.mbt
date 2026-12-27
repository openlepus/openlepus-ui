///|
test "Webref padding bounds and keyword spelling" {
  assert_false(padding_count(0))
  assert_true(padding_count(1))
  assert_true(padding_count(4))
  assert_false(padding_count(5))
  assert_false(padding_number(-1))
  assert_true(padding_number(0))
  assert_eq(FlexDirectionValue::RowReverse.css(), "row-reverse")
}
