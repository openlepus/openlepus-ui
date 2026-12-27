
// @field frame
adapters["ui.platform"].frame = (a) => {const r=resource([a],()=>cancelAnimationFrame(id)); const id=requestAnimationFrame(t=>{const fn=r.callbacks[0];r.release();fn?.(t)});return r};
// @field load_local
adapters["ui.platform"].load_local = (a, b) => {try{return localStorage.getItem(a) ?? b}catch{return b}};
// @field save_local
adapters["ui.platform"].save_local = (a, b) => {try{localStorage.setItem(a,b);return true}catch{return false}};
// @field remove_local
adapters["ui.platform"].remove_local = (a) => {try{localStorage.removeItem(a);return true}catch{return false}};
// @field cookie
adapters["ui.platform"].cookie = (a) => {document.cookie=a};
// @field language
adapters["ui.platform"].language = () => document.documentElement.lang;
// @field set_language
adapters["ui.platform"].set_language = (a, b) => {document.documentElement.lang=a;document.documentElement.dir=b};
// @field hash
adapters["ui.platform"].hash = () => location.hash;
// @field set_hash
adapters["ui.platform"].set_hash = (a) => {location.hash=a};
// @field navigate
adapters["ui.platform"].navigate = (a) => location.assign(a);
// @field reload
adapters["ui.platform"].reload = () => location.reload();
// @field scroll_to
adapters["ui.platform"].scroll_to = (a, b) => window.scrollTo(a,b);
// @field encode
adapters["ui.platform"].encode = (a) => encodeURIComponent(a);
// @field now
adapters["ui.platform"].now = () => Date.now();
// @field timestamp
adapters["ui.platform"].timestamp = (a, b) => new Intl.DateTimeFormat(b,{dateStyle:"short",timeStyle:"medium"}).format(a);
// @field publish
adapters["ui.platform"].publish = (a, b) => document.dispatchEvent(new CustomEvent(a,{detail:b}));
// @field subscribe
adapters["ui.platform"].subscribe = (a, b) => listen(document,a,e=>b(e.detail));
// @field matches_media
adapters["ui.platform"].matches_media = query => matchMedia(query).matches;
// @field on_media
adapters["ui.platform"].on_media = (query,callback) => listen(matchMedia(query),"change",e=>callback(e.matches));
// @field uuid
adapters["ui.platform"].uuid = () => crypto.randomUUID();
// @field hostname
adapters["ui.platform"].hostname = () => location.hostname;
// @field origin
adapters["ui.platform"].origin = () => location.origin;
// @field query
adapters["ui.platform"].query = (key) => new URLSearchParams(location.search).get(key) ?? "";
// @field preferred_language
adapters["ui.platform"].preferred_language = () => navigator.language;
// @field replace_location
adapters["ui.platform"].replace_location = (url) => location.replace(url);
// @field viewport_height
adapters["ui.platform"].viewport_height = () => innerHeight;
// @field resolve_url
adapters["ui.platform"].resolve_url = (path, base) => new URL(path,base).href;
// @field format_time
adapters["ui.platform"].format_time = (instant) => new Intl.DateTimeFormat(document.documentElement.lang,{hour:"2-digit",minute:"2-digit",second:"2-digit",hourCycle:"h23"}).format(instant);
// @field format_count
adapters["ui.platform"].format_count = (decimal) => new Intl.NumberFormat(document.documentElement.lang).format(decimal);
// @field swap_language
adapters["ui.platform"].swap_language = (next, dir) => {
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
    if (active !== document.body) scrollBy(0, active.getBoundingClientRect().top - top);
    document.documentElement.dir = dir;
    return true;
};
// @field probe_image
adapters["ui.platform"].probe_image = (url, timeout, callback) => {
  const image = new Image();
  image.referrerPolicy = "no-referrer";
  const r = resource([callback], () => {
    clearTimeout(timer);
    image.onload = image.onerror = null;
    image.removeAttribute("src");
  });
  function finish(ok) {
    const done = r.callbacks[0];
    r.release();
    done?.(ok);
  }
  const timer = setTimeout(() => finish(false), timeout);
  image.onload = () => finish(true);
  image.onerror = () => finish(false);
  image.src = url;
  return r;
};
