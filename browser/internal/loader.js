// @field load
adapters["ui.loader"].load = (name, timeout, callback) => {
  const controller = new AbortController();
  const r = resource([callback], () => {clearTimeout(timer); controller.abort()});
  const timer = timeout > 0 ? setTimeout(() => controller.abort(),timeout) : undefined;
  instantiate(name,controller.signal).then(()=>!controller.signal.aborted,()=>false).then(ok=>{
    const done = r.callbacks[0];
    r.release();
    done?.(ok);
  });
  return r;
};
