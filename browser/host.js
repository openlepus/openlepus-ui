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
  release: r => r.release(),
  scope: () => new Set(),
  keep(scope, r) {
    for (const entry of scope) if (!entry.active) scope.delete(entry);
    scope.add(r);
  },
  clear(scope) {
    for (const entry of scope) entry.release();
    scope.clear();
  },
  on(id, type, prevent, callback) {
    return listen(el(id), type, () => callback(), prevent);
  },
  onForm(id, callback) { return listen(el(id).form, "submit", () => callback(), true); },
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
  timer(ms, callback) {
    const r = resource([callback], () => clearTimeout(timer));
    const timer = setTimeout(() => {
      const done = r.callbacks[0];
      r.release();
      done?.();
    }, ms);
    return r;
  },
  monotonic: () => performance.now(),
  copy(id, done) {
    const r = resource([done]);
    Promise.resolve().then(() => navigator.clipboard.writeText(el(id).textContent)).then(() => true, () => false).then(ok => {
      const callback = r.callbacks[0];
      r.release();
      callback?.(ok);
    });
    return r;
  },
  has: id => !!el(id),
  value: id => el(id).value,
  checked: id => el(id).checked,
  setChecked: (id, value) => { el(id).checked = value; },
  isDisabled: id => el(id).disabled,
  disabled: (id, value) => { if (el(id)) el(id).disabled = value; },
  valid: id => el(id).reportValidity(),
  action: id => el(id).form.action,
  file: id => el(id).files[0] ?? null,
  fileName: file => file?.name ?? "",
  fileSize: file => Math.min(file?.size ?? 0, 2147483647),
  byte: (buffer, i) => buffer[i],
  read(file, start, end, done) {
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
  bufferSize: buffer => buffer.length,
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
};

export function channel(name) {
  return {
    availability(callback) { return listen(document, name, e => callback(e.detail)); },
    setAvailability(detail) { document.dispatchEvent(new CustomEvent(name, {detail})); },
  };
}

export const transfer = {
  language: () => document.documentElement.lang,
  english: () => document.documentElement.lang === "en",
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
  revealNext(id) {
    const sibling = el(id).nextElementSibling;
    sibling.hidden = false;
    return sibling.href;
  },
};
