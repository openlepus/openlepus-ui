///|
pub fn escape(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
pub(all) enum Role {
  Page
  Comfortable
  Compact
  Row
  Metric
  Status
  Input
  Button
}

///|
pub fn Role::text(self : Role) -> String {
  match self {
    Page => "p"
    Comfortable => "a"
    Compact => "b"
    Row => "r"
    Metric => "m"
    Status => "s"
    Input => "i"
    Button => "j"
  }
}
