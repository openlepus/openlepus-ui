///|
/// Stable cache key over final bytes. Not an integrity check.
fn fingerprint(data : Bytes) -> String {
  let mut hash : UInt64 = 14695981039346656037UL
  for b in data {
    hash = (hash ^ b.to_uint64()) * 1099511628211UL
  }
  hash.to_string(radix=16)
}

///|
fn linked(bytes : Bytes, imports : Map[(String, String), Bool]) -> Bytes raise {
  let (small, _) = @opt.optimize_bytes(bytes)
  let output = if small.length() < bytes.length() { small } else { bytes }
  for i in @opt.decode_module(output).imports {
    match (i.mod_name, i.field_name) {
      ("_", _) | ("wasm:js-string", _) | ("moonbit:ffi", "make_closure") => ()
      pair => imports[pair] = false
    }
  }
  output
}

///|
/// Each field block is self-contained. Shared helpers precede the first field.
fn select_fields(
  source : String,
  group : String,
  imports : Map[(String, String), Bool],
) -> String raise {
  let out = StringBuilder()
  let mut keep = true
  for raw in source.split("\n") {
    let line = raw.trim()
    if line == "// @legacy" {
      break
    }
    if line == "// @end" {
      keep = true
      continue
    }
    if line.has_prefix("// @field ") {
      let name = line[10:].to_owned()
      let key = (group, name)
      keep = match imports.get(key) {
        None => false
        Some(true) => fail("Duplicate adapter " + group + "." + name)
        Some(false) => {
          imports[key] = true
          true
        }
      }
    } else if keep {
      out.write_string(raw.to_owned())
      out.write_string("\n")
    }
  }
  out.to_string()
}

///|
async fn script(root : String, imports : Map[(String, String), Bool]) -> String {
  let dir = root + "/browser/"
  let sources = [
    select_fields(@fs.read_text(dir + "host.js"), "host", imports),
    @fs.read_text(dir + "start.js"),
  ]
  for part in ["nodes", "platform", "http", "upload", "loader"] {
    let group = "ui." + part
    if imports.keys().any(pair => pair.0 == group) {
      sources.push(
        select_fields(@fs.read_text(dir + part + ".js"), group, imports),
      )
    }
  }
  for pair, found in imports {
    guard found else {
      fail("Missing browser adapter " + pair.0 + "." + pair.1)
    }
  }
  sources.push(@fs.read_text(dir + "boot.js"))
  @evol.minify(sources.join("\n"))
}

///|
/// Build one static entry group. Each child is loaded only on demand.
/// Serve the output directory with application/wasm for .wasm files.
pub async fn emit(
  directory : String,
  wasm~ : Bytes,
  head~ : Array[@html.Node[String]],
  body~ : Array[@html.Node[String]],
  children~ : Array[(String, Bytes)] = [],
  sheet~ : @css.Stylesheet = [],
  colors~ : Array[(String, @css.ColorVar)] = [],
  lang~ : String = "en",
  dir~ : String = "ltr",
  inline_limit~ : Int32 = 0,
  root~ : String = ".mooncakes/openlepus/ui",
) -> Unit {
  let imports = Map([])
  let assets : Map[String, Bytes] = Map([])
  let names : Array[String] = []
  let styles : @html.Styles = { entries: [], optimize: true, }
  let meta : Array[@html.Node[String]] = []
  for (name, bytes) in [("main", wasm), ..children] {
    guard !name.is_empty() && !names.contains(name) else {
      fail("Invalid Wasm entry " + name)
    }
    names.push(name)
    let output = linked(bytes, imports)
    let path = fingerprint(output) + ".wasm"
    assets[path] = output
    meta.push(Void(Meta, [Name("ui-wasm-" + name), Content(path)]))
  }
  let code = script(root, imports)
  let js = @utf8.encode(code)
  let header = head.map(n => n.lower(styles))
  let content = body.map(n => n.lower(styles))
  let rules = styles.compile([..sheet, ..styles.includes()], colors~)
  let css = @utf8.encode(rules)
  let page = if inline_limit > 0 && js.length() + css.length() <= inline_limit {
    @html.document(
      head=[..meta, ..header],
      body=content,
      css=rules,
      script=code,
      lang~,
      dir~,
    )
  } else {
    let js_path = fingerprint(js) + ".js"
    assets[js_path] = js
    if !css.is_empty() {
      let path = fingerprint(css) + ".css"
      assets[path] = css
      meta.push(Void(Link, [Rel("stylesheet"), Href(path)]))
    }
    "<!doctype html>" +
    @html.render([
      Element(Html, [Lang(lang), Dir(dir)], [
        Element(Head, [], [Void(Meta, [Charset("utf-8")]), ..meta, ..header]),
        Element(
          Body,
          [],
          [..content, Element(Script, [Type("module"), Src(js_path)], [])],
        ),
      ]),
    ])
  }
  @fs.mkdir(directory, recursive=true, allow_existing=true)
  for path, bytes in assets {
    @fs.write_binary(directory + "/" + path, bytes)
  }
  @fs.write_text(directory + "/index.html", page)
}

///|
/// Store additional assets alongside the entry and use the returned URL in the HTML tree.
pub async fn resource(
  directory : String,
  data : Bytes,
  extension~ : String,
) -> String {
  guard !extension.is_empty() else { fail("Empty resource extension") }
  for ch in extension {
    guard (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') else {
      fail("Invalid resource extension")
    }
  }
  let name = fingerprint(data) + "." + extension
  @fs.mkdir(directory, recursive=true, allow_existing=true)
  @fs.write_binary(directory + "/" + name, data)
  name
}
