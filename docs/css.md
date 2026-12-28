# Styling components with Luna

Starting with the 0.2 development branch, import `mizchi/luna/x/css` directly.
Add `mizchi/luna` to the consumer module when authoring styles. The repository
uses 0.26.7. There is no additional CSS generator or registry to install.

```moonbit
let panel = @css.compose([
  @design.stack(12),
  @css.create([
    @css.rule(@css.Property::Padding, "12px 16px"),
    @css.rule_on(":hover", @css.Property::Background, "var(--soft)"),
    @css.rule_media("max-width:800px", @css.Property::Gap, "8px"),
  ]),
])
let view : @html.Node[String] = Element(Section, [Inline(panel)], [Text("Status")])
let styles : @html.StyleRegistry = { entries: [] }
let body = @html.render([view.lower(styles)])
let css = @design.theme + styles.compile()
```

Lower all trees that share an asset before calling `compile()`. It calls
Luna's `stylesheet` with the collected styles. Each element composes its
inline declarations through Luna before receiving the class list. Keep
dynamic values out of these static rules. For variables, use a stylesheet
and reference the variable in the value string.

## Migration from 0.1

Remove imports of `openlepus/ui/css` and the generated property constructors.
Pass a Luna `Style` to `Inline` or a component's `style` argument. Replace
`SheetRule` lists and palette arguments with trusted stylesheet text.
Use `Sheet(@design.theme + @design.file_rules)` for a standalone file
picker. Use the same strings alongside the generated CSS for external
stylesheets. Scope contextual selectors with explicit semantic classes.
Never interpolate user input into CSS.

Luna orders atomic declarations independently of source order. For a
shorthand and a competing longhand, express the result once, such as
`padding:12px 12px 12px 16px`. Keep order-sensitive fallbacks in a regular
stylesheet. See [the upstream report](https://github.com/mizchi/luna.mbt/pull/158).

The [showcase](../examples/showcase) compares one shared stylesheet with
individual style output across locales. The [browser fixture](../tests/fixtures/styles)
exercises focus, hover, responsive layouts and dark mode.
