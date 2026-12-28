///|
#external
pub type Resource

///|
#module("openlepus-ui-host")
pub extern "js" fn Resource::release(self : Resource) -> Unit = "host_release"

///|
/// Own host callbacks until completion, replacement or page suspension.
#external
pub type Scope

///|
#module("openlepus-ui-host")
pub extern "js" fn Scope::new() -> Scope = "host_scope"

///|
#module("openlepus-ui-host")
pub extern "js" fn Scope::keep(self : Scope, resource : Resource) -> Unit = "host_keep"

///|
/// Register a disposer, such as the stop function returned by observe.
#module("openlepus-ui-host")
pub extern "js" fn Scope::on_clear(self : Scope, stop : () -> Unit) -> Unit = "host_on_clear"

///|
#module("openlepus-ui-host")
pub extern "js" fn Scope::clear(self : Scope) -> Unit = "host_clear"

///|
#module("openlepus-ui-host")
pub extern "js" fn page(
  hide : (Bool) -> Unit,
  restore : () -> Unit,
) -> Resource = "host_page"

///|
#module("openlepus-ui-host")
pub extern "js" fn timer(ms : Int32, callback : () -> Unit) -> Resource = "host_timer"

///|
#module("openlepus-ui-host")
pub extern "js" fn monotonic() -> Double = "host_monotonic"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::copy(self : Node, done : (Bool) -> Unit) -> Resource = "host_copy"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::valid(self : Node) -> Bool = "host_valid"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::action(self : Node) -> String = "host_action"

///|
#module("openlepus-ui-host")
pub extern "js" fn events(
  path : String,
  receive : (String) -> Unit,
  failed : () -> Unit,
) -> Resource = "host_events"

///|
#external
pub type File

///|
#external
pub type Buffer

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::file(self : Node) -> File = "host_file"

///|
#module("openlepus-ui-host")
pub extern "js" fn File::name(self : File) -> String = "host_fileName"

///|
#module("openlepus-ui-host")
pub extern "js" fn File::size(self : File) -> Int32 = "host_fileSize"

///|
#module("openlepus-ui-host")
pub extern "js" fn File::read(
  self : File,
  start : Int32,
  end : Int32,
  done : (Buffer) -> Unit,
) -> Resource = "host_read"

///|
#module("openlepus-ui-host")
pub extern "js" fn Buffer::byte(self : Buffer, i : Int32) -> Int32 = "host_byte"

///|
#module("openlepus-ui-host")
pub extern "js" fn Buffer::size(self : Buffer) -> Int32 = "host_bufferSize"

///|
#module("openlepus-ui-host")
extern "js" fn Node::file_drop(self : Node, drag : (Bool) -> Unit) -> Resource = "host_fileDrop"

///|
#module("openlepus-ui-host")
pub extern "js" fn buffer(size : Int32) -> Buffer = "ui_binary_buffer"

///|
#module("openlepus-ui-host")
pub extern "js" fn Buffer::set_byte(
  self : Buffer,
  index : Int32,
  value : Int32,
) -> Unit = "ui_binary_set"

///|
#module("openlepus-ui-host")
pub extern "js" fn Request::binary(
  self : Request,
  body : Buffer,
  timeout_ms : Int32,
  max_bytes : Int32,
  done : (Int32, Buffer) -> Unit,
) -> Resource = "ui_binary_binary"

///|
#external
pub type Node

///|
#external
pub type Event

///|
#module("openlepus-ui-host")
pub extern "js" fn select(selector : String) -> Node = "ui_nodes_select"

///|
#module("openlepus-ui-host")
pub extern "js" fn by_id(id : String) -> Node = "host_by_id"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::exists(self : Node) -> Bool = "ui_nodes_Node_exists"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::find(self : Node, selector : String) -> Node = "ui_nodes_Node_find"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::closest(self : Node, selector : String) -> Node = "ui_nodes_Node_closest"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::matches(self : Node, selector : String) -> Bool = "ui_nodes_Node_matches"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::contains(self : Node, node : Node) -> Bool = "ui_nodes_Node_contains"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::at(
  self : Node,
  selector : String,
  index : Int32,
) -> Node = "ui_nodes_Node_at"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::count(self : Node, selector : String) -> Int32 = "ui_nodes_Node_count"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::clone_template(self : Node) -> Node = "ui_nodes_Node_clone_template"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::append(self : Node, child : Node) -> Unit = "ui_nodes_Node_append"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::clear(self : Node) -> Unit = "ui_nodes_Node_clear"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::remove(self : Node) -> Unit = "ui_nodes_Node_remove"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::replace(self : Node, replacement : Node) -> Unit = "ui_nodes_Node_replace"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::text(self : Node) -> String = "ui_nodes_Node_text"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::set_text(self : Node, text : String) -> Unit = "ui_nodes_Node_set_text"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::attr(self : Node, name : String) -> String = "ui_nodes_Node_attr"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::has_attr(self : Node, name : String) -> Bool = "ui_nodes_Node_has_attr"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::set_attr(
  self : Node,
  name : String,
  value : String,
) -> Unit = "ui_nodes_Node_set_attr"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::remove_attr(self : Node, name : String) -> Unit = "ui_nodes_Node_remove_attr"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::toggle(
  self : Node,
  name : String,
  active : Bool,
) -> Unit = "ui_nodes_Node_toggle"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::value(self : Node) -> String = "ui_nodes_Node_value"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::set_value(self : Node, value : String) -> Unit = "ui_nodes_Node_set_value"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::focus(self : Node) -> Unit = "ui_nodes_Node_focus"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::active(self : Node) -> Bool = "ui_nodes_Node_active"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::dialog(self : Node, open : Bool) -> Unit = "ui_nodes_Node_dialog"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::scroll_top(self : Node) -> Double = "ui_nodes_Node_scroll_top"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::scroll_to(self : Node, top : Double) -> Unit = "ui_nodes_Node_scroll_to"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::left(self : Node) -> Double = "ui_nodes_Node_left"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::top(self : Node) -> Double = "ui_nodes_Node_top"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::width(self : Node) -> Double = "ui_nodes_Node_width"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::height(self : Node) -> Double = "ui_nodes_Node_height"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::capture(self : Node, pointer_id : Int32) -> Unit = "ui_nodes_Node_capture"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::listen(
  self : Node,
  event : String,
  callback : (Event) -> Unit,
) -> Resource = "host_Node_listen"

///|
#module("openlepus-ui-host")
pub extern "js" fn on_window(
  event : String,
  callback : (Event) -> Unit,
) -> Resource = "ui_nodes_on_window"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::target(self : Event) -> Node = "ui_nodes_Event_target"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::key(self : Event) -> String = "ui_nodes_Event_key"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::x(self : Event) -> Double = "ui_nodes_Event_x"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::y(self : Event) -> Double = "ui_nodes_Event_y"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::pointer_id(self : Event) -> Int32 = "ui_nodes_Event_pointer_id"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::delta_y(self : Event) -> Double = "ui_nodes_Event_delta_y"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::prevent(self : Event) -> Unit = "ui_nodes_Event_prevent"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::stop(self : Event) -> Unit = "ui_nodes_Event_stop"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::svg_x(self : Event, svg : Node) -> Double = "ui_nodes_Event_svg_x"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::svg_y(self : Event, svg : Node) -> Double = "ui_nodes_Event_svg_y"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::parent(self : Node) -> Node = "ui_nodes_Node_parent"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::toggle_attr(
  self : Node,
  name : String,
  enabled : Bool,
) -> Unit = "ui_nodes_Node_toggle_attr"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::center(self : Node) -> Unit = "ui_nodes_Node_center"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::checked(self : Node) -> Bool = "ui_nodes_Node_checked"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::set_checked(self : Node, enabled : Bool) -> Unit = "ui_nodes_Node_set_checked"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::child(self : Node, index : Int32) -> Node = "ui_nodes_Node_child"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::next(self : Node) -> Node = "ui_nodes_Node_next"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::length(self : Node) -> Int32 = "ui_nodes_Node_length"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::clone(self : Node, deep : Bool) -> Node = "ui_nodes_Node_clone"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::mount(self : Node, template : Node) -> Unit = "ui_nodes_Node_mount"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::activate(self : Node) -> Unit = "ui_nodes_Node_activate"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::progress(self : Node, percent : Int32) -> Unit = "ui_nodes_Node_progress"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::scroll_start(self : Node) -> Unit = "ui_nodes_Node_scroll_start"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::reset_scroll(self : Node) -> Unit = "ui_nodes_Node_reset_scroll"

///|
#module("openlepus-ui-host")
pub extern "js" fn Node::href(self : Node) -> String = "ui_nodes_Node_href"

///|
#module("openlepus-ui-host")
pub extern "js" fn Event::pointer_type(self : Event) -> String = "ui_nodes_Event_pointer_type"

///|
#module("openlepus-ui-host")
pub extern "js" fn each(selector : String, callback : (Node) -> Unit) -> Unit = "ui_nodes_each"

///|
#module("openlepus-ui-host")
pub extern "js" fn frame(callback : (Double) -> Unit) -> Resource = "ui_platform_frame"

///|
#module("openlepus-ui-host")
pub extern "js" fn load_local(key : String, fallback : String) -> String = "ui_platform_load_local"

///|
#module("openlepus-ui-host")
pub extern "js" fn save_local(key : String, value : String) -> Bool = "ui_platform_save_local"

///|
#module("openlepus-ui-host")
pub extern "js" fn remove_local(key : String) -> Bool = "ui_platform_remove_local"

///|
#module("openlepus-ui-host")
pub extern "js" fn cookie(value : String) -> Unit = "ui_platform_cookie"

///|
#module("openlepus-ui-host")
pub extern "js" fn language() -> String = "ui_platform_language"

///|
#module("openlepus-ui-host")
pub extern "js" fn set_language(lang : String, dir : String) -> Unit = "ui_platform_set_language"

///|
#module("openlepus-ui-host")
pub extern "js" fn hash() -> String = "ui_platform_hash"

///|
#module("openlepus-ui-host")
pub extern "js" fn set_hash(value : String) -> Unit = "ui_platform_set_hash"

///|
#module("openlepus-ui-host")
pub extern "js" fn navigate(url : String) -> Unit = "ui_platform_navigate"

///|
#module("openlepus-ui-host")
pub extern "js" fn reload() -> Unit = "ui_platform_reload"

///|
#module("openlepus-ui-host")
pub extern "js" fn scroll_to(x : Double, y : Double) -> Unit = "ui_platform_scroll_to"

///|
#module("openlepus-ui-host")
pub extern "js" fn encode(text : String) -> String = "ui_platform_encode"

///|
#module("openlepus-ui-host")
pub extern "js" fn now() -> Double = "ui_platform_now"

///|
#module("openlepus-ui-host")
pub extern "js" fn timestamp(epoch_ms : Double, locale : String) -> String = "ui_platform_timestamp"

///|
#module("openlepus-ui-host")
pub extern "js" fn publish(event : String, detail : String) -> Unit = "ui_platform_publish"

///|
#module("openlepus-ui-host")
pub extern "js" fn subscribe(
  event : String,
  callback : (String) -> Unit,
) -> Resource = "ui_platform_subscribe"

///|
#module("openlepus-ui-host")
pub extern "js" fn matches_media(query : String) -> Bool = "ui_platform_matches_media"

///|
#module("openlepus-ui-host")
pub extern "js" fn on_media(
  query : String,
  callback : (Bool) -> Unit,
) -> Resource = "ui_platform_on_media"

///|
#module("openlepus-ui-host")
pub extern "js" fn uuid() -> String = "ui_platform_uuid"

///|
#module("openlepus-ui-host")
pub extern "js" fn hostname() -> String = "ui_platform_hostname"

///|
#module("openlepus-ui-host")
pub extern "js" fn origin() -> String = "ui_platform_origin"

///|
#module("openlepus-ui-host")
pub extern "js" fn query(key : String) -> String = "ui_platform_query"

///|
#module("openlepus-ui-host")
pub extern "js" fn preferred_language() -> String = "ui_platform_preferred_language"

///|
#module("openlepus-ui-host")
pub extern "js" fn replace_location(url : String) -> Unit = "ui_platform_replace_location"

///|
#module("openlepus-ui-host")
pub extern "js" fn viewport_height() -> Double = "ui_platform_viewport_height"

///|
#module("openlepus-ui-host")
pub extern "js" fn resolve_url(path : String, base : String) -> String = "ui_platform_resolve_url"

///|
#module("openlepus-ui-host")
pub extern "js" fn format_time(instant : Double) -> String = "ui_platform_format_time"

///|
#module("openlepus-ui-host")
pub extern "js" fn format_count(decimal : String) -> String = "ui_platform_format_count"

///|
/// Swap the alternate text emitted by HTML serialization, including templates.
#module("openlepus-ui-host")
pub extern "js" fn swap_language(lang : String, dir : String) -> Bool = "ui_platform_swap_language"

///|
#module("openlepus-ui-host")
pub extern "js" fn probe_image(
  url : String,
  timeout_ms : Int32,
  done : (Bool) -> Unit,
) -> Resource = "ui_platform_probe_image"

///|
/// Start a named child in the current entry group. Release cancels pending startup.
#module("openlepus-ui-host")
pub extern "js" fn load(
  name : String,
  timeout_ms : Int32,
  done : (Bool) -> Unit,
) -> Resource = "ui_loader_load"

///|
#external
pub type Request

///|
#external
pub type Response

///|
#module("openlepus-ui-host")
pub extern "js" fn request(verb : String, url : String) -> Request = "ui_http_request"

///|
#module("openlepus-ui-host")
pub extern "js" fn Request::header(
  self : Request,
  name : String,
  value : String,
) -> Unit = "ui_http_Request_header"

///|
#module("openlepus-ui-host")
pub extern "js" fn Response::status(self : Response) -> Int32 = "ui_http_Response_status"

///|
#module("openlepus-ui-host")
pub extern "js" fn Response::header(self : Response, name : String) -> String = "ui_http_Response_header"

///|
#module("openlepus-ui-host")
pub extern "js" fn Request::send(
  self : Request,
  body : String,
  timeout_ms : Int32,
  max_bytes : Int32,
  done : (Response, String, Bool) -> Unit,
) -> Resource = "ui_http_Request_send"

///|
#module("openlepus-ui-host")
pub extern "js" fn Request::stream(
  self : Request,
  body : String,
  timeout_ms : Int32,
  accept : (Response) -> Bool,
  chunk : (String) -> Unit,
  done : (Response, Bool) -> Unit,
) -> Resource = "ui_http_Request_stream"

///|
#module("openlepus-ui-host")
pub extern "js" fn Request::upload(
  self : Request,
  file : File,
  timeout_ms : Int32,
  progress : (Double, Double) -> Unit,
  receive : (Response, String, Bool) -> Unit,
) -> Resource = "ui_upload_Request_upload"
