///|
pub fn escape(text : String) -> String {
  text
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old=">", new="&gt;")
  .replace_all(old="\"", new="&quot;")
}

///|
#derive(Eq, Hash)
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
/// Each page owns one naming table. Insert dynamic roots before compiling.
struct Usage {
  names : Map[Role, String]
  compact : Bool
}

///|
pub fn Usage::new(compact~ : Bool = true) -> Usage {
  { names: {}, compact, }
}

///|
pub fn Usage::register(self : Usage, role : Role) -> String {
  if self.names.get(role) is Some(name) {
    return name
  }
  let name = if self.compact {
    "u" + self.names.length().to_string()
  } else {
    match role {
      Page => "page"
      Comfortable => "comfortable"
      Compact => "compact"
      Row => "row"
      Metric => "metric"
      Status => "status"
      Input => "input"
      Button => "button"
    }
  }
  self.names[role] = name
  name
}

///|
pub fn Usage::lookup(self : Usage, role : Role) -> String? {
  self.names.get(role)
}
