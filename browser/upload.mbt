///|
pub fn Request::upload(
  self : Request,
  file : File,
  timeout_ms : Int32,
  progress : (Double, Double) -> Unit,
  receive : (Response, String, Bool) -> Unit,
) -> Resource = "ui.upload" "Request_upload"
