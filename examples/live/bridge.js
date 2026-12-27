// Host receives decoded changes from the product's existing feed.
export async function bind(bytes, root = document, count = () => {}) {
  const doc = root.documentElement;
  const fields = {
    heading: "h1", regular: ".a strong", dense: ".b strong",
    speed: "div.r span", host: "label", button: "button",
    rate: "div.r bdi", status: "section > span"
  };
  const nodes = new Map(Object.entries(fields).map(([key,selector]) =>
    [key, Array.from(root.querySelectorAll(selector))]));
  let mount, language, sample, select, complete, controller;
  const cancel = () => { controller?.abort(); controller = undefined; };
  const ui = {
    cancel,
    connect(m,l,s,q,c) { mount=m; language=l; sample=s; select=q; complete=c; },
    write(key,text) {
      if (key === "dir" || key === "lang") {doc[key] = text; return;}
      if (key === "heading") root.title=text;
      for (const node of nodes.get(key)) {node.textContent=text; count();}
    }
  };
  const {instance} = await WebAssembly.instantiate(bytes, {ui, "moonbit:ffi": {
    make_closure: (fn, env) => (...args) => fn(env, ...args)
  }}, {builtins:["js-string"], importedStringConstants:"_"});
  instance.exports._start();
  let generation=0;
  return {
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
