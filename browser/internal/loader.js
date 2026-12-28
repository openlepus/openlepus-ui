import {resource} from "./host.js";

// Child modules are self-contained. Fetch first so disposal also cancels a
// stalled response and a failed load never poisons the browser module cache.
export function ui_loader_load(name, timeout, callback) {
  const controller = new AbortController();
  const r = resource([callback], () => {
    clearTimeout(timer);
    controller.abort();
  });
  function finish(ok) {
    const done = r.callbacks[0];
    r.release();
    done?.(ok);
  }
  const timer = timeout > 0 ? setTimeout(() => finish(false), timeout) : undefined;
  async function load() {
    const asset = document.getElementsByName("ui-module-" + name)[0];
    if (!asset) return false;
    const response = await fetch(asset.content, {
      signal: controller.signal, mode: "same-origin", redirect: "error"
    });
    if (!response.ok) return false;
    const data = await response.blob();
    if (!r.active) return false;
    const url = URL.createObjectURL(data);
    try {
      const entry = await import(url);
      if (!r.active) return false;
      entry.start();
      return true;
    } finally {
      URL.revokeObjectURL(url);
    }
  }
  load().then(finish, () => finish(false));
  return r;
}
