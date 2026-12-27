const fs = require("node:fs"),
  assert = require("node:assert/strict");
const { definitionSyntax: grammar } = require("css-tree");
const { properties, types } = require("../node_modules/@webref/css/css.json");
const version = require("../node_modules/@webref/css/package.json").version;
const index = (items) => new Map(items.map((x) => [x.name, x]));
const props = index(properties),
  defs = index(types);
// Webref takes precedence over the compatibility grammars bundled with CSSTree.
const { lexer } = require("css-tree");
for (const name of Object.keys(lexer.properties).sort()) {
  if (!/^-[a-z]/.test(name) || props.get(name)?.syntax) continue;
  const syntax = lexer.properties[name].syntax;
  if (!syntax) continue;
  const p = { name, syntax: grammar.generate(syntax), extended: [],
    styleDeclaration: [name], href: "https://github.com/csstree/csstree" };
  if (props.has(name)) { Object.assign(props.get(name), p); continue; }
  properties.push(p);
  props.set(name, p);
}
const root = fs.readFileSync("css/style.mbt", "utf8");
const manual = root
  .split("pub(all) enum StyleItem {")[1]
  .split("// BEGIN generated properties")[0];
// Preserve hand-written APIs, including selector constructors.
const existing = new Set([...manual.matchAll(/^  (\w+)\(/gm)].map((m) => m[1]));
const title = (s) =>
  s
    .split("-")
    .filter(Boolean)
    .map((x) => x[0].toUpperCase() + x.slice(1))
    .join("");
const elements = new Set(
  [
    ...fs
      .readFileSync("css/layout.mbt", "utf8")
      .split("pub(all) enum Element {")[1]
      .split("}")[0]
      .matchAll(/^  (\w+)/gm),
  ].map((m) => m[1]),
);
const parsed = new Map();
function parse(x) {
  if (!parsed.has(x)) parsed.set(x, grammar.parse(x.syntax));
  return parsed.get(x);
}
const units = {
  length: ["Px", "Em", "Rem", "Vw", "Vh"],
  percentage: ["Percent"],
  number: ["Number"],
  integer: ["Integer"],
  time: ["Ms", "S"],
  angle: ["Deg", "Rad", "Turn"],
  color: ["Hex", "Var"],
};
units["length-percentage"] = [...units.length, "Percent"];
const suffix = {
  Px: "px",
  Em: "em",
  Rem: "rem",
  Vw: "vw",
  Vh: "vh",
  Percent: "%",
  Number: "",
  Integer: "",
  Ms: "ms",
  S: "s",
  Deg: "deg",
  Rad: "rad",
  Turn: "turn",
};
function fail(s) {
  throw Error(s);
}
// Collapse grouping without flattening required sequences or multi-token functions.
const one = (n) =>
  n.type === "Group" && n.terms.length === 1 ? one(n.terms[0]) : n;
function resolve(node, stack = new Set(), list = true) {
  const n = one(node);
  const skip = (why) => ({ items: [], gaps: [why] });
  // Keep element names usable as package-qualified constructors.
  if (n.type === "Keyword" && /^[a-zA-Z][a-zA-Z0-9-]*$/.test(n.name))
    return {
      items: [
        {
          name: title(n.name) + (elements.has(title(n.name)) ? "Keyword" : ""),
          kw: n.name,
        },
      ],
      gaps: [],
    };
  if (n.type === "Group") {
    if (!["|", "||"].includes(n.combinator)) {
      // Emit a standalone path only if every sibling can be omitted.
      const required = n.terms.filter(
        (t) => !(one(t).type === "Multiplier" && one(t).min === 0),
      );
      if (required.length === 1) {
        const child = resolve(required[0], stack, list);
        child.gaps.push("optional sequence");
        return child;
      }
      return skip(n.combinator === " " ? "sequence" : "all-of group");
    }
    const parts = n.terms.map((t) => resolve(t, stack, false));
    return {
      items: parts.flatMap((x) => x.items),
      gaps: [
        ...parts.flatMap((x) => x.gaps),
        ...(n.combinator === "||" ? ["unordered combination"] : []),
      ],
    };
  }
  if (n.type === "Multiplier") {
    if (n.min > 1 && !list) return skip("nested list");
    const sub = resolve(n.term, stack, false);
    if (!list) return { ...sub, gaps: [...sub.gaps, "nested multiplier"] };
    return {
      ...sub,
      list: { min: Math.max(n.min, 1), max: n.max, comma: n.comma },
    };
  }
  if (n.type !== "Type" && n.type !== "Property") return skip(n.type);
  if (n.type === "Type" && Object.hasOwn(units, n.name)) {
    const bound = (v) =>
      v === null || v === undefined
        ? null
        : typeof v === "number"
          ? v
          : /^-?\d+deg$/.test(v)
            ? parseInt(v)
            : v === "0s"
              ? 0
              : fail("unknown range " + v);
    const min = bound(n.opts?.min),
      max = bound(n.opts?.max);
    return {
      items: units[n.name]
        .filter((unit) => n.name !== "angle" || !n.opts || unit === "Deg")
        .map((name) => ({ name, min, max })),
      gaps: ["<" + n.name + ">"],
    };
  }
  if (n.opts) return skip("constrained " + n.name);
  const ref = (n.type === "Property" ? props : defs).get(n.name);
  if (!ref?.syntax) return skip("<" + n.name + ">");
  if (stack.has(ref)) return skip("cycle " + n.name);
  const result = resolve(parse(ref), new Set([...stack, ref]), list);
  if (ref.extended?.length) result.gaps.push("extensions");
  return result;
}
const pad = one(parse(props.get("padding")));
assert(pad.type === "Multiplier" && pad.term.type === "Property" && !pad.comma);
const item = one(parse(props.get(pad.term.name)));
assert(
  item.name === "length-percentage" &&
    item.opts.min === 0 &&
    item.opts.max === null,
);
assert.equal(resolve(grammar.parse("<unknown-ui-type>")).items.length, 0);
assert.equal(resolve(grammar.parse("left && right")).items.length, 0);
assert.equal(resolve(grammar.parse("<length> auto")).items.length, 0);
const header =
  "// Generated by tools/generate.sh from @webref/css " + version + ".";
const code = [
  header,
  "fn padding_count(n : Int) -> Bool { n >= " +
    pad.min +
    " && n <= " +
    pad.max +
    " }",
  "fn padding_number(n : Int) -> Bool { n >= " + item.opts.min + " }",
];
const rules = [],
  render = [],
  report = [],
  examples = [],
  samples = [];
const declared = new Set();

// Inline references to compare their grammar, retaining range metadata,
// required sequences and extension sources. Sort only exclusive alternatives.
function syntaxKey(node, seen = new Set()) {
  const n = one(node);
  if (n.type === "Property" || n.type === "Type") {
    const ref = (n.type === "Property" ? props : defs).get(n.name);
    if (
      !n.opts &&
      ref?.syntax &&
      !seen.has(ref) &&
      !Object.hasOwn(units, n.name)
    ) {
      const child = syntaxKey(parse(ref), new Set([...seen, ref]));
      return ref.extended?.length ? ["extended", child, ref.extended] : child;
    }
  }
  if (n.type === "Group") {
    const terms = n.terms.map((x) => syntaxKey(x, seen));
    if (n.combinator === "|")
      terms.sort((a, b) => compare(JSON.stringify(a), JSON.stringify(b)));
    return [n.combinator, n.disallowEmpty, terms];
  }
  if (n.type === "Multiplier")
    return ["repeat", n.min, n.max, n.comma, syntaxKey(n.term, seen)];
  return n;
}
function compare(a, b) {
  return a < b ? -1 : a > b ? 1 : 0;
}
const signatures = [];
const formats = new Map();
function signature(p, r, constructors, arms) {
  const shape = constructors.slice().sort();
  const checked = [
    shape,
    arms
      .map((x) => x.replaceAll(",path," + JSON.stringify(p.name), ",path,property"))
      .sort(),
  ];
  const raw = syntaxKey(parse(p));
  // A scalar and a list can share an element type. The outer rule must
  // continue to validate its own count and separator.
  const element = r.list && raw[0] === "repeat" ? raw[4] : raw;
  const grammar = [checked, element, p.extended];
  signatures.push({ name: p.name, shape, checked, grammar });
}
function analyze() {
  const summary = {};
  for (const key of ["shape", "checked", "grammar"]) {
    const groups = Object.values(
      Object.groupBy(signatures, (x) => JSON.stringify(x[key])),
    );
    summary[key] = {
      enums: groups.length,
      variants: groups.reduce((n, g) => n + g[0].shape.length, 0),
      families: groups
        .filter((g) => g.length > 1)
        .map((group) => group.map((x) => x.name)),
    };
  }
  console.log(
    JSON.stringify(
      {
        version,
        original: signatures.length,
        formatters: formats.size,
        variants: signatures.reduce((n, x) => n + x.shape.length, 0),
        summary,
      },
      null,
      2,
    ),
  );
}
function generate(p) {
  const rule = title(p.name),
    type = rule + "Value";
  const base = { name: p.name, source: p.href, syntax: p.syntax ?? null };
  if (!p.name.startsWith("-") && p.legacyAliasOf)
    return {
      ...base,
      status: "excluded",
      reason: "legacy alias",
    };
  if (existing.has(rule)) {
    const auto = resolve(parse(p));
    return { ...base, status: "manual", rule, gaps: [...new Set(auto.gaps)] };
  }
  if (!p.syntax) return { ...base, status: "unsupported", gaps: ["missing syntax"] };
  const r = resolve(parse(p));
  if (p.extended.length) r.gaps.push("extensions");
  const gaps = [...new Set(r.gaps)];
  // A unit may occur on disjoint intervals, e.g. a grid line excludes zero.
  const cases = new Map();
  for (const x of r.items) {
    const prior = cases.get(x.name);
    if (prior) {
      assert.equal(
        prior.kw,
        x.kw,
        "keyword collision " + p.name + " " + x.name,
      );
      if (
        !x.kw &&
        !prior.ranges.some((v) => v.min === x.min && v.max === x.max)
      )
        prior.ranges.push(x);
    } else cases.set(x.name, { ...x, ranges: [x] });
  }
  if (!cases.size) return { ...base, status: "unsupported", gaps };
  assert(!declared.has(rule), "duplicate rule " + rule);
  declared.add(rule);
  const items = [...cases.values()],
    images = rule === "MaskImage" || rule === "BackgroundImage",
    paint = rule === "Stroke" || rule === "Fill",
    colors = images || paint || items.some((x) => x.name === "Hex" && !x.kw);
  const anchor = ["AnchorName","PositionAnchor"].includes(rule);
  const typed = anchor || images || paint || items.some((x) => !x.kw);
  const isColor = !images && !paint && colors && items.length === 2;
  const line = /^(Border((Block|Inline)(Start|End)?|Top|Right|Bottom|Left)?|Outline)$/.test(rule);
  if (line) r.list = { min: 1, max: 3, comma: false };
  const argType = isColor ? "ColorValue" : type;
  const arg = r.list ? "Array[" + argType + "]" : argType;
  const prop = JSON.stringify(p.name + ":");
  rules.push(rule + "(" + arg + ")");
  const expr = (x) =>
    isColor
      ? "ctx.color(" + x + ", path)"
      : x + (anchor ? ".scoped_css(" : ".css(") + (typed ? (colors || anchor ? "ctx, " : "") + "path" : "") + ")";
  if (r.list) {
    const { min, max, comma } = r.list;
    render.push(
      rule +
        "(xs) => { guard xs.length() >= " +
        min +
        (max ? " && xs.length() <= " + max : "") +
        ' else {raise Invalid(path + ": ' +
        p.name +
        ' arity")} ' +
        "\n" +
        (rule === "Transition" ? "if xs.length() > 1 { for x in xs { if x is None { raise Invalid(path + \": none must stand alone\") } } }\n" : "") +
        (line ? "check_line(xs.map(x => x.part()),path)\n" : "") +
        prop +
        " + xs.map(x => " +
        expr("x") +
        ').join("' +
        (comma ? "," : " ") +
        '") }',
    );
  } else render.push(rule + "(x) => " + prop + " + " + expr("x"));
  const constructors = [],
    arms = [];
  for (const { name, kw, ranges } of items) {
    if (kw) {
      constructors.push(name);
      arms.push(name + " => " + JSON.stringify(kw));
      continue;
    }
    if (name === "Var" || name === "Hex") {
      constructors.push(
        name + "(" + (name === "Hex" ? "Int32" : "ColorVar") + ")",
      );
      arms.push(name + "(v) => ctx.color(" + name + "(v),path)");
      continue;
    }
    const integer = name === "Integer" || name === "Px";
    constructors.push(name + "(" + (integer ? "Int32" : "Double") + ")");
    const tests = integer ? [] : ["v.is_finite()"];
    const lit = (x) => (integer ? x : x + ".0");
    const bounds = ranges.map(({ min, max }) =>
      [min !== null && "v >= " + lit(min), max !== null && "v <= " + lit(max)]
        .filter(Boolean)
        .join(" && "),
    );
    if (bounds.every(Boolean))
      tests.push("(" + bounds.map((b) => "(" + b + ")").join(" || ") + ")");
    // Intern only the literal operation. Enum dispatch stays nominal.
    const scalar = integer ? "Int32" : "Double";
    const key = JSON.stringify([scalar, tests, suffix[name]]);
    const checked = tests.length > 0;
    if (!formats.has(key)) {
      const fn = "format_literal_" + formats.size;
      formats.set(key, fn);
      code.push(
        "fn " + fn + "(v : " + scalar +
        (checked ? ", path : String, property : String) -> String raise Invalid { guard " +
          tests.join(" && ") +
          ' else { raise Invalid(path + ": " + property + " range") }\n'
          : ") -> String { ") +
        "v.to_string() + " + JSON.stringify(suffix[name]) + " }",
      );
    }
    arms.push(name + "(v) => " + formats.get(key) + "(v" +
      (checked ? ",path," + JSON.stringify(p.name) : "") + ")");
  }
  if (!isColor) {
    signature(p, r, constructors, arms);
    const dimensions = {
      Length: units.length, Percentage: units.percentage,
      Scalar: [...units.number, ...units.integer],
      Time: units.time, Angle: units.angle,
    };
    const kinds = Object.keys(dimensions).filter((k) =>
      dimensions[k].some((unit) => items.some((x) => !x.kw && x.name === unit)),
    );
    const math = kinds.length > 0;
    if (math) {
      const args = 'path + ": ' + p.name + '", [' + kinds.join(",") + ']';
      if (!colors) {
        constructors.push("Var(Variable)");
        arms.push("Var(v) => Expr::Var(v).emit(" + args + ")");
      }
      constructors.push("Calc(Expr)");
      arms.push("Calc(x) => x.emit(" + args + ",calc=true)");
      for (const op of ["Min", "Max", "Clamp"]) {
        // Keep existing keywords such as front-limit: max.
        if (constructors.includes(op)) continue;
        const clamp = op === "Clamp";
        constructors.push(op + (clamp ? "(Expr,Expr,Expr)" : "(Array[Expr])"));
        const node = op + (clamp ? "(a,b,c)" : "(xs)");
        arms.push(node + " => Expr::" + node + ".emit(" + args + ")");
      }
    }
    if (line) {
      assert(colors && math);
      constructors.push("Zero", "Paint(ColorValue)", "Transparent", "CurrentColor", "Hex8(UInt)");
      arms.push('Zero => "0"', 'Paint(c) => ctx.color(c,path)',
        'Transparent => "transparent"', 'CurrentColor => "currentColor"',
        'Hex8(v) => hex8(v)');
      const styles = items.filter(x=>x.kw && !["Hairline","Thin","Medium","Thick"].includes(x.name));
      code.push("fn " + type + "::part(self : " + type + ") -> LinePart { match self {\n" +
        styles.map(x=>x.name).join(" | ") + " => StrokeStyle\n" +
        "Hex(_) | Var(_) | Paint(_) | Transparent | CurrentColor | Hex8(_) => StrokeColor\n" +
        "_ => StrokeWidth\n} }");
    }
    if (anchor) {
      constructors.push("Named(Anchor)");
      arms.push("Named(a) => ctx.anchor_name(a,path)");
    }
    if (["Top","Right","Bottom","Left"].includes(rule)) {
      constructors.push("Anchor(AnchorSide)");
      arms.push("Anchor(side) => side.position(" + ["Top","Bottom"].includes(rule) + ",path)");
    }
    if (rule === "Transition") {
      constructors.push("On(Property,Duration)", "Timed(Property,Duration,Easing,Duration)");
      arms.push('On(p,d) => p.key() + " " + d.duration(path,false)',
        'Timed(p,d,e,t) => p.key() + " " + d.duration(path,false) + " " + e.timing() + " " + t.duration(path,true)');
    }
    if (images) {
      constructors.push("RepeatingLinearGradient(GradientDirection, Array[ColorStop])", "LinearGradient(GradientDirection, Array[ColorStop])",
        "RadialGradient(RadialShape, Array[Expr], Array[ColorStop])");
      arms.push("RepeatingLinearGradient(d,s) => ctx.image(RepeatingLinearGradient(d,s),path)",
        "LinearGradient(d,s) => ctx.image(LinearGradient(d,s),path)",
        "RadialGradient(d,a,s) => ctx.image(RadialGradient(d,a,s),path)");
    }
    if (paint) {
      constructors.push("Paint(ColorValue)");
      arms.push("Paint(c) => ctx.color(c,path)");
    }
    if (rule === "FontFamily") {
      constructors.push("Named(String)");
      arms.push("Named(v) => quoted(v)");
    }
    code.push("pub(all) enum " + type + " { " + constructors.join("; ") + " }");
    const raises = anchor || images || math || arms.some(
      (a) => a.includes(",path,") || a.includes("ctx.color"),
    );

    code.push(
      (typed ? "fn " : "pub fn ") +
        type +
        (anchor ? "::scoped_css(self : " : "::css(self : ") +
        type +
        (colors || anchor ? ",ctx : Context" : "") +
        (typed ? ", " + (raises ? "path" : "_path") + " : String" : "") +
        ") -> String" +
        (raises ? " raise Invalid" : "") +
        " { match self {\n" +
        arms.join("\n") +
        "\n} }",
    );
  }
  // Probe each literal constructor. Variable identity has separate integration tests.
  const values = items.filter((x) => x.kw || x.name !== "Var");
  for (const sample of values) {
    const num = Math.min(sample.max ?? Infinity, Math.max(1, sample.min ?? 1));
    const v =
      sample.name +
      (sample.kw
        ? ""
        : sample.name === "Hex"
          ? "(0x123456)"
          : sample.name === "Integer" || sample.name === "Px"
            ? "(" + num + ")"
            : "(" + num + ".0)");
    const mbt =
      rule +
      "(" +
      (r.list ? "[" + Array(r.list.min).fill(v).join(",") + "]" : v) +
      ")";
    if (sample === values[0]) examples.push(mbt);
    const token =
      sample.kw ??
      (sample.name === "Hex" ? "#123456" : num + suffix[sample.name]);
    samples.push({
      name: p.name,
      mbt,
      expected: r.list
        ? Array(r.list.min)
            .fill(token)
            .join(r.list.comma ? "," : " ")
        : token,
    });
  }
  return {
    ...base,
    rule,
    status: gaps.length ? "partial" : "keywords",
    value: arg,
    alternatives: items.length,
    ...(r.list ? { list: r.list } : {}),
    gaps,
  };
}
assert.equal(resolve(grammar.parse("left right?")).items[0].kw, "left");
assert(
  resolve(
    grammar.parse("<'padding'>"),
    new Set([props.get("padding")]),
  ).gaps[0].startsWith("cycle"),
);
assert.equal(props.size, properties.length);
for (const p of properties) {
  assert(/^-?[a-z][a-z0-9-]*$/.test(p.name), "Unexpected CSS property name "+p.name);
  assert(p.styleDeclaration.includes(p.name));
  if (p.syntax) parse(p);
  report.push(generate(p));
}
const keys = properties.map(p=>title(p.name));
assert.equal(new Set(keys).size, keys.length);
code.push("pub(all) enum Property { " + keys.join("; ") + " }",
  "fn Property::key(self : Property) -> String { match self {\n" +
  properties.map((p,i)=>keys[i]+" => "+JSON.stringify(p.name)).join("\n") + "\n} }");
const counts = {};
for (const r of report) counts[r.status] = (counts[r.status] ?? 0) + 1;
console.error(counts);
assert.equal(examples.length, counts.partial + counts.keywords);

if (process.argv[2] === "--families") {
  analyze();
} else if (process.argv[2] === "--probe") {
  const dir = fs.mkdtempSync("valueprobe");
  try {
    fs.writeFileSync(
      dir + "/moon.pkg",
      'import { "openlepus/ui/css" }\npkgtype(kind: "executable")\n',
    );
    fs.writeFileSync(
      dir + "/main.mbt",
      "fn main { let rules : @css.Style = [\n" +
        samples.map((x) => x.mbt).join(",\n") +
        '\n]\nprintln(@css.compile([("demo","a",rules)]))\nprintln(@css.compile([("card","b",[Position(Sticky),Height(Rem(2.5)),Overflow([Hidden,Auto]),TransitionDuration([Ms(120.0),S(0.25)])])]))\nprintln(@css.compile([("math","m",[Width(Calc((Percent(100) - Px(24)) / Number(2))),Height(Min([Vh(80),Px(640)])),FontSize(Clamp(Px(14),Vw(2),Rem(2))),Padding([Calc(Px(10) - Px(30))]),Margin([Max([Px(8),Px(3) * Number(4)])])])],optimize=true)) }',
    );
    const [css, card, math] = require("node:child_process")
      .execFileSync("moon", ["run", dir, "--target", "native"], {
        encoding: "utf8",
      })
      .trim().split(/\r?\n/);
    const declarations = css
      .slice(3, -1)
      .split(";")
      .map((x) => [x.slice(0, x.indexOf(":")), x.slice(x.indexOf(":") + 1)]);
    assert.equal(declarations.length, samples.length);
    declarations.forEach(([name, value], i) => {
      assert.equal(name, samples[i].name);
      assert.equal(value, samples[i].expected, samples[i].mbt);
    });
    async function probe() {
      const browser = await require("playwright-core").chromium.launch({
        channel: "chrome",
      });
      try {
        const page = await browser.newPage();
        await page.setContent('<style>html{font-size:16px}' + card + math + '</style><div class="b"></div><div style="width:400px"><div class="m"></div></div>');
        const computed = await page.locator(".b").evaluate(el => {
          const s = getComputedStyle(el);
          return [s.position, s.height, s.overflowX, s.overflowY, s.transitionDuration];
        });
        assert.deepEqual(computed, ["sticky", "40px", "hidden", "auto", "0.12s, 0.25s"]);
        for (const [width, height, font, box] of [
          [320, 500, "14px", "400px"],
          [900, 900, "18px", "640px"],
          [1800, 900, "32px", "640px"],
        ]) {
          await page.setViewportSize({ width, height });
          const actual = await page.locator(".m").evaluate((el) => {
            const s = getComputedStyle(el);
            return [s.width, s.height, s.fontSize, s.paddingLeft, s.marginTop];
          });
          assert.deepEqual(actual, ["188px", box, font, "0px", "12px"]);
        }
        const result = await page.evaluate(
          (rows) =>
            rows.map(([property, value]) => ({
              property,
              value,
              supported: CSS.supports(property, value),
              known: property in document.documentElement.style,
            })),
          declarations,
        );
        const known = result.filter((x) => x.known);
        console.log(
          browser.version(),
          result.length,
          "samples",
          result.filter((x) => x.supported).length,
          "accepted",
          known.length,
          "exposed",
          known.filter((x) => !x.supported).length,
          "exposed but rejected",
        );
        const accepted = new Set(
          result.filter((x) => x.supported).map((x) => x.property),
        );
        const exposed = new Set(known.map((x) => x.property));
        console.log(
          accepted.size,
          "properties with an accepted sample;",
          exposed.size,
          "exposed properties",
        );
        console.log(
          "No accepted sample among exposed properties:",
          [...exposed].filter((n) => !accepted.has(n)),
        );
      } finally {
        await browser.close();
      }
    }
    probe().catch((e) => {
      console.error(e);
      process.exitCode = 1;
    });
  } finally {
    fs.rmSync(dir, { recursive: true });
  }
} else {
  // Bound nesting in the JS backend's lowering of fallible match arms.
  const dispatch = [];
  const batch = 96;
  for (let i = 0; i < render.length; i += batch) {
    const arms = render.slice(i, i + batch);
    const names = arms.map(a => a.split("(")[0] + "(_)");
    const fn = "serialize_" + i;
    dispatch.push(names.join(" | ") + " => " + fn + "(rule,ctx,path)");
    code.push("fn " + fn + "(rule : StyleItem, ctx : Context, path : String) -> String raise Invalid { match rule {\n" +
      arms.join("\n") + '\n_ => raise Invalid(path + ": invalid serializer dispatch")\n} }');
  }
  function block(source, label, lines) {
    const start = "// BEGIN generated " + label,
      end = "// END generated " + label;
    assert.equal(source.split(start).length, 2);
    assert.equal(source.split(end).length, 2);
    return (
      source.split(start)[0] +
      start +
      "\n" +
      lines.join("\n") +
      "\n" +
      end +
      source.split(end)[1]
    );
  }
  fs.writeFileSync(
    "css/style.mbt",
    block(block(root, "properties", rules), "serializers", dispatch),
  );
  fs.writeFileSync("css/generated.mbt", code.join("\n\n") + "\n");
  fs.writeFileSync(
    "docs/properties.json",
    JSON.stringify({ version, counts, properties: report }, null, 2) + "\n",
  );
  fs.writeFileSync(
    "css/generated_wbtest.mbt",
    header +
      '\n\ntest "all generated declarations serialize" {\nlet rules : Style = [\n' +
      examples.join(",\n") +
      '\n]\nlet css = compile([("sample","a",rules)])\nassert_eq(css.split(";").collect().length(),' +
      rules.length +
      ")\n}\n",
  );
}
