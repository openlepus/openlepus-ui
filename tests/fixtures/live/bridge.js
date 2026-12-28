import {host, closureImports} from "../../../browser/internal/host.js";
// Host receives decoded changes from the product's existing feed.
export async function bind(bytes, root = document, count = () => {}, refresh = () => {}) {
  const doc = root.documentElement;
  const nodes = new Map();
  for (const node of root.querySelectorAll("[data-bind]")) {
    const key = node.dataset.bind;
    if (!nodes.has(key)) nodes.set(key, []);
    nodes.get(key).push(node);
  }
  let flush, mount, language, sample, select, complete, controller;
  const cancel = () => { controller?.abort(); controller = undefined; };
  const ui = {
    cancel, refresh,
    connect(m,l,s,q,c) { mount=m; language=l; sample=s; select=q; complete=c; },
    write(key,text) {
      if (key === "dir" || key === "lang") {doc[key] = text; return;}
      if (key === "heading") root.title=text;
      for (const node of nodes.get(key)) {node.textContent=text; count();}
    }
  };
  const trace=[];
  const {instance} = await WebAssembly.instantiate(bytes, {ui,host,probe:{on_finish:f=>flush=f},console:{log:line=>trace.push(line)},"moonbit:ffi":closureImports}, {builtins:["js-string"], importedStringConstants:"_"});
  instance.exports._start();
  let generation=0;
  return {
    coverage() { flush(); return trace; },
    start(incremental=true) {
      const owner=++generation;
      mount(true,incremental);
      language(doc.lang);
      return (seq, speed, online) => {
        if (owner === generation) sample(seq,speed,online);
      };
    },
    language,
    async history(index, load) {
      const ticket=select(index);
      if (ticket<0) return;
      const owner=controller=new AbortController();
      try { complete(ticket,await load(index,owner.signal)); }
      catch (err) { if(!owner.signal.aborted) throw err; }
      finally { if (owner===controller) controller=undefined; }
    },
    stop() {generation++;mount(false,false);}
  };
}
