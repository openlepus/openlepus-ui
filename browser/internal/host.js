// The Wasm-GC externref stored in a closure must be non-null. Missing
// node and file handles use false, checked by exists() or size().
export const closureImports = { make_closure: (fn, environment) => fn.bind(null, environment) };

// Release drops callbacks before cancelling host work. Queued events and
// late promises use the same empty cell, so they cannot retain or call Wasm.
export function resource(callbacks, cancel = () => {}) {
  return {
    callbacks, active: true,
    release() {
      if (!this.active) return;
      this.active = false;
      this.callbacks = [];
      cancel();
    },
  };
}

export function listen(target, type, callback) {
  const r = resource([callback], () => target.removeEventListener(type, listener));
  const listener = event => {
    if (!r.active) return;
    r.callbacks[0](event);
  };
  target.addEventListener(type, listener);
  return r;
}

export const host = {
  // @field release
  release: r => r.release(),
  // @field scope
  scope: () => new Set(),
  // @field keep
  keep(scope, r) {
    for (const entry of scope) if (!entry.active) scope.delete(entry);
    scope.add(r);
  },
  // @field on_clear
  on_clear(scope, stop) {
    scope.add(resource([], stop));
  },
  // @field clear
  clear(scope) {
    const entries = Array.from(scope);
    scope.clear();
    for (const entry of entries) entry.release();
  },
  // @field by_id
  by_id: id => document.getElementById(id) ?? false,
  // @field Node_listen
  Node_listen: listen,
  // @field page
  page(hide, restore) {
    const r = resource([hide, restore], () => {
      window.removeEventListener("pagehide", hidden);
      window.removeEventListener("pageshow", shown);
    });
    const hidden = event => {
      r.callbacks[0]?.(event.persisted);
      if (!event.persisted) r.release();
    };
    const shown = event => { if (event.persisted) r.callbacks[1]?.(); };
    window.addEventListener("pagehide", hidden);
    window.addEventListener("pageshow", shown);
    return r;
  },
  // @field timer
  timer(ms, callback) {
    const r = resource([callback], () => clearTimeout(timer));
    const timer = setTimeout(() => {
      const done = r.callbacks[0];
      r.release();
      done?.();
    }, ms);
    return r;
  },
  // @field monotonic
  monotonic: () => performance.now(),
  // @field copy
  copy(node, done) {
    const r = resource([done]);
    Promise.resolve().then(() => navigator.clipboard.writeText(node.textContent)).then(() => true, () => false).then(ok => {
      const callback = r.callbacks[0];
      r.release();
      callback?.(ok);
    });
    return r;
  },
  // @field valid
  valid: node => node.reportValidity(),
  // @field action
  action: node => node.form?.action ?? "",
  // @field file
  file: node => node.files?.[0] ?? false,
  // @field fileName
  fileName: file => file?.name ?? "",
  // @field fileSize
  fileSize: file => Math.min(file?.size ?? 0, 2147483647),
  // @field byte
  byte: (buffer, i) => buffer[i],
  // @field read
  read(file, start, end, done) {
    if (!file) {
      const missing = resource([done]);
      queueMicrotask(() => {
        const callback = missing.callbacks[0];
        missing.release();
        callback?.(new Uint8Array());
      });
      return missing;
    }
    const r = resource([done]);
    file.slice(start, end).arrayBuffer().then(bytes => {
      const callback = r.callbacks[0];
      r.release();
      callback?.(new Uint8Array(bytes));
    }, () => {
      const callback = r.callbacks[0];
      r.release();
      callback?.(new Uint8Array());
    });
    return r;
  },
  // @field bufferSize
  bufferSize: buffer => buffer.length,
  // @field events
  events(path, receive, failed) {
    let source;
    const r = resource([receive, failed], () => {
      if (source) { source.onmessage = source.onerror = null; source.close(); }
    });
    try {
      source = new EventSource(path);
      source.onmessage = event => r.callbacks[0]?.(event.data);
      source.onerror = () => r.callbacks[1]?.();
    } catch { queueMicrotask(() => r.callbacks[1]?.()); }
    return r;
  },
  // @end
};
