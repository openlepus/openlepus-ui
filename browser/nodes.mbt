///|
#external
pub type Node

///|
#external
pub type Event

///|
pub fn select(selector : String) -> Node = "ui.nodes" "select"

///|
pub fn by_id(id : String) -> Node = "host" "by_id"

///|
pub fn Node::exists(self : Node) -> Bool = "ui.nodes" "Node_exists"

///|
pub fn Node::find(self : Node, selector : String) -> Node = "ui.nodes" "Node_find"

///|
pub fn Node::closest(self : Node, selector : String) -> Node = "ui.nodes" "Node_closest"

///|
pub fn Node::matches(self : Node, selector : String) -> Bool = "ui.nodes" "Node_matches"

///|
pub fn Node::contains(self : Node, node : Node) -> Bool = "ui.nodes" "Node_contains"

///|
pub fn Node::at(self : Node, selector : String, index : Int32) -> Node = "ui.nodes" "Node_at"

///|
pub fn Node::count(self : Node, selector : String) -> Int32 = "ui.nodes" "Node_count"

///|
pub fn Node::clone_template(self : Node) -> Node = "ui.nodes" "Node_clone_template"

///|
pub fn Node::append(self : Node, child : Node) -> Unit = "ui.nodes" "Node_append"

///|
pub fn Node::clear(self : Node) -> Unit = "ui.nodes" "Node_clear"

///|
pub fn Node::remove(self : Node) -> Unit = "ui.nodes" "Node_remove"

///|
pub fn Node::replace(self : Node, replacement : Node) -> Unit = "ui.nodes" "Node_replace"

///|
pub fn Node::text(self : Node) -> String = "ui.nodes" "Node_text"

///|
pub fn Node::set_text(self : Node, text : String) -> Unit = "ui.nodes" "Node_set_text"

///|
pub fn Node::attr(self : Node, name : String) -> String = "ui.nodes" "Node_attr"

///|
pub fn Node::has_attr(self : Node, name : String) -> Bool = "ui.nodes" "Node_has_attr"

///|
pub fn Node::set_attr(self : Node, name : String, value : String) -> Unit = "ui.nodes" "Node_set_attr"

///|
pub fn Node::remove_attr(self : Node, name : String) -> Unit = "ui.nodes" "Node_remove_attr"

///|
pub fn Node::toggle(self : Node, name : String, active : Bool) -> Unit = "ui.nodes" "Node_toggle"

///|
pub fn Node::value(self : Node) -> String = "ui.nodes" "Node_value"

///|
pub fn Node::set_value(self : Node, value : String) -> Unit = "ui.nodes" "Node_set_value"

///|
pub fn Node::focus(self : Node) -> Unit = "ui.nodes" "Node_focus"

///|
pub fn Node::active(self : Node) -> Bool = "ui.nodes" "Node_active"

///|
pub fn Node::dialog(self : Node, open : Bool) -> Unit = "ui.nodes" "Node_dialog"

///|
pub fn Node::scroll_top(self : Node) -> Double = "ui.nodes" "Node_scroll_top"

///|
pub fn Node::scroll_to(self : Node, top : Double) -> Unit = "ui.nodes" "Node_scroll_to"

///|
pub fn Node::left(self : Node) -> Double = "ui.nodes" "Node_left"

///|
pub fn Node::top(self : Node) -> Double = "ui.nodes" "Node_top"

///|
pub fn Node::width(self : Node) -> Double = "ui.nodes" "Node_width"

///|
pub fn Node::height(self : Node) -> Double = "ui.nodes" "Node_height"

///|
pub fn Node::capture(self : Node, pointer_id : Int32) -> Unit = "ui.nodes" "Node_capture"

///|
pub fn Node::listen(
  self : Node,
  event : String,
  callback : (Event) -> Unit,
) -> Resource = "host" "Node_listen"

///|
pub fn on_window(event : String, callback : (Event) -> Unit) -> Resource = "ui.nodes" "on_window"

///|
pub fn Event::target(self : Event) -> Node = "ui.nodes" "Event_target"

///|
pub fn Event::key(self : Event) -> String = "ui.nodes" "Event_key"

///|
pub fn Event::x(self : Event) -> Double = "ui.nodes" "Event_x"

///|
pub fn Event::y(self : Event) -> Double = "ui.nodes" "Event_y"

///|
pub fn Event::pointer_id(self : Event) -> Int32 = "ui.nodes" "Event_pointer_id"

///|
pub fn Event::delta_y(self : Event) -> Double = "ui.nodes" "Event_delta_y"

///|
pub fn Event::prevent(self : Event) -> Unit = "ui.nodes" "Event_prevent"

///|
pub fn Event::stop(self : Event) -> Unit = "ui.nodes" "Event_stop"

///|
pub fn Event::svg_x(self : Event, svg : Node) -> Double = "ui.nodes" "Event_svg_x"

///|
pub fn Event::svg_y(self : Event, svg : Node) -> Double = "ui.nodes" "Event_svg_y"

///|
pub fn Node::parent(self : Node) -> Node = "ui.nodes" "Node_parent"

///|
pub fn Node::toggle_attr(self : Node, name : String, enabled : Bool) -> Unit = "ui.nodes" "Node_toggle_attr"

///|
pub fn Node::center(self : Node) -> Unit = "ui.nodes" "Node_center"

///|
pub fn Node::checked(self : Node) -> Bool = "ui.nodes" "Node_checked"

///|
pub fn Node::set_checked(self : Node, enabled : Bool) -> Unit = "ui.nodes" "Node_set_checked"

///|
pub fn Node::child(self : Node, index : Int32) -> Node = "ui.nodes" "Node_child"

///|
pub fn Node::next(self : Node) -> Node = "ui.nodes" "Node_next"

///|
pub fn Node::length(self : Node) -> Int32 = "ui.nodes" "Node_length"

///|
pub fn Node::clone(self : Node, deep : Bool) -> Node = "ui.nodes" "Node_clone"

///|
pub fn Node::mount(self : Node, template : Node) -> Unit = "ui.nodes" "Node_mount"

///|
pub fn Node::activate(self : Node) -> Unit = "ui.nodes" "Node_activate"

///|
pub fn Node::progress(self : Node, percent : Int32) -> Unit = "ui.nodes" "Node_progress"

///|
pub fn Node::scroll_start(self : Node) -> Unit = "ui.nodes" "Node_scroll_start"

///|
pub fn Node::reset_scroll(self : Node) -> Unit = "ui.nodes" "Node_reset_scroll"

///|
pub fn Node::href(self : Node) -> String = "ui.nodes" "Node_href"

///|
pub fn Event::pointer_type(self : Event) -> String = "ui.nodes" "Event_pointer_type"

///|
pub fn each(selector : String, callback : (Node) -> Unit) -> Unit = "ui.nodes" "each"
