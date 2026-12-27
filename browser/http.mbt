///|
#external
pub type Request

///|
#external
pub type Response

///|
pub fn request(verb : String, url : String) -> Request = "ui.http" "request"

///|
pub fn Request::header(self : Request, name : String, value : String) -> Unit = "ui.http" "Request_header"

///|
pub fn Response::status(self : Response) -> Int32 = "ui.http" "Response_status"

///|
pub fn Response::header(self : Response, name : String) -> String = "ui.http" "Response_header"

///|
pub fn Request::send(
  self : Request,
  body : String,
  timeout_ms : Int32,
  max_bytes : Int32,
  done : (Response, String, Bool) -> Unit,
) -> Resource = "ui.http" "Request_send"

///|
pub fn Request::stream(
  self : Request,
  body : String,
  timeout_ms : Int32,
  accept : (Response) -> Bool,
  chunk : (String) -> Unit,
  done : (Response, Bool) -> Unit,
) -> Resource = "ui.http" "Request_stream"
