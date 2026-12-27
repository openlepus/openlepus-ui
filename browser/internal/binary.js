// @field buffer
adapters["ui.binary"].buffer = size => new Uint8Array(size);
// @field set
adapters["ui.binary"].set = (data,index,value) => { data[index]=value; };
// @field binary
adapters["ui.binary"].binary = (request, data, timeout, limit, done) => {
  const controller = new AbortController();
  const r = resource([done], () => { clearTimeout(timer); controller.abort() });
  const timer = timeout > 0 ? setTimeout(()=>controller.abort(),timeout) : undefined;
  async function read() {
    const response = await fetch(request.url, {
      method:request.method, headers:request.headers, cache:"no-store", redirect:"error",
      signal:controller.signal, body:/^(GET|HEAD)$/i.test(request.method) ? undefined : data,
    });
    const reader = response.body?.getReader();
    if(!reader) return [response.status,new Uint8Array()];
    const out = new Uint8Array(limit);
    let offset = 0;
    try {
      while(r.active) {
        const part = await reader.read();
        if(part.done) break;
        if(part.value.length > limit-offset) return [response.status,new Uint8Array()];
        out.set(part.value,offset);
        offset += part.value.length;
      }
      return [response.status,out.subarray(0,offset)];
    } finally { reader.releaseLock() }
  }
  read().catch(()=>[0,new Uint8Array()]).then(result=>{
    const callback = r.callbacks[0];
    r.release();
    callback?.(...result);
  });
  return r;
};
