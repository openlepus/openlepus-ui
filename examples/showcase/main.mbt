///|
fn main {
  for optimize in [true, false] {
    for tag in ["en", "zh-CN", "ar"] {
      let usage = @html.Usage::new(compact=optimize)
      println(
        @components.page(@i18n.locale(tag), usage, refs => {
          @design.stylesheet(refs, optimize~) catch {
            _ => abort("style compilation failed")
          }
        }),
      )
    }
  }
}
