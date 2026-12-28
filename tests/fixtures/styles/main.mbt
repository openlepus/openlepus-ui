///|
fn main {
  let panel = @css.create([
    @css.rule("display", "flex"),
    @css.rule("padding", "12px 12px 12px 16px"),
    @css.rule_on(":hover", "padding", "8px"),
  ])
  let system = @css.create([@css.rule("display", "grid")])
  let address = @css.create([
    @css.rule("overflow-wrap", "anywhere"),
    @css.rule("color", "#3543e9"),
    @css.rule_media("prefers-color-scheme:dark", "color", "#95adff"),
  ])
  let card = @css.create([
    @css.rule("display", "flex"),
    @css.rule("flex-direction", "column"),
    @css.rule("gap", "12px"),
    @css.rule("width", "100%"),
    @css.rule("box-sizing", "border-box"),
    @css.rule("padding", "12px 16px"),
    @css.rule("background", "#fff"),
    @css.rule_on(":focus", "padding-left", "20px"),
    @css.rule_media("max-width:800px", "gap", "8px"),
    @css.rule_media("prefers-color-scheme:dark", "background", "#101925"),
  ])
  let all = [panel, system, address, card]
  for item in all {
    println(@css.attrs([item]).class_name)
  }
  println(@css.stylesheet(all))
  let box = @css.create([
    @css.rule("display", "grid"),
    @css.rule("width", "200px"),
    @css.rule("grid-template-columns", "repeat(2,minmax(0,1fr))"),
    @css.rule("transform", "translateY(-50%) rotate(180deg)"),
    @css.rule(
      "background", "linear-gradient(to right,#123 1px,transparent 1px) 0 0 / 12.5% 100%,#ff000080",
    ),
    @css.rule("border", "1px solid currentColor"),
    @css.rule("border-top", "0"),
    @css.rule("font", "14px/1.5 \"Example Sans\",system-ui,sans-serif"),
    @css.rule("padding-bottom", "max(32px,env(safe-area-inset-bottom))"),
    @css.rule("filter", "brightness(0) invert(1)"),
    @css.rule(
      "box-shadow", "0 0 0 4px color-mix(in srgb,currentColor 14%,transparent)",
    ),
    @css.rule_on("::before", "content", "\"</style>\""),
  ])
  let anchor = @css.create([
    @css.rule("top", "calc(var(--offset) + 4px)"),
    @css.rule("anchor-name", "--a0"),
    @css.rule("transition", "background-color 150ms,transform 200ms"),
    @css.rule("-webkit-font-smoothing", "antialiased"),
    @css.rule(
      "background-image", "repeating-linear-gradient(to right,currentColor 0 4px,transparent 4px 8px)",
    ),
  ])
  for item in [box, anchor] {
    println(@css.attrs([item]).class_name)
  }
  println(@css.stylesheet([box, anchor]))
}
