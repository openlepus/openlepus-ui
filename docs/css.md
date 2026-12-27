# Typed CSS

The typed CSS package is part of the Apache-2.0 licensed OpenLepus UI module. Import `openlepus/ui/css` in an author package.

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
moon run tools/css --target native -- build .local/site --data-theme --optimize examples/theme examples/ports examples/dhcp
moon run tools/css --target native -- check .local/site --data-theme --optimize examples/theme examples/ports examples/dhcp
```

Maintainers use `npm ci --ignore-scripts` and `tools/generate.sh` to regenerate from Webref and CSSTree. Review the [coverage report](properties.json), generated declarations, checks and public interfaces together. See [Webref](Webref-LICENSE) and [CSSTree](CSSTree-LICENSE) licensing.

## Native consumer API

Import `"openlepus/ui/compiler" @build` in a native build package. From the
author module root, call `@build.palette("examples/palette", "examples/theme")`
to generate theme references and
`@build.styles(".local/site", ["examples/theme", "examples/ports"], optimize=true)`
to generate CSS and classes. Use `check=true` to verify an existing output.
The compiler invokes the MoonBit SDK. Serialize generation within one checkout
because the temporary runner package has a fixed name. The CLI examples above
are for maintainers working from a repository checkout.
