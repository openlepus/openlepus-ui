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
  mut ticket : Ticket
  mut abort : (() -> Unit)?
}

///|
pub fn Query::new() -> Query {
  { ticket: idle(), abort: None, }
}

///|
pub fn Query::cancel(self : Query) -> Unit {
  self.ticket = self.ticket.cancel()
  let previous = self.abort
  self.abort = None
  if previous is Some(stop) {
    stop()
  }
}

///|
pub fn Query::begin(self : Query, abort : () -> Unit) -> Int32 {
  let previous = self.abort
  let next = self.ticket.issue()
  self.ticket = next
  self.abort = Some(abort)
  if previous is Some(stop) {
    stop()
  }
  next.generation
}

///|
pub fn Query::finish(self : Query, ticket : Int32) -> Bool {
  guard self.ticket.accepts(ticket) else { return false }
  self.ticket = self.ticket.cancel()
  self.abort = None
  true
}
