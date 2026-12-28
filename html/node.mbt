///|
/// Element and attribute names form a closed vocabulary. Only Text and
/// attribute values carry data. There is no unescaped markup constructor.
pub(all) enum Node[I] {
  Text(String)
  LiveText(String)
  Sheet(@css.Stylesheet)
  Element(Tag, Array[Attribute[I]], Array[Node[I]])
  Void(VoidTag, Array[Attribute[I]])
}

///|
pub(all) enum Tag {
  Html
  Head
  Title
  Progress
  Script
  Template
  Table
  Thead
  Tbody
  Tr
  Th
  Td
  Details
  Summary
  Ul
  Li
  Form
  Select
  Option
  A
  Body
  Nav
  Article
  Aside
  B
  Small
  Header
  Bdi
  Main
  Div
  Span
  Label
  Button
  H1
  H2
  H3
  P
  Pre
  Section
  Strong
  Dl
  Dt
  Dd
  I
  Dialog
  Svg
  Use
  Defs
  LinearGradient
  Stop
  Path
  Circle
}

///|
fn Tag::name(self : Tag) -> String {
  match self {
    Html => "html"
    Head => "head"
    Title => "title"
    Form => "form"
    Select => "select"
    Option => "option"
    Progress => "progress"
    Script => "script"
    Template => "template"
    Table => "table"
    Thead => "thead"
    Tbody => "tbody"
    Tr => "tr"
    Th => "th"
    Td => "td"
    Details => "details"
    Summary => "summary"
    Ul => "ul"
    Li => "li"
    A => "a"
    Body => "body"
    Nav => "nav"
    Article => "article"
    Aside => "aside"
    B => "b"
    Small => "small"
    Bdi => "bdi"
    Header => "header"
    Main => "main"
    Div => "div"
    Span => "span"
    Label => "label"
    Button => "button"
    H1 => "h1"
    H2 => "h2"
    H3 => "h3"
    P => "p"
    Pre => "pre"
    Section => "section"
    Strong => "strong"
    Dl => "dl"
    Dt => "dt"
    Dd => "dd"
    I => "i"
    Dialog => "dialog"
    Svg => "svg"
    Use => "use"
    Defs => "defs"
    LinearGradient => "linearGradient"
    Stop => "stop"
    Path => "path"
    Circle => "circle"
  }
}

///|
pub(all) enum VoidTag {
  Input
  Meta
  Link
  Img
}

///|
fn VoidTag::name(self : VoidTag) -> String {
  match self {
    Input => "input"
    Meta => "meta"
    Link => "link"
    Img => "img"
  }
}

///|
pub(all) enum Attribute[I] {
  Inputmode(String)
  Maxlength(String)
  Placeholder(String)
  Colspan(String)
  DataBind(String)
  For(I)
  DataPort(String)
  Id(I)
  Class(String)
  Inline(@css.Style)
  Lang(String)
  Dir(String)
  Charset(String)
  Name(String)
  Value(String)
  Content(String)
  Rel(String)
  Method(String)
  Action(String)
  Href(String)
  Type(String)
  Src(String)
  Alt(String)
  Width(String)
  Height(String)
  Title(String)
  Role(String)
  AriaLive(String)
  AriaLabel(String)
  AriaLabelledby(Array[I])
  AriaValuetext(String)
  Commandfor(I)
  Command(String)
  Popovertarget(I)
  ViewBox(String)
  PreserveAspectRatio(String)
  Fill(String)
  Stroke(String)
  StrokeWidth(String)
  StrokeDasharray(String)
  StrokeLinejoin(String)
  StrokeLinecap(String)
  VectorEffect(String)
  Offset(String)
  StopColor(String)
  StopOpacity(String)
  DataState(String)
  DataRange(Int32)
  DataPoints(Int32)
  AriaValuemin(Int32)
  AriaValuemax(Int32)
  AriaValuenow(Int32)
  Tabindex(Int32)
  Cx(Int32)
  Cy(Int32)
  R(Int32)
  PathData(String)
  PathLength(Int32)
  X1(Int32)
  Y1(Int32)
  X2(Int32)
  Y2(Int32)
  AriaHidden(Bool)
  AriaControls(I)
  AriaExpanded(Bool)
  AriaPressed(Bool)
  Inert
  Checked
  Required
  Hidden
  Disabled
  Popover
}

///|
fn escape_html(out : StringBuilder, value : String) -> Unit {
  out.write_string(escape(value).replace_all(old="'", new="&#39;"))
}

///|
fn[I] Attribute::write(
  self : Attribute[I],
  out : StringBuilder,
  identify : (I) -> String,
) -> Unit {
  let (name, value) = match self {
    Inputmode(v) => ("inputmode", v)
    Maxlength(v) => ("maxlength", v)
    Placeholder(v) => ("placeholder", v)
    Colspan(v) => ("colspan", v)
    DataBind(v) => ("data-bind", v)
    For(v) => ("for", identify(v))
    DataPort(v) => ("data-port", v)
    Id(v) => ("id", identify(v))
    Class(v) => ("class", v)
    Inline(_) => abort("unresolved inline style")
    Lang(v) => ("lang", v)
    Dir(v) => ("dir", v)
    Charset(v) => ("charset", v)
    Name(v) => ("name", v)
    Value(v) => ("value", v)
    Content(v) => ("content", v)
    Rel(v) => ("rel", v)
    Method(v) => ("method", v)
    Action(v) => ("action", v)
    Href(v) => ("href", v)
    Type(v) => ("type", v)
    Src(v) => ("src", v)
    Alt(v) => ("alt", v)
    Width(v) => ("width", v)
    Height(v) => ("height", v)
    Title(v) => ("title", v)
    Role(v) => ("role", v)
    AriaLive(v) => ("aria-live", v)
    AriaLabel(v) => ("aria-label", v)
    AriaLabelledby(ids) => ("aria-labelledby", ids.map(identify).join(" "))
    AriaValuetext(v) => ("aria-valuetext", v)
    Commandfor(v) => ("commandfor", identify(v))
    Command(v) => ("command", v)
    Popovertarget(v) => ("popovertarget", identify(v))
    ViewBox(v) => ("viewBox", v)
    PreserveAspectRatio(v) => ("preserveAspectRatio", v)
    Fill(v) => ("fill", v)
    Stroke(v) => ("stroke", v)
    StrokeWidth(v) => ("stroke-width", v)
    StrokeDasharray(v) => ("stroke-dasharray", v)
    StrokeLinejoin(v) => ("stroke-linejoin", v)
    StrokeLinecap(v) => ("stroke-linecap", v)
    VectorEffect(v) => ("vector-effect", v)
    Offset(v) => ("offset", v)
    StopColor(v) => ("stop-color", v)
    StopOpacity(v) => ("stop-opacity", v)
    DataState(v) => ("data-state", v)
    DataRange(v) => ("data-range", v.to_string())
    DataPoints(v) => ("data-points", v.to_string())
    AriaValuemin(v) => ("aria-valuemin", v.to_string())
    AriaValuemax(v) => ("aria-valuemax", v.to_string())
    AriaValuenow(v) => ("aria-valuenow", v.to_string())
    Tabindex(v) => ("tabindex", v.to_string())
    Cx(v) => ("cx", v.to_string())
    Cy(v) => ("cy", v.to_string())
    R(v) => ("r", v.to_string())
    PathData(v) => ("d", v)
    PathLength(v) => ("pathLength", v.to_string())
    X1(v) => ("x1", v.to_string())
    Y1(v) => ("y1", v.to_string())
    X2(v) => ("x2", v.to_string())
    Y2(v) => ("y2", v.to_string())
    AriaHidden(v) => ("aria-hidden", v.to_string())
    AriaControls(v) => ("aria-controls", identify(v))
    AriaExpanded(v) => ("aria-expanded", v.to_string())
    AriaPressed(v) => ("aria-pressed", v.to_string())
    Checked => return out.write_string(" checked")
    Inert => return out.write_string(" inert")
    Required => return out.write_string(" required")
    Hidden => return out.write_string(" hidden")
    Disabled => return out.write_string(" disabled")
    Popover => return out.write_string(" popover")
  }
  out.write_char(' ')
  out.write_string(name)
  out.write_string("=\"")
  escape_html(out, value)
  out.write_char('"')
}

///|
// Only presentation attributes can be localized. URLs, input values and
// capability selection are never supplied by a language switch.
fn[I] Attribute::localized(self : Attribute[I]) -> (String, String)? {
  match self {
    AriaLabel(v) => Some(("aria-label", v))
    AriaValuetext(v) => Some(("aria-valuetext", v))
    Title(v) => Some(("title", v))
    Content(v) => Some(("content", v))
    _ => None
  }
}

///|
fn alternate_text(out : StringBuilder, key : String, value : String) -> Unit {
  out.write_string(" data-l-" + key + "=\"")
  escape_html(out, value)
  out.write_char('"')
}

///|
/// Emit the other locale beside the node that owns it. Firmware pages
/// omit the alternate tree and keep their existing byte budget.
pub fn[I] Node::write(
  self : Node[I],
  out : StringBuilder,
  identify~ : (I) -> String,
  colors~ : Array[(String, @css.ColorVar)] = [],
  alternate~ : Node[I]? = None,
) -> Unit {
  self.write_tree(out, identify~, colors~, alternate~)
}

///|
fn[I] Node::write_tree(
  self : Node[I],
  out : StringBuilder,
  identify~ : (I) -> String,
  colors~ : Array[(String, @css.ColorVar)] = [],
  alternate~ : Node[I]? = None,
  registry? : StyleRegistry,
) -> Unit {
  let (name, attrs) = match self {
    Sheet(sheet) => {
      let css = try {
        match registry {
          Some(styles) => styles.compile(sheet, colors~)
          None => @css.compile([], sheet~, colors~, optimize=true)
        }
      } catch {
        err => abort(err.to_string())
      }
      if css.to_lower().contains("</style") {
        abort("Unsafe stylesheet")
      }
      out.write_string("<style>")
      out.write_string(css)
      return out.write_string("</style>")
    }
    LiveText(s) => {
      let node : @v.Node[Unit, String] = live_text(() => s)
      return out.write_string(@render.render_to_string_with_hydration(node))
    }
    Text(s) => return escape_html(out, s)
    Element(tag, attrs, _) => (tag.name(), attrs)
    Void(tag, attrs) => (tag.name(), attrs)
  }
  out.write_char('<')
  out.write_string(name)
  // A layout mismatch is a page generation error. Never bind a
  // translation to an unrelated node by position.
  match (self, alternate) {
    (_, None) => ()
    (Element(a, x, children), Some(Element(b, y, siblings))) if a.name() ==
      b.name() &&
      x.length() == y.length() &&
      children.length() == siblings.length() => ()
    (Void(a, x), Some(Void(b, y))) if a.name() == b.name() &&
      x.length() == y.length() => ()
    _ => abort("locales have different layouts")
  }
  let other_children = match alternate {
    Some(Element(_, other, _)) | Some(Void(_, other)) => {
      for i, attr in attrs {
        if attr.localized() is Some((key, value)) &&
          other[i].localized() is Some((name, translation)) &&
          key == name &&
          translation != value {
          alternate_text(out, key, translation)
        }
      }
      match alternate {
        Some(Element(_, _, items)) => items
        _ => []
      }
    }
    _ => []
  }
  if self is Element(_, _, children) && alternate is Some(_) {
    for i, child in children {
      if child is LiveText(s) {
        guard other_children[i] is LiveText(other) && s == other else {
          abort("live fields require a locale-independent placeholder")
        }
      } else if other_children[i] is LiveText(_) {
        abort("locales have different live fields")
      }
      if (child is Text(_)) != (other_children[i] is Text(_)) {
        abort("locales have different text nodes")
      }
      if child is Text(value) &&
        other_children[i] is Text(translation) &&
        value != translation {
        alternate_text(out, i.to_string(), translation)
      }
    }
  }
  for attr in attrs {
    attr.write(out, identify)
  }
  out.write_char('>')
  if self is Element(_, _, children) {
    for i, child in children {
      child.write_tree(
        out,
        identify~,
        colors~,
        registry?,
        alternate=if alternate is None { None } else { Some(other_children[i]) },
      )
    }
    out.write_string("</")
    out.write_string(name)
    out.write_char('>')
  }
}

///|
/// A build owns the class namespace. Reuse style objects by identity so
/// selector references survive lowering. CSS merges adjacent equal bodies.
pub(all) struct StyleRegistry {
  optimize : Bool
  entries : Array[(String, String, @css.Style)]
}

///|
fn StyleRegistry::intern(self : StyleRegistry, style : @css.Style) -> String {
  for entry in self.entries {
    if physical_equal(entry.2, style) {
      return entry.1
    }
  }
  let prefix = if self.optimize { "u" } else { "ui-inline-" }
  let name = prefix + self.entries.length().to_string()
  self.entries.push((name, name, style))
  name
}

///|
fn[I] StyleRegistry::resolve(
  self : StyleRegistry,
  attrs : Array[Attribute[I]],
) -> Array[Attribute[I]] {
  guard attrs.any(a => a is Inline(_)) else { return attrs }
  let position = attrs
    .iter()
    .take_while(a => !(a is Inline(_) || a is Class(_)))
    .count()
  let classes = []
  let result = []
  for attr in attrs {
    match attr {
      Class(name) => classes.push(name)
      Inline(style) =>
        if !style.is_empty() {
          let name = self.intern(style)
          if !classes.contains(name) {
            classes.push(name)
          }
        }
      _ => result.push(attr)
    }
  }
  if !classes.is_empty() {
    result.insert(position, Class(classes.join(" ")))
  }
  result
}

///|
pub fn[I] Node::lower(self : Node[I], styles : StyleRegistry) -> Node[I] {
  match self {
    Text(_) | LiveText(_) | Sheet(_) => self
    Void(tag, attrs) => Void(tag, styles.resolve(attrs))
    Element(tag, attrs, children) =>
      Element(
        tag,
        styles.resolve(attrs),
        children.map(node => node.lower(styles)),
      )
  }
}

///|
pub fn[I] Node::to_html(
  self : Node[I],
  alternate : Node[I],
  identify~ : (I) -> String,
) -> String {
  let out = StringBuilder()
  out.write_string("<!doctype html>")
  self.write(out, identify~, alternate=Some(alternate))
  out.to_string()
}

///|
pub fn render(nodes : Array[Node[String]]) -> String {
  let out = StringBuilder()
  for node in nodes {
    node.write(out, identify=id => id)
  }
  out.to_string()
}

///|
/// Inline only trusted build outputs. Text and attributes are escaped separately.
pub fn document(
  head~ : Array[Node[String]],
  body~ : Array[Node[String]],
  css~ : String,
  script~ : String = "",
  body_attrs~ : Array[Attribute[String]] = [],
  lang~ : String = "en",
  dir~ : String = "ltr",
) -> String raise {
  guard !css.to_lower().contains("</style") &&
    !script.to_lower().contains("</script") &&
    !script.contains("<!--") else {
    fail("Unsafe inline asset")
  }
  let out = StringBuilder()
  out.write_string(
    "<!doctype html><html lang=\"\{escape(lang)}\" dir=\"\{escape(dir)}\"><head><meta charset=\"utf-8\">\{render(head)}<style>\{css}</style></head><body",
  )
  for attr in body_attrs {
    attr.write(out, id => id)
  }
  out.write_string(">\{render(body)}")
  if !script.is_empty() {
    out.write_string("<script type=\"module\">\{script}</script>")
  }
  out.write_string("</body></html>")
  out.to_string()
}

///|
pub fn StyleRegistry::includes(self : StyleRegistry) -> @css.Stylesheet {
  self.entries.map(entry => @css.SheetRule::Include(entry.2))
}

///|
pub fn StyleRegistry::compile(
  self : StyleRegistry,
  sheet : @css.Stylesheet,
  colors~ : Array[(String, @css.ColorVar)] = [],
  data_theme~ : Bool = true,
) -> String raise {
  @css.compile(
    self.entries,
    sheet~,
    colors~,
    data_theme~,
    optimize=self.optimize,
  )
}

///|
/// Lower a complete static document before serializing its embedded stylesheet.
pub fn[I] Node::static_html(
  self : Node[I],
  identify~ : (I) -> String,
  colors~ : Array[(String, @css.ColorVar)] = [],
) -> String {
  let registry : StyleRegistry = { entries: [], optimize: true, }
  let tree = self.lower(registry)
  let out = StringBuilder()
  out.write_string("<!doctype html>")
  tree.write_tree(out, identify~, colors~, registry~)
  out.to_string()
}

///|
/// Collect a page's typed bindings in document order before serialization.
/// A template has its own ID scope until its contents are cloned.
pub fn[I] Node::binding_ids(
  self : Node[I],
  identify~ : (I) -> String,
) -> Array[String] raise {
  let ids = []
  fn visit(node : Node[I], seen : Map[String, Bool]) -> Unit raise {
    let attrs = match node {
      Text(_) | LiveText(_) | Sheet(_) => return
      Element(_, a, _) | Void(_, a) => a
    }
    let mut bound = false
    let mut action = false
    for attr in attrs {
      if attr is DataBind(key) {
        guard !action && !key.is_empty() && !seen.contains("bind:" + key) else {
          fail("Invalid or duplicate action: " + key)
        }
        action = true
        seen["bind:" + key] = true
      }
      if attr is Id(key) {
        let name = identify(key)
        guard !bound && !name.is_empty() && !seen.contains("id:" + name) else {
          fail("Invalid or duplicate binding: " + name)
        }
        seen["id:" + name] = true
        bound = true
        ids.push(name)
      }
    }
    if node is Element(tag, _, children) {
      let scope = if tag is Template { {} } else { seen }
      for child in children {
        visit(child, scope)
      }
    }
  }
  visit(self, {})
  ids
}

///|
/// Use the same dynamic text node on the server and on the client.
pub fn[E] live_text(read : () -> String) -> @v.Node[E, String] {
  @v.text_dyn(read)
}
