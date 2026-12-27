// Adapted from OpenLepus dashboard bindings under Apache-2.0.
export function createDOM({host, listen, languageButton, onLanguage, direction}) {
  const element = id => document.getElementById(id);
  const language = () => document.documentElement.lang;
  const bindings = new Map();
  function bindEvent(target, type, callback, prevent = false) {
    let events = bindings.get(target);
    if (!events) bindings.set(target, events = new Map());
    events.get(type)?.release();
    events.set(type, listen(target, type, callback, prevent));
  }
  function releaseBindings(root) {
    for (const [target, events] of bindings) {
      if (!root || root === target || (target instanceof Node && root.contains(target))) {
        for (const binding of events.values()) binding.release();
        bindings.delete(target);
      }
    }
  }
  // Alternate text ships with its owning element. Only swap text nodes and
  // display attributes, including the templates used for future rows.
  function languageBindings(root, bindings) {
    for (const node of root.querySelectorAll("*")) {
      if (node instanceof HTMLTemplateElement && !languageBindings(node.content, bindings)) return null;
      for (const attr of node.attributes) {
        if (!attr.name.startsWith("data-l-")) continue;
        const key = attr.name.slice(7);
        const target = /^\d+$/.test(key) ? node.childNodes[Number(key)] :
          ["aria-label","aria-valuetext","title","content"].includes(key) && node.getAttributeNode(key);
        if (!target || ![Node.TEXT_NODE, Node.ATTRIBUTE_NODE].includes(target.nodeType)) return null;
        bindings.push([target, attr]);
      }
    }
    return bindings;
  }

  function formats() {
    return {
      time: new Intl.DateTimeFormat(language(), {
        hour: "2-digit", minute: "2-digit", second: "2-digit", hourCycle: "h23",
      }),
      count: new Intl.NumberFormat(language()),
    };
  }
  let format = formats();

  function bindLanguage(changed) {
    const button = element(languageButton);
    bindEvent(button, "mousedown", () => {}, true);
    bindEvent(button, "click", changed);
  }

  function swapLanguage(next) {
    const bindings = languageBindings(document, []);
    if (!bindings?.length) return false;
    const active = document.activeElement;
    const top = active.getBoundingClientRect().top;
    for (const [target, alternate] of bindings) {
      const original = target.nodeValue;
      target.nodeValue = alternate.value;
      alternate.value = original;
    }
    document.documentElement.lang = next;
    format = formats();
    if (active !== document.body) scrollBy(0, active.getBoundingClientRect().top - top);
    if (direction) document.documentElement.dir = direction(next);
    onLanguage?.(next);
    return true;
  }

  let page;
  const timers = new Map();
  const browser = {
    language, bindLanguage, swapLanguage,
    value: host.value,
    setValue(id, value) { element(id).value = value; },
    checked: host.checked,
    setChecked: host.setChecked,
    disabled: host.disabled,
    readOnly(id, value) { element(id).readOnly = value; },
    focus(id) { element(id).focus(); },
    writeProgress(id, percent) {
      const bar = element(id);
      bar.hidden = percent < 0;
      if (percent >= 0) bar.value = percent / 100;
    },
    writeTable(id, rows, source) {
      const region = element(id);
      const table = (source ? element(source) : region.nextElementSibling).content.firstElementChild.cloneNode(true);
      const body = table.tBodies[0];
      const prototype = body.rows[0];
      const cell = prototype.cells[0];
      body.replaceChildren();
      for (const cells of rows) {
        const row = prototype.cloneNode(false);
        for (const value of cells) {
          const td = cell.cloneNode(false);
          td.textContent = value;
          row.append(td);
        }
        body.append(row);
      }
      region.replaceChildren(table);
      region.scrollTop = region.scrollLeft = 0;
    },
    labelTable(id, label, columns) {
      const table = element(id).querySelector("table");
      table.setAttribute("aria-label", label);
      const header = table.tHead.rows[0];
      columns.forEach((name, index) => {
        const cell = header.cells[index] ?? header.cells[0].cloneNode(false);
        cell.scope = "col";
        cell.textContent = name;
        if (!cell.parentNode) header.append(cell);
      });
    },
    scrolled(id, reset) {
      const list = element(id);
      if (reset) list.scrollTop = 0;
      return list.scrollTop > 0;
    },
    has: host.has,
    text(id, value) {
      const node = element(id);
      // Once Wasm owns this field, static labels must never replace live data.
      node.removeAttribute("data-l-0");
      if (node.textContent !== value) node.textContent = value;
    },
    attr(id, key, value) {
      const node = element(id);
      if (key === "aria-valuetext") node.removeAttribute("data-l-" + key);
      node.setAttribute(key, value);
    },
    enable(id) { element(id).disabled = false; },
    onChange(id, action) { bindEvent(element(id), "change", action); },
    onClick(id, action) { bindEvent(element(id), "click", action); },
    revealControlled(id) {
      const toggle = element(id);
      const panel = element(toggle.getAttribute("aria-controls"));
      if (panel.getBoundingClientRect().bottom > innerHeight)
        toggle.scrollIntoView({block:"start"});
    },
    onToggle(id, changed) {
      const node = element(id);
      bindEvent(node, "toggle", () => changed(node.open));
      // Browser history may restore an open disclosure before Wasm starts.
      if (node.open) changed(true);
    },
    trimRows(id, count) {
      const list = element(id);
      while (list.childElementCount > count) {
        releaseBindings(list.lastElementChild);
        list.lastElementChild.remove();
      }
    },
    appendTemplate(list, template, slots) {
      const rows = element(list);
      const index = rows.childElementCount;
      const row = element(template).content.firstElementChild.cloneNode(true);
      for (const {selector, position = 0, id, event, action} of slots) {
        const field = row.querySelectorAll(selector)[position];
        field.id = id;
        if (event) bindEvent(field, event, () => action(index));
      }
      rows.appendChild(row);
    },
    rowData(id, index, key, state) {
      const row = element(id).children[index];
      if (row.dataset[key] !== state) row.dataset[key] = state;
    },
    writeRow(id, template, index, ...values) {
      const list = element(id);
      const row = list.children[index] ??
        list.appendChild(element(template).content.firstElementChild.cloneNode(true));
      values.forEach((value, i) => {
        const cell = row.children[i];
        if (cell.textContent !== value) cell.textContent = value;
      });
    },
    load(key) { try { return localStorage.getItem(key) ?? ""; } catch { return ""; } },
    save(key, value) { try { localStorage.setItem(key, value); } catch {} },
    systemTheme(changed) {
      const scheme = matchMedia("(prefers-color-scheme: dark)");
      changed(scheme.matches);
      bindEvent(scheme, "change", event => changed(event.matches));
    },
    clockMs: Date.now,
    localTime: ms => format.time.format(ms),
    localCount: n => format.count.format(n),
    bindTap(id, select, key) {
      const plot = element(id);
      // A tap selects. Starting a vertical scroll must not pause the chart.
      bindEvent(plot, "click", event => {
        const { left, width } = plot.getBoundingClientRect();
        select(Math.max(0, Math.min(1, (event.clientX - left) / width)));
      });
      bindEvent(plot, "keydown", event => {
        if (key(event.key)) event.preventDefault();
      });
    },
    onData(key, action) {
      document.querySelectorAll("[data-" + key + "]").forEach(button => {
        bindEvent(button, "click", () => action(button.dataset[key]));
      });
    },
    bindPointer(id, inspect, leave, key) {
      const plot = element(id);
      function at(event) {
        const { left, width } = plot.getBoundingClientRect();
        inspect(Math.max(0, Math.min(1, (event.clientX - left) / width)));
      }
      bindEvent(plot, "pointermove", at);
      bindEvent(plot, "pointerdown", at);
      bindEvent(plot, "pointerleave", event => { if (event.pointerType !== "touch") leave(); });
      bindEvent(plot, "blur", () => leave());
      bindEvent(plot, "keydown", event => {
        if (key(event.key)) event.preventDefault();
      });
    },
    bind(hide, restore) {
      page?.release();
      page = host.page(persisted => {
        hide();
        for (const timer of timers.values()) timer.release();
        timers.clear();
        if (!persisted) releaseBindings();
      }, restore);
    },
    schedule(name, token, ms, callback) {
      timers.get(name)?.release();
      timers.delete(name);
      if (ms > 0) timers.set(name, host.timer(ms, () => {
        timers.delete(name);
        callback(token);
      }));
    },
    cancelTimer(name) {
      timers.get(name)?.release();
      timers.delete(name);
    },
    meta(name) {
      return document.getElementsByName(name)[0]?.content ?? "";
    },
    dispose() {
      page?.release();
      releaseBindings();
      for (const timer of timers.values()) timer.release();
      timers.clear();
    }
  };
  return browser;
}
