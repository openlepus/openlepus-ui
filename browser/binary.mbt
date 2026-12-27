///|
pub fn buffer(size : Int32) -> Buffer = "ui.binary" "buffer"

///|
pub fn Buffer::set_byte(self : Buffer, index : Int32, value : Int32) -> Unit = "ui.binary" "set"

///|
pub fn Request::binary(
  self : Request,
  body : Buffer,
  timeout_ms : Int32,
  max_bytes : Int32,
  done : (Int32, Buffer) -> Unit,
) -> Resource = "ui.binary" "binary"
