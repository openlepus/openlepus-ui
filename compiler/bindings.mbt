///|
/// Convert a constructor name into a static DOM identifier at build time.
/// Consecutive uppercase letters form a single run.
pub fn binding_name(symbol : String) -> String raise {
  guard !symbol.is_empty() else { fail("Empty binding name") }
  let out = StringBuilder()
  let mut boundary = false
  for c in symbol {
    match c {
      'A'..<='Z' => {
        if boundary {
          out.write_char('-')
        }
        boundary = false
      }
      'a'..<='z' | '0'..<='9' => boundary = true
      _ => fail("Invalid binding name: " + symbol)
    }
    out.write_char(c)
  }
  out.to_string().to_lower()
}
