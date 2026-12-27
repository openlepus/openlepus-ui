// The Wasm-GC externref stored in a closure must be non-null. Missing
// node and file handles use false, checked by exists() or size().
const el = id => document.getElementById(id);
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

export function listen(target, type, callback, prevent = false) {
  const r = resource([callback], () => target.removeEventListener(type, listener));
  const listener = event => {
    if (!r.active) return;
    if (prevent) event.preventDefault();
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
  // @field clear
  clear(scope) {
    for (const entry of scope) entry.release();
    scope.clear();
  },
  // @field on
  on(id, type, prevent, callback) {
    return listen(el(id), type, () => callback(), prevent);
  },
  // @field onForm
  onForm(id, callback) { return listen(el(id).form, "submit", () => callback(), true); },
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
  copy(id, done) {
    const r = resource([done]);
    Promise.resolve().then(() => navigator.clipboard.writeText(el(id).textContent)).then(() => true, () => false).then(ok => {
      const callback = r.callbacks[0];
      r.release();
      callback?.(ok);
    });
    return r;
  },
  // @field has
  has: id => !!el(id),
  // @field value
  value: id => el(id).value,
  // @field checked
  checked: id => el(id).checked,
  // @field setChecked
  setChecked: (id, value) => { el(id).checked = value; },
  // @field isDisabled
  isDisabled: id => el(id).disabled,
  // @field disabled
  disabled: (id, value) => { if (el(id)) el(id).disabled = value; },
  // @field valid
  valid: id => el(id).reportValidity(),
  // @field action
  action: id => el(id).form.action,
  // @field file
  file: id => el(id).files[0] ?? false,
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

// @legacy
export function channel(name) {
  return {
    availability(callback) { return listen(document, name, e => callback(e.detail)); },
    setAvailability(detail) { document.dispatchEvent(new CustomEvent(name, {detail})); },
  };
}

export const transfer = {
  language: () => document.documentElement.lang,
  text: (id, value) => { el(id).textContent = value; },
  progress(id, percent) {
    const bar = el(id);
    bar.hidden = percent < 0;
    if (percent >= 0) bar.value = percent / 100;
  },
  status(selector, state, text) {
    const node = document.querySelector(selector);
    node.dataset.state = state;
    node.textContent = text;
  },
  removeForm(id) { el(id)?.form.remove(); },
  activate(id) {
    const template = el(id);
    if (template) template.replaceWith(template.content);
  },
  revealLink(selector) {
    const sibling = document.querySelector(selector);
    sibling.hidden = false;
    return sibling.href;
  },
};
