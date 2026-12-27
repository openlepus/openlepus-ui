///|
/// Each resource owns its own tracker. The product validates server identifiers.
priv enum Receipt {
  Unlinked
  Linked(String)
}

///|
struct Follow {
  resource : String
  mut ticket : Ticket
  mut receipt : Receipt
}

///|
pub fn Follow::new(resource : String) -> Follow {
  { resource, ticket: idle(), receipt: Unlinked, }
}

///|
/// Only an explicit action may begin an operation. Reconnecting never calls send.
pub fn[T] Follow::command(
  self : Follow,
  request : T,
  send : (T, Int32) -> Unit,
) -> Unit {
  self.ticket = self.ticket.issue()
  self.receipt = Unlinked
  send(request, self.ticket.generation)
}

///|
pub fn Follow::ack(self : Follow, ticket : Int32, id : String?) -> Bool {
  guard self.ticket.accepts(ticket) else { return false }
  self.ticket = self.ticket.cancel()
  self.receipt = match id {
    Some(value) if !value.is_empty() => Linked(value)
    _ => Unlinked
  }
  true
}

///|
/// Re-evaluate the caller's bounded journal on both receipt and projection changes.
/// Preserve producer order. No evidence implies no outcome.
pub fn[T] Follow::related(
  self : Follow,
  rows : Array[T],
  identify : (T) -> (String, String?),
) -> Array[T] {
  guard self.receipt is Linked(id) else { return [] }
  rows.filter(row => identify(row) == (self.resource, Some(id)))
}
