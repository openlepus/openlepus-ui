///|
pub fn frame(callback : (Double) -> Unit) -> Resource = "ui.platform" "frame"

///|
pub fn load_local(key : String, fallback : String) -> String = "ui.platform" "load_local"

///|
pub fn save_local(key : String, value : String) -> Bool = "ui.platform" "save_local"

///|
pub fn remove_local(key : String) -> Bool = "ui.platform" "remove_local"

///|
pub fn cookie(value : String) -> Unit = "ui.platform" "cookie"

///|
pub fn language() -> String = "ui.platform" "language"

///|
pub fn set_language(lang : String, dir : String) -> Unit = "ui.platform" "set_language"

///|
pub fn hash() -> String = "ui.platform" "hash"

///|
pub fn set_hash(value : String) -> Unit = "ui.platform" "set_hash"

///|
pub fn navigate(url : String) -> Unit = "ui.platform" "navigate"

///|
pub fn reload() -> Unit = "ui.platform" "reload"

///|
pub fn scroll_to(x : Double, y : Double) -> Unit = "ui.platform" "scroll_to"

///|
pub fn encode(text : String) -> String = "ui.platform" "encode"

///|
pub fn now() -> Double = "ui.platform" "now"

///|
pub fn timestamp(epoch_ms : Double, locale : String) -> String = "ui.platform" "timestamp"

///|
pub fn publish(event : String, detail : String) -> Unit = "ui.platform" "publish"

///|
pub fn subscribe(event : String, callback : (String) -> Unit) -> Resource = "ui.platform" "subscribe"

///|
pub fn matches_media(query : String) -> Bool = "ui.platform" "matches_media"

///|
pub fn on_media(query : String, callback : (Bool) -> Unit) -> Resource = "ui.platform" "on_media"
