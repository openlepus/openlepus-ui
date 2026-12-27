///|
/// Start a named child in the current entry group. Release cancels pending startup.
pub fn load(
  name : String,
  timeout_ms : Int32,
  done : (Bool) -> Unit,
) -> Resource = "ui.loader" "load"
