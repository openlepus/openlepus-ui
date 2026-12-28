import {resource, listen} from "./host.js";
function sendFile(request, file, timeout, progress, receive) {
  const xhr = new XMLHttpRequest();
  const r = resource([progress,receive], () => {
    xhr.upload.onprogress = xhr.onprogress = xhr.onloadend = null;
    if (xhr.readyState !== XMLHttpRequest.DONE) xhr.abort();
  });
  function report(final) {
    const callback = r.callbacks[1];
    if (final) r.release();
    callback?.(xhr, xhr.responseText, final);
  }
  xhr.open(request.method, request.url);
  xhr.timeout = timeout;
  request.headers.forEach((v,k)=>xhr.setRequestHeader(k,v));
  xhr.upload.onprogress = e => r.callbacks[0]?.(e.loaded,e.total);
  xhr.onprogress = () => report(false);
  xhr.onloadend = () => report(true);
  xhr.send(file);
  return r;
}
export const ui_upload_Request_upload = (a, b, c, d, e) => sendFile(a,b,c,d,e);
