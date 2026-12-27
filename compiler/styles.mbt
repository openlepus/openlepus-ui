///|
fn symbol(index : Int32) -> String {
  let mut n = index
  let mut result = ""
  while n >= 0 {
    result = (97 + n % 26).to_char().unwrap().to_string() + result
    n = n / 26 - 1
  }
  result
}

///|
pub async fn styles(
  output : String,
  packages : Array[String],
  check~ : Bool = false,
  data_theme~ : Bool = false,
  optimize~ : Bool = false,
) -> Unit {
  let manual = data_theme
  guard !packages.is_empty() else { fail("Expected a style package") }
  ignore(@process.run("moon", ["info", ..packages]))
  let imports = ["\"openlepus/ui/css\""]
  let exports : Array[String] = []
  let destinations : Array[(String, String)] = []
  let colors : Array[String] = []
  let sheets : Array[String] = []
  let entries : Array[String] = []
  let files : Map[String, String] = Map([])
  let scopes : Array[String] = []
  for i, path in packages {
    let scope = path.split("/").collect().last().unwrap().to_owned()
    guard scope != "" &&
      scope != "." &&
      scope != ".." &&
      !scopes.contains(scope) else {
      fail("Invalid or duplicate scope: " + scope)
    }
    scopes.push(scope)
    let lines = @fs.read_lines(path + "/pkg.generated.mbti")
    let before = sheets.length()
    let numeric : Array[String] = []
    let names : Array[String] = []
    let variables : Array[String] = []
    let values : Array[String] = []
    for line in lines {
      if line.has_prefix("pub let ") &&
        line.has_suffix(" : Array[@css.SheetRule]") {
        let name = line[8:].split(" ").collect()[0].to_owned()
        guard sheets.is_empty() else { fail("Only one stylesheet per build") }
        sheets.push("@s\{i}.\{name}")
      }
      if line.has_prefix("package ") {
        imports.push(line[8:].to_owned() + " @s\{i}")
      }
      if line.has_prefix("pub let ") && line.has_suffix(" : @css.ColorValue") {
        let name = line[8:].split(" ").collect()[0].to_owned()
        values.push(name)
        variables.push(name)
      }
      if line.has_prefix("pub let ") && line.has_suffix(" : @css.Variable") {
        numeric.push(line[8:].split(" ").collect()[0].to_owned())
      }
      if line.has_prefix("pub let ") && line.has_suffix(" : @css.ColorVar") {
        variables.push(line[8:].split(" ").collect()[0].to_owned())
      }
      if line.has_prefix("pub let ") &&
        (
          line.has_suffix(" : Array[@css.StyleItem]") ||
          line.has_suffix(" : Array[@css.Rule]")
        ) {
        names.push(line[8:].split(" ").collect()[0].to_owned())
      }
    }
    guard !numeric.is_empty() ||
      !names.is_empty() ||
      !variables.is_empty() ||
      sheets.length() > before else {
      fail("No style, stylesheet or variable exports in " + path)
    }
    let refs = StringBuilder()
    refs.write_string(
      "struct ClassName { value : String }\npub fn ClassName::text(self : ClassName) -> String { self.value }\n",
    )
    if !numeric.is_empty() {
      refs.write_string(
        "struct VariableName { value : String }\npub fn VariableName::text(self : VariableName) -> String { self.value }\n",
      )
      for name in numeric {
        exports.push("@s\{i}.\{name}")
        destinations.push((scope + "/generated.mbt", name))
      }
    }
    for name in names {
      let id = symbol(entries.length())
      entries.push("(\"\{scope}.\{name}\",\"\{id}\",@s\{i}.\{name})")
      refs.write_string("pub let \{name} : ClassName = { value: \"\{id}\" }\n")
    }
    if !variables.is_empty() {
      refs.write_string(
        "struct ColorName { value : String }\npub fn ColorName::text(self : ColorName) -> String { self.value }\n",
      )
    }
    for name in variables {
      let id = symbol(colors.length())
      let expr = "@s\{i}.\{name}"
      let value = if values.contains(name) {
        "match " +
        expr +
        " { Var(v) => v; Hex(n) => @css.color_var(Hex(n)); _ => fail(\"Expected a palette variable or RGB literal: \{scope}.\{name}\") }"
      } else {
        expr
      }
      colors.push("(\"\{id}\",\{value})")
      refs.write_string(
        "pub let \{name} : ColorName = { value: \"--\{id}\" }\n",
      )
    }
    files[scope + "/moon.pkg"] = ""
    files[scope + "/generated.mbt"] = refs.to_string()
  }
  let runner = "css_temp_entry"
  @fs.mkdir(runner)
  defer @fs.remove(runner, recursive=true)
  @fs.write_text(
    runner + "/moon.pkg",
    "import { " + imports.join(",") + " }\npkgtype(kind: \"executable\")\n",
  )
  @fs.write_text(
    runner + "/main.mbt",
    "fn main { let vars : Array[@css.Variable] = [" +
    exports.join(",") +
    "]; for i,v in vars { println(v.build_name(i)) }; println(@css.compile([" +
    entries.join(",") +
    (if sheets.is_empty() {
      "], colors=["
    } else {
      "], sheet=" + sheets[0] + ", colors=["
    }) +
    colors.join(",") +
    "], variables=vars, data_theme=\{manual}, optimize=\{optimize})); println(\"CSS_BUILD_OK\") }\n",
  )
  let output_text = @process.run(
    "moon",
    ["run", runner, "--target", "native"],
    stdout=Collect,
  ).stdout_text()
  let lines = output_text.split("\n").collect()
  guard lines.length() >= destinations.length() + 3 &&
    lines[lines.length() - 2] == "CSS_BUILD_OK" else {
    fail("Style compilation failed")
  }
  for i, dest in destinations {
    let (file, name) = dest
    let id = lines[i]
    guard id.has_prefix("--") else { fail("Expected variable identifier") }
    files[file] = files[file] +
      "pub let \{name} : VariableName = { value: \"\{id}\" }\n"
  }
  files["style.css"] = lines[destinations.length():lines.length() - 2]
    .map(x => x.to_owned())
    .join("\n") +
    "\n"
  files["packages.txt"] = scopes.join("\n")
  if check {
    for file, content in files {
      let path = output + "/" + file
      guard @fs.exists(path) && @fs.read_text(path) == content else {
        fail("Stale CSS output: " + path)
      }
    }
    return
  }
  // Only replace a tree that contains exclusively our known outputs.
  let exists = @fs.exists(output)
  if exists {
    guard @fs.exists(output + "/packages.txt") else {
      fail("Expected a CSS output directory")
    }
    let previous = @fs.read_lines(output + "/packages.txt")
    for name in @fs.readdir(output, include_hidden=true) {
      if name == "packages.txt" || name == "style.css" {
        continue
      }
      guard previous.contains(name) else { fail("Unexpected file: " + name) }
      for file in @fs.readdir(output + "/" + name, include_hidden=true) {
        guard file == "moon.pkg" || file == "generated.mbt" else {
          fail("Unexpected file: " + file)
        }
      }
    }
  }
  let stage = output + ".css-next"
  let backup = output + ".css-last"
  guard !@fs.exists(backup) else {
    fail("Inspect the previous build in " + backup)
  }
  @fs.mkdir(stage)
  for ns in scopes {
    @fs.mkdir(stage + "/" + ns)
  }
  for file, content in files {
    @fs.write_text(stage + "/" + file, content)
  }
  if exists {
    @fs.rename(output, backup)
  }
  {
    errdefer @async.protect_from_cancel(() => {
      if exists {
        @fs.rename(backup, output)
      }
    })
    @fs.rename(stage, output)
  }
  if exists {
    @fs.remove(backup, recursive=true)
  }
}
