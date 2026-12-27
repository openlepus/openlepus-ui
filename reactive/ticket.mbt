///|
priv struct Ticket {
  generation : Int32
  pending : Bool
}

///|
fn idle() -> Ticket where {
  proof_ensure: next => next.generation == 0 && !next.pending,
} {
  { generation: 0, pending: false, }
}

///|
fn Ticket::begin(
  self : Ticket,
) -> Ticket where {
  proof_require: self.generation >= 0 && self.generation < 2147483647,
  proof_ensure: next => {
    next.pending &&
    next.generation == self.generation + 1 &&
    next.generation > self.generation
  },
} {
  { generation: self.generation + 1, pending: true, }
}

///|
fn Ticket::cancel(
  self : Ticket,
) -> Ticket where {
  proof_ensure: next => !next.pending && next.generation == self.generation,
} {
  { generation: self.generation, pending: false, }
}

///|
fn Ticket::finish(
  self : Ticket,
  incoming : Int32,
) -> Ticket where {
  proof_ensure: next => next.generation == self.generation,
  proof_ensure: next => {
    next.pending == (self.pending && self.generation != incoming)
  },
  proof_ensure: next => self.generation != incoming || !next.pending,
} {
  if self.generation == incoming {
    self.cancel()
  } else {
    self
  }
}

///|
fn Ticket::issue(self : Ticket) -> Ticket {
  guard self.generation >= 0 && self.generation < 2147483647 else {
    abort("ticket space exhausted")
  }
  self.begin()
}

///|
fn Ticket::accepts(
  self : Ticket,
  incoming : Int32,
) -> Bool where {
  proof_ensure: accepted => {
    accepted == (self.pending && self.generation == incoming)
  },
} {
  self.pending && !self.finish(incoming).pending
}
