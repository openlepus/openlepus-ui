// A scope owns listeners on nodes and other EventTargets. Keep handles in
// the caller, so removing a subtree never leaves an ID cache behind.
export function createDOM({listen, root = document}) {
  const element = id => root.getElementById(id);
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
  function remove(node) {
    releaseBindings(node);
    node.remove();
  }
  function clear(node) {
    for (const child of node.children) releaseBindings(child);
    node.replaceChildren();
  }
  return {
    element, bindEvent, remove, clear,
    dispose: () => releaseBindings(),
    clone: template => template.content.cloneNode(true),
    text(node, value) {
      if (node.textContent === value) return;
      if (node.childElementCount) clear(node);
      node.textContent = value;
    },
    attr(node, name, value) {
      if (value == null) node.removeAttribute(name);
      else node.setAttribute(name, value);
    },
  };
}
