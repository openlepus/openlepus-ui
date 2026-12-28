const path = require("node:path")
const esbuild = require("esbuild")
module.exports = name => esbuild.buildSync({
  entryPoints: [`_build/js/release/build/tests/fixtures/${name}/${name}.js`],
  bundle: true, format: "iife", write: false,
  alias: {
    fixture: path.resolve("tests/fixtures/hooks.js"),
    "openlepus-ui-host": path.resolve("tests/fixtures/observe.js")
  }
}).outputFiles[0].text
