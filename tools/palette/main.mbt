///|
async fn main {
  let args = @env.args()
  guard args.length() == 3 else {
    fail("Usage: palette AUTHOR_PACKAGE OUTPUT_PACKAGE")
  }
  let path = args[1]
  let dest = args[2]
  @build.palette(path, dest)
}
