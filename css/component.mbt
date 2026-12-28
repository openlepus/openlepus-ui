///|
/// Build isolated component styles. Apply one returned class list per element.
/// Compose fragments before calling this function. For a shared cascade with
/// external selectors or explicit inclusion order, use compile instead.
pub fn component_styles(
  styles : Array[Style],
  colors~ : Array[(String, ColorVar)] = [],
) -> (Array[String], String) raise {
  let entries = styles.mapi((i, s) => {
    let id = "u" + i.to_string()
    (id, id, s)
  })
  let ordered = compile(entries, colors~, optimize=false)
  fn fallback() -> (Array[String], String) {
    (entries.map(e => e.1), ordered)
  }
  let palette = compile([], colors~)
  // Reuse the validated declaration tree. Never infer scopes by splitting CSS.
  let tree = @parser.parse_strict(ordered)
  let offset = @parser.parse_strict(palette).items.length()
  guard tree.items.length() == styles.length() + offset else {
    return fallback()
  }
  let classes = []
  let blocks = []
  let atoms : Map[String, (String, String)] = Map([])
  for i, e in entries {
    guard tree.items[offset + i] is Rule(Style(block)) &&
      block.selectors.length() == 1 &&
      @write.selector(block.selectors[0]) == "." + e.1 else {
      return fallback()
    }
    let rules = []
    let seen : Map[String, Bool] = Map([])
    for d in compact_sides(block.body) {
      guard d is Decl(decl) && !decl.important else { return fallback() }
      let key = decl.property.text()
      // Only independent slots. Duplicate declarations may be fallbacks.
      guard isolated_slot(key) && !seen.contains(key) else { return fallback() }
      seen[key] = true
      let value = @write.value(decl.value, style=Minified)
      let rule = @luna.rule(key, value)
      let atom = @luna.attrs([@luna.create([rule])]).class_name
      if atoms.get(atom) is Some(existing) && existing != (key, value) {
        return fallback()
      }
      atoms[atom] = (key, value)
      rules.push(rule)
    }
    let style = @luna.create(rules)
    blocks.push(style)
    classes.push(@luna.attrs([style]).class_name)
  }
  (classes, palette + @luna.stylesheet(blocks))
}

///|
fn isolated_slot(key : String) -> Bool {
  match key {
    "display"
    | "padding"
    | "margin"
    | "color"
    | "background"
    | "border"
    | "border-radius"
    | "gap"
    | "font-size"
    | "font-weight"
    | "line-height"
    | "min-width"
    | "max-width"
    | "width"
    | "height"
    | "min-height"
    | "max-height"
    | "flex-direction"
    | "flex-wrap"
    | "justify-content"
    | "align-items"
    | "text-align"
    | "opacity"
    | "overflow-wrap"
    | "cursor"
    | "box-sizing" => true
    _ => false
  }
}

///|
/// Only literal, consecutive sides can be folded without reordering a fallback
/// or changing when a declaration containing a variable becomes invalid.
fn compact_sides(body : Array[@ast.BlockItem]) -> Array[@ast.BlockItem] {
  guard body.length() >= 4 else { return body }
  let output : Array[@ast.BlockItem] = []
  let mut i = 0
  while i < body.length() {
    if i + 4 <= body.length() &&
      body[i] is Decl(first) &&
      first.property.text() is ("padding-top" | "margin-top") {
      let box = if first.property.text() == "padding-top" {
        "padding"
      } else {
        "margin"
      }
      let sides = []
      for j, side in ["top", "right", "bottom", "left"] {
        guard body[i + j] is Decl(d) &&
          !d.important &&
          d.property.text() == box + "-" + side else {
          break
        }
        let value = @write.value(d.value, style=Minified)
        guard value == "0" ||
          (
            value.has_suffix("px") &&
            !value.contains("(") &&
            !value.contains(" ")
          ) else {
          break
        }
        sides.push(@opt.Declaration::new(d.property.text(), value))
      }
      if sides.length() == 4 && @opt.compress_to_shorthands(sides) is [one] {
        let parsed = @parser.parse_strict(".a{" + box + ":" + one.value + "}") catch {
          _ => abort("invalid literal shorthand")
        }
        if parsed.items is [Rule(Style(block))] && block.body is [Decl(d)] {
          output.push(Decl(d))
          i += 4
          continue
        }
      }
    }
    output.push(body[i])
    i += 1
  }
  output
}
