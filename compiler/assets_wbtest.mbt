///|
test "field selection is scoped and rejects ambiguous providers" {
  let requested = Map([(("a", "same"), false), (("b", "same"), false)])
  let input = "// @field same\nkeep\n// @field unused\ndrop\n"
  assert_eq(select_fields(input, "a", requested), "keep\n")
  assert_eq(requested.get(("b", "same")), Some(false))
  let rejected = try {
    ignore(select_fields(input, "a", requested))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "asset cache keys change with final bytes" {
  assert_true(fingerprint(b"abc") != fingerprint(b"abd"))
  assert_eq(fingerprint(b"abc"), "e71fa2190541574b")
}

///|
test "binding names preserve acronym runs" {
  assert_eq(binding_name("PoolEmpty"), "pool-empty")
  assert_eq(binding_name("AAAA"), "aaaa")
  assert_true((Some(binding_name("bad name")) catch { _ => None }) is None)
}

///|
async test "static delivery keeps entry HTML fresh and fingerprints external assets" {
  let dir = @fs.tmpdir(prefix="ui-assets")
  defer @fs.remove(dir, recursive=true)
  let wasm = b"\x00asm\x01\x00\x00\x00"
  let sheet = "body{color:red}"
  for inline_limit in [0, 1000000] {
    let path = dir + "/" + inline_limit.to_string()
    emit(
      path,
      wasm~,
      head=[],
      body=[],
      sheet~,
      inline_limit~,
      root=".",
      lang="ar",
      dir="rtl",
    )
    let page = @fs.read_text(path + "/index.html")
    let headers = @fs.read_text(path + "/_headers")
    assert_true(page.contains("lang=\"ar\""))
    assert_true(page.contains("dir=\"rtl\""))
    assert_true(headers.contains("/index.html\n  Cache-Control: no-store"))
    let assets = @fs.readdir(path).filter(name => {
      !name.has_prefix("_") && name != "index.html"
    })
    assert_eq(assets.length(), if inline_limit == 0 { 3 } else { 1 })
    for name in assets {
      let bytes = @fs.read_binary(path + "/" + name)
      assert_true(name.has_prefix(fingerprint(bytes) + "."))
      assert_true(page.contains(name))
      assert_true(
        headers.contains(
          "/" + name + "\n  Cache-Control: private, max-age=31536000, immutable",
        ),
      )
    }
    assert_eq(page.contains(sheet), inline_limit > 0)
  }
}

///|
async test "resources keep bytes and reject unsafe extensions" {
  let dir = @fs.tmpdir(prefix="ui-resource")
  defer @fs.remove(dir, recursive=true)
  let name = resource(dir, b"abc", extension="woff2")
  assert_eq(name, "e71fa2190541574b.woff2")
  assert_eq(@fs.read_binary(dir + "/" + name), b"abc")
  for extension in ["", "../js", "js?query", "CSS"] {
    assert_true(
      (Some(resource(dir, b"abc", extension~)) catch { _ => None }) is None,
    )
  }
  assert_eq(@fs.readdir(dir), [name])
}

///|
async test "shared runtime URLs must be local absolute paths" {
  let wasm = b"\x00asm\x01\x00\x00\x00"
  let shared = "/assets/Runtime-1.0.js"
  assert_true(adapter(wasm, root=".", shared~).contains(shared))
  for shared in ["relative.js", "//other.example/a.js", "/a'b.js"] {
    assert_true(
      (Some(adapter(wasm, root=".", shared~)) catch { _ => None }) is None,
    )
  }
}
