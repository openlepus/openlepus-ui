///|
/// Compare the full ordered declaration sequence, ignoring only source spans.
fn same_body(a : @ast.StyleRule, b : @ast.StyleRule) -> Bool {
  guard a.body.length() == b.body.length() else { return false }
  for i, item in a.body {
    guard item is Decl(x) && b.body[i] is Decl(y) else { return false }
    if x.property != y.property ||
      x.value != y.value ||
      x.important != y.important {
      return false
    }
  }
  true
}

///|
/// A browser without :has support would discard an entire mixed selector list.
fn groupable(rule : @ast.StyleRule) -> Bool {
  !rule.selectors.any(s => @write.selector(s).contains(":has("))
}

///|
/// Never cross a media boundary, change specificity or drop a hover selector.
fn merge_adjacent(sheet : @ast.Stylesheet) -> @ast.Stylesheet {
  let items : Array[@ast.TopItem] = []
  for item in sheet.items {
    let item = match item {
      Rule(Style(rule)) =>
        @ast.TopItem::Rule(Style({ ..rule, body: compact_sides(rule.body), }))
      _ => item
    }
    if item is Rule(Style(next)) &&
      items.last() is Some(Rule(Style(prev))) &&
      same_body(prev, next) &&
      groupable(prev) &&
      groupable(next) {
      items[items.length() - 1] = Rule(
        Style({ ..prev, selectors: [..prev.selectors, ..next.selectors], }),
      )
    } else {
      items.push(item)
    }
  }
  { ..sheet, items, }
}
