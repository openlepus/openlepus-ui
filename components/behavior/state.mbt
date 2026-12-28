///|
pub(all) struct Picker[T] {
  name : T
  dragging : Bool
}

///|
pub(all) enum FileEvent[T] {
  Drag(Bool)
  Choose(T)
}

///|
pub fn[T : Eq] Picker::next(
  self : Picker[T],
  event : FileEvent[T],
) -> Picker[T] where {
  proof_ensure: after => picker_step(self, event, after),
} {
  match event {
    Drag(dragging) => { name: self.name, dragging, }
    Choose(name) =>
      if !self.dragging && self.name == name {
        self
      } else {
        { name, dragging: false, }
      }
  }
}

///|
pub(all) struct Edit {
  length : Int32
  focus : Int32
}

///|
///|
pub fn edit(
  length : Int32,
  capacity : Int32,
  remove : Int32?,
) -> Edit? where {
  proof_ensure: result => valid_edit(length, capacity, remove, result),
} {
  if length < 0 || length > capacity {
    None
  } else {
    match remove {
      None =>
        if length < capacity {
          Some({ length: length + 1, focus: length, })
        } else {
          None
        }
      Some(i) =>
        if i >= 0 && i < length {
          Some({ length: length - 1, focus: i, })
        } else {
          None
        }
    }
  }
}
