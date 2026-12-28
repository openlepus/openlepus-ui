const assert = require("node:assert/strict")
const fs = require("node:fs")

module.exports = (fixture, lines) => {
  if (!process.env.UI_COVERAGE) return
  const trace = lines.join("\n") + "\n"
  // The executable flushes at startup and the probe flushes again after events.
  assert.match(trace, /"openlepus\/ui\/browser\$/)
  assert.equal(lines.filter(line => line === "----- END MOONBIT COVERAGE -----").length, 2)
  assert.equal(lines.at(-1), "----- END MOONBIT COVERAGE -----")
  fs.writeFileSync(`_build/moonbit_coverage_${fixture}.txt`, trace)
}
