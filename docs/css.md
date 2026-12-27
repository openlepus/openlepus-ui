# Typed CSS

The CSS sources, generation tools and examples were adapted from the Apache-2.0 OpenLepus Spiro project at b29dc50aa6e49b3f15b761f4ab43e3711859ae38. The module is now `openlepus/ui`. Import `openlepus/ui/css` in an author package.

```moonbit
pub let panel : @css.Style = [
  Display(Flex),
  Padding([Px(12), Px(16)]),
]
```

Use an exported style for a generated class. Combine reusable fragments by spreading them into the final style. Use explicit stylesheet inclusion when order matters. A separate consumer can use generated references without linking the compiler.

Run from the repository root with the CI toolchain.

```sh
moon test css --target wasm-gc
moon run tools/css.mbtx build .local/site --data-theme --optimize examples/theme examples/ports examples/dhcp
moon run tools/css.mbtx check .local/site --data-theme --optimize examples/theme examples/ports examples/dhcp
```

Maintainers use `npm ci --ignore-scripts` and `moon run tools/specgen.mbtx` to regenerate from Webref and CSSTree. Review the [coverage report](properties.json), generated declarations, checks and public interfaces together. See [Webref](Webref-LICENSE) and [CSSTree](CSSTree-LICENSE) licensing.
