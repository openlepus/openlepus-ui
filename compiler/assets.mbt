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
pub fn optimize_wasm(bytes : Bytes) -> Bytes raise {
  let (small, _) = @opt.optimize_bytes(bytes)
  if small.length() < bytes.length() {
    small
  } else {
    bytes
  }
}

///|
fn imports_for(
  output : Bytes,
  imports : Map[(String, String), Bool],
) -> Unit raise {
  for i in @opt.decode_module(output).imports {
    match (i.mod_name, i.field_name) {
      ("_", _) | ("wasm:js-string", _) | ("moonbit:ffi", "make_closure") => ()
      pair => imports[pair] = false
    }
  }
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
async fn script(
  root : String,
  imports : Map[(String, String), Bool],
  shared~ : String = "",
) -> String {
  let dir = root + "/browser/internal/"
  let host = select_fields(@fs.read_text(dir + "host.js"), "host", imports)
  let sources = [
    if shared.is_empty() {
      host
    } else {
      guard shared.has_prefix("/") &&
        !shared.has_prefix("//") &&
        shared
        .iter()
        .all(c => {
          (c >= 'a' && c <= 'z') ||
          (c >= 'A' && c <= 'Z') ||
          c.is_ascii_digit() ||
          c == '/' ||
          c == '.' ||
          c == '-'
        }) else {
        fail("Invalid shared URL")
      }
      @fs.read_text(dir + "shared.js").replace_all(
        old="__UI_RUNTIME__",
        new=shared,
      )
    },
    @fs.read_text(dir + "start.js"),
  ]
  for part in ["binary", "nodes", "platform", "http", "upload", "loader"] {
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
  let styles : @html.StyleRegistry = { entries: [], optimize: true, }
  let meta : Array[@html.Node[String]] = []
  for (name, bytes) in [("main", wasm), ..children] {
    guard !name.is_empty() && !names.contains(name) else {
      fail("Invalid Wasm entry " + name)
    }
    names.push(name)
    let output = optimize_wasm(bytes)
    imports_for(output, imports)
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
  // Root-mounted static hosts can consume this file directly. Embedded
  // servers apply the same policy when serving the generated bytes.
  let headers = StringBuilder()
  for entry in ["/", "/index.html"] {
    headers.write_string(entry + "\n  Cache-Control: no-store\n")
  }
  for path in assets.keys() {
    headers.write_string(
      "/" + path + "\n  Cache-Control: private, max-age=31536000, immutable\n",
    )
  }
  @fs.write_text(directory + "/_headers", headers.to_string())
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

///|
/// Emit a shared host module for servers with fixed asset routes.
pub async fn runtime(root~ : String = ".mooncakes/openlepus/ui") -> String {
  @evol.minify(@fs.read_text(root + "/browser/internal/host.js"))
}

///|
/// Compile an entry for a caller-owned HTTP manifest. The caller supplies
/// the final Wasm and ui-wasm-* meta links, including lazy children.
pub async fn adapter(
  wasm : Bytes,
  children~ : Array[Bytes] = [],
  root~ : String = ".mooncakes/openlepus/ui",
  shared~ : String = "",
) -> String {
  let imports = Map([])
  for bytes in [wasm, ..children] {
    imports_for(bytes, imports)
  }
  script(root, imports, shared~)
}

///|
/// Bundle a MoonBit ESM entry against the same host as Wasm children.
/// scratch must be an absolute path owned by the caller for this build.
pub async fn javascript(
  entry : String,
  scratch~ : String,
  root~ : String = ".mooncakes/openlepus/ui",
  esbuild~ : String = "esbuild",
) -> String {
  let host = StringBuilder()
  for
    part in [
      "host", "start", "binary", "nodes", "platform", "http", "upload", "loader",
      "exports",
    ] {
    host.write_string(@fs.read_text(root + "/browser/internal/" + part + ".js"))
    host.write_string("\n")
  }
  @fs.write_text(scratch, host.to_string())
  @process.run(
    esbuild,
    [
      entry,
      "--bundle",
      "--minify",
      "--format=esm",
      "--platform=browser",
      "--alias:openlepus-ui-host=" + scratch,
    ],
    stdout=Collect,
  ).stdout_text()
}
