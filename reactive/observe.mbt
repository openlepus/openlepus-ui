///|
/// Select from an application-owned projection. None invalidates the baseline.
pub fn[T : Eq] observe(
  read : () -> T?,
  display : (T) -> Unit,
  gap~ : () -> Unit,
) -> () -> Unit {
  @signals.watch_immediate(read, (value, _) => {
    match value {
      Some(current) => display(current)
      None => gap()
    }
  })
}

///|
/// Invalidate before aborting. Even a synchronous completion is then stale.
struct Query {
  mut generation : Int32
  mut abort : (() -> Unit)?
}

///|
pub fn Query::new() -> Query {
  { generation: 0, abort: None, }
}

///|
pub fn Query::cancel(self : Query) -> Unit {
  self.generation += 1
  let previous = self.abort
  self.abort = None
  if previous is Some(stop) {
    stop()
  }
}

///|
pub fn Query::begin(self : Query, abort : () -> Unit) -> Int32 {
  self.cancel()
  self.abort = Some(abort)
  self.generation
}

///|
pub fn Query::finish(self : Query, ticket : Int32) -> Bool {
  guard self.generation == ticket && self.abort is Some(_) else { return false }
  self.abort = None
  true
}
