///|
#derive(Eq)
pub(all) enum Locale {
  En
  Zh
  Ar
}

///|
pub fn locale(tag : String) -> Locale {
  match tag.to_lower().split("-").head() {
    Some("ar") => Ar
    Some("zh") => Zh
    _ => En
  }
}

///|
pub fn Locale::lang(self : Locale) -> String {
  match self {
    En => "en"
    Zh => "zh-CN"
    Ar => "ar"
  }
}

///|
pub fn Locale::dir(self : Locale) -> String {
  if self == Ar {
    "rtl"
  } else {
    "ltr"
  }
}

///|
pub(all) enum Message {
  Overview
  Online
  Speed
  Host
  Refresh
  Compact
  Comfortable
  StackPanels
  Palette
  Controls
  Available
  Disabled
  Missing
  History
  Live
  Writing(Int32)
  Failed
}

///|
pub fn Locale::text(self : Locale, key : Message) -> String {
  let words = match key {
    Overview =>
      (
        "Network overview", "网络概览", "نظرة عامة على الشبكة",
      )
    Online => ("Online", "在线", "متصل")
    Speed => ("Download", "下载速率", "سرعة التنزيل")
    Host => ("Device name", "设备名称", "اسم الجهاز")
    Refresh => ("Refresh", "刷新", "تحديث")
    StackPanels => ("Stack panels", "纵向排列", "ترتيب عمودي")
    Palette => ("Color tokens", "颜色令牌", "ألوان الواجهة")
    Controls =>
      ("Control states", "控件状态", "حالات عناصر التحكم")
    Available => ("Enabled", "可用", "مفعّل")
    Disabled => ("Disabled", "禁用", "معطّل")
    Compact => ("Compact", "紧凑", "مضغوط")
    Comfortable => ("Comfortable", "宽松", "مريح")
    Missing => ("Unavailable", "不可用", "غير متاح")
    History => ("History", "历史", "السجل")
    Live => ("Live", "实时", "مباشر")
    Writing(n) =>
      (
        "Writing \{n}%",
        "写入中 \{n}%",
        "جارٍ الكتابة \{self.number(n)}٪",
      )
    Failed => ("Failed", "失败", "فشل")
  }
  match self {
    En => words.0
    Zh => words.1
    Ar => words.2
  }
}

///|
pub fn Locale::number(self : Locale, n : Int32) -> String {
  if self != Ar {
    return n.to_string()
  }
  let out = StringBuilder()
  for c in n.to_string() {
    if c >= '0' && c <= '9' {
      out.write_char((c.to_int() + 1584).unsafe_to_char())
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}
