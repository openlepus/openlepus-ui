///|
test "offline resolution" {
  assert_eq(@i18n.locale("ar-EG").dir(), "rtl")
  assert_eq(@i18n.locale("AR").number(128), "١٢٨")
  assert_eq(@i18n.locale("zh-Hans").text(Online), "在线")
  assert_eq(@i18n.locale("und").text(Online), "Online")
}
