function readResponse(request, body, timeout, limit, accept, chunk, done) {
  const controller = new AbortController();
  const r = resource([accept, chunk, done], () => {
    clearTimeout(timer);
    controller.abort();
  });
  const timer = timeout > 0 ? setTimeout(() => controller.abort(), timeout) : undefined;
  const options = {
    method: request.method, headers:request.headers, signal:controller.signal,
    cache:"no-store", redirect:"error"
  };
  if (!/^(GET|HEAD)$/i.test(request.method)) options.body = body;
  async function read() {
    let response = Response.error(), text = "", size = 0;
    try {
      response = await fetch(request.url, options);
      if (!r.active || (r.callbacks[0] && !r.callbacks[0](response))) return [response,"",false];
      if (response.body) {
        const reader = response.body.getReader();
        const decoder = new TextDecoder("utf-8", {fatal:true});
        try {
          while (r.active) {
            const part = await reader.read();
            if (!r.active) break;
            if (part.done) { decoder.decode(); break; }
            if (!r.callbacks[1]) {
              size += part.value.byteLength;
              if (size > limit) return [response,"",false];
              text += decoder.decode(part.value, {stream:true});
            } else {
              for (let i=0; i<part.value.length && r.active; i+=32768) {
                const s=decoder.decode(part.value.subarray(i,i+32768),{stream:true});
                if(s) r.callbacks[1](s);
              }
            }
          }
        } finally { reader.releaseLock(); }
      }
      return [response,text,true];
    } catch { return [response,"",false]; }
  }
  read().then(result=>{
    const complete = r.callbacks[2];
    r.release();
    complete?.(...result);
  });
  return r;
}
// @field request
adapters["ui.http"].request = (a, b) => ({method:a,url:b,headers:new Headers()});
// @field Request_header
adapters["ui.http"].Request_header = (a, b, c) => a.headers.set(b,c);
// @field Response_status
adapters["ui.http"].Response_status = (a) => a.status;
// @field Response_header
adapters["ui.http"].Response_header = (a, b) => a.getResponseHeader ? a.getResponseHeader(b) ?? "" : a.headers.get(b) ?? "";
// @field Request_send
adapters["ui.http"].Request_send = (a, b, c, d, e) => readResponse(a,b,c,d,null,null,e);
// @field Request_stream
adapters["ui.http"].Request_stream = (a, b, c, d, e, f) => readResponse(a,b,c,0,d,e,(res,_,ok)=>f(res,ok));
