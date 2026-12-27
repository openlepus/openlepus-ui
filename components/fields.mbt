///|
/// A field has one identity in the generated page and in the live projection.
/// The product owns localization, comparison of source values and DOM writes.
pub(all) struct Field[K, S, V] {
  id : K
  select : (S) -> V
  tag : @html.Tag
  attrs : Array[@html.Attribute[K]]
}

///|
pub fn[K, S, V] field(
  id : K,
  select : (S) -> V,
  tag~ : @html.Tag = Span,
  attrs~ : Array[@html.Attribute[K]] = [],
) -> Field[K, S, V] {
  { id, select, tag, attrs, }
}

///|
/// Build the static text slot. Its identity always comes from the binding.
pub fn[K, S, V] Field::node(
  self : Field[K, S, V],
  placeholder? : String,
) -> @html.Node[K] {
  let attrs : Array[@html.Attribute[K]] = [Id(self.id)]
  for attr in self.attrs {
    if !(attr is Id(_)) {
      attrs.push(attr)
    }
  }
  Element(
    self.tag,
    attrs,
    match placeholder {
      Some(text) => [Text(text)]
      None => []
    },
  )
}

///|
/// One subscription can deliver several fields. Keep only the last selected
/// values. A missing snapshot clears the comparison without changing the DOM.
pub fn[K, S, V : Eq] bindings(
  fields : Array[Field[K, S, V]],
  write : (K, V) -> Unit,
) -> (S?) -> Unit {
  let last : Array[V?] = Array::make(fields.length(), None)
  fn(sample) {
    for i, field in fields {
      guard sample is Some(s) else {
        last[i] = None
        continue
      }
      let next = (field.select)(s)
      if last[i] is Some(v) && v == next {
        continue
      }
      last[i] = Some(next)
      write(field.id, next)
    }
  }
}

///|
/// A bounded, positional editor. The DOM retains the draft between plan
/// changes. Items are compacted after removal. Use stable keys for sorted data.
struct Rows[T] {
  limit : Int32
  size : @signals.Signal[Int32]
  trim : (Int32) -> Unit
  read : (Int32) -> T
  write : (Int32, T) -> Unit
}

///|
pub fn[T] rows(
  limit : Int32,
  trim~ : (Int32) -> Unit,
  read~ : (Int32) -> T,
  write~ : (Int32, T) -> Unit,
) -> Rows[T] {
  { limit: limit.max(0), size: @signals.signal(0), trim, read, write, }
}

///|
pub fn[T] Rows::length(self : Rows[T]) -> Int32 {
  self.size.get()
}

///|
pub fn[T] Rows::full(self : Rows[T]) -> Bool {
  self.size.get() >= self.limit
}

///|
pub fn[T] Rows::draft(self : Rows[T]) -> Array[T] {
  Array::makei(self.size.peek(), self.read)
}

///|
pub fn[T] Rows::add(self : Rows[T], create : (Int32) -> Unit) -> Int32? {
  guard self.size.peek() < self.limit else { return None }
  let i = self.size.peek()
  create(i)
  self.size.set(i + 1)
  Some(i)
}

///|
pub fn[T] Rows::load(
  self : Rows[T],
  items : Array[T],
  create~ : (Int32) -> Unit,
) -> Unit {
  let n = items.length().min(self.limit)
  let previous = self.size.peek()
  if n < previous {
    (self.trim)(n)
  }
  for i in previous..<n {
    create(i)
  }
  for i in 0..<n {
    (self.write)(i, items[i])
  }
  self.size.set(n)
}

///|
/// Compact the affected suffix. The caller chooses focus for a removed tail.
pub fn[T] Rows::remove(self : Rows[T], index : Int32) -> Bool {
  guard index >= 0 && index < self.size.peek() else { return false }
  for i in index..<(self.size.peek() - 1) {
    (self.write)(i, (self.read)(i + 1))
  }
  let n = self.size.peek() - 1
  (self.trim)(n)
  self.size.set(n)
  true
}

///|
/// Observe one source and write only changed fields. On gaps, invalidate the
/// cache without overwriting displayed values unless a fallback was supplied.
pub fn[K, S : Eq, V : Eq] observe(
  fields : Array[Field[K, S, V]],
  read : () -> S?,
  write : (K, V) -> Unit,
  fallback? : S,
) -> () -> Unit {
  let paint = bindings(fields, write)
  @reactive.observe(read, s => paint(Some(s)), gap=() => paint(fallback))
}
