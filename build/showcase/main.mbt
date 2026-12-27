///|
fn main {
  let css = @design.stylesheet(optimize=true) catch {
    _ => abort("style compilation failed")
  }
  for tag in ["en", "zh-CN", "ar"] {
    println(@components.page(@i18n.locale(tag), css))
  }
}
