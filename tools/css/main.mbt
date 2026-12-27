///|
async fn main {
  let args = @env.args()
  guard args.length() >= 4 && (args[1] == "build" || args[1] == "check") else {
    fail(
      "Usage: css build|check OUTPUT [--data-theme] [--optimize] STYLE_PACKAGE ...",
    )
  }
  let output = args[2]
  let inputs = args[3:].to_owned()
  let manual = inputs.contains("--data-theme")
  let optimize = inputs.contains("--optimize")
  let packages = inputs.filter(p => p != "--data-theme" && p != "--optimize")
  @build.styles(
    output,
    packages,
    check=args[1] == "check",
    data_theme=manual,
    optimize~,
  )
}
