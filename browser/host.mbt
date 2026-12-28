///|
#external
pub type Resource

///|
pub fn Resource::release(self : Resource) -> Unit = "host" "release"

///|
/// Own host callbacks until completion, replacement or page suspension.
#external
pub type Scope

///|
pub fn Scope::new() -> Scope = "host" "scope"

///|
pub fn Scope::keep(self : Scope, resource : Resource) -> Unit = "host" "keep"

///|
/// Register a disposer, such as the stop function returned by observe.
pub fn Scope::on_clear(self : Scope, stop : () -> Unit) -> Unit = "host" "on_clear"

///|
pub fn Scope::clear(self : Scope) -> Unit = "host" "clear"

///|
pub fn page(hide : (Bool) -> Unit, restore : () -> Unit) -> Resource = "host" "page"

///|
pub fn timer(ms : Int32, callback : () -> Unit) -> Resource = "host" "timer"

///|
pub fn monotonic() -> Double = "host" "monotonic"

///|
pub fn Node::copy(self : Node, done : (Bool) -> Unit) -> Resource = "host" "copy"

///|
pub fn Node::valid(self : Node) -> Bool = "host" "valid"

///|
pub fn Node::action(self : Node) -> String = "host" "action"

///|
pub fn events(
  path : String,
  receive : (String) -> Unit,
  failed : () -> Unit,
) -> Resource = "host" "events"

///|
#external
pub type File

///|
#external
pub type Buffer

///|
pub fn Node::file(self : Node) -> File = "host" "file"

///|
pub fn File::name(self : File) -> String = "host" "fileName"

///|
pub fn File::size(self : File) -> Int32 = "host" "fileSize"

///|
pub fn File::read(
  self : File,
  start : Int32,
  end : Int32,
  done : (Buffer) -> Unit,
) -> Resource = "host" "read"

///|
pub fn Buffer::byte(self : Buffer, i : Int32) -> Int32 = "host" "byte"

///|
pub fn Buffer::size(self : Buffer) -> Int32 = "host" "bufferSize"

///|
fn Node::file_drop(self : Node, drag : (Bool) -> Unit) -> Resource = "host" "fileDrop"
