///|
pub(all) enum MotionPreference {
  Reduce
  NoPreference
}

///|
pub(all) enum SchemePreference {
  Light
  Dark
}

///|
pub type Stylesheet = Array[SheetRule]

///|
pub(all) enum SheetRule {
  Global(Selector, Style)
  Group(Array[Selector], Style)
  Include(Style)
  Media(Query, Stylesheet)
}

///|
fn Query::condition(self : Query, path : String) -> String raise Invalid {
  match self {
    MaxWidth(limit) => {
      if limit is Percent(_) {
        raise Invalid(path + ": percentage media width")
      }
      "max-width:" + limit.css(path, length_only=true)
    }
    PrefersReducedMotion(Reduce) => "prefers-reduced-motion:reduce"
    PrefersReducedMotion(NoPreference) => "prefers-reduced-motion:no-preference"
    PrefersColorScheme(Light) => "prefers-color-scheme:light"
    PrefersColorScheme(Dark) => "prefers-color-scheme:dark"
  }
}

///|
fn Context::sheet(
  self : Context,
  out : StringBuilder,
  rules : Stylesheet,
  owner : String,
  included : Array[String],
  nested~ : Bool = false,
) -> Unit raise Invalid {
  for i, rule in rules {
    let path = "\{owner}[\{i}]"
    let sc : SelectorContext = { ctx: self, path, inside_has: false, }
    match rule {
      Global(s, style) =>
        render(self, out, path, [sc.resolve(s, terminal=true)], style)
      Group(ss, style) => {
        guard !ss.is_empty() else {
          raise Invalid(path + ": empty selector group")
        }
        render(
          self,
          out,
          path,
          ss.map(s => sc.resolve(s, terminal=true)),
          style,
        )
      }
      Include(style) => {
        guard !nested else {
          raise Invalid(path + ": Include must be at the top level")
        }
        let name = self.ref_name(style, path)
        guard !included.contains(name) else {
          raise Invalid(path + ": duplicate Include " + name)
        }
        included.push(name)
        render(self, out, path, [name], style)
      }
      Media(query, children) => {
        out.write_string("@media(" + query.condition(path) + "){")
        self.sheet(out, children, path, included, nested=true)
        out.write_string("}")
      }
    }
  }
}
