import {resource, listen} from "./host.js";

export const ui_platform_frame = (a) => {const r=resource([a],()=>cancelAnimationFrame(id)); const id=requestAnimationFrame(t=>{const fn=r.callbacks[0];r.release();fn?.(t)});return r};
export const ui_platform_load_local = (a, b) => {try{return localStorage.getItem(a) ?? b}catch{return b}};
export const ui_platform_save_local = (a, b) => {try{localStorage.setItem(a,b);return true}catch{return false}};
export const ui_platform_remove_local = (a) => {try{localStorage.removeItem(a);return true}catch{return false}};
export const ui_platform_cookie = (a) => {document.cookie=a};
export const ui_platform_language = () => document.documentElement.lang;
export const ui_platform_set_language = (a, b) => {document.documentElement.lang=a;document.documentElement.dir=b};
export const ui_platform_hash = () => location.hash;
export const ui_platform_set_hash = (a) => {location.hash=a};
export const ui_platform_navigate = (a) => location.assign(a);
export const ui_platform_reload = () => location.reload();
export const ui_platform_scroll_to = (a, b) => window.scrollTo(a,b);
export const ui_platform_encode = (a) => encodeURIComponent(a);
export const ui_platform_now = () => Date.now();
export const ui_platform_timestamp = (a, b) => new Intl.DateTimeFormat(b,{dateStyle:"short",timeStyle:"medium"}).format(a);
export const ui_platform_publish = (a, b) => document.dispatchEvent(new CustomEvent(a,{detail:b}));
export const ui_platform_subscribe = (a, b) => listen(document,a,e=>b(e.detail));
export const ui_platform_matches_media = query => matchMedia(query).matches;
export const ui_platform_on_media = (query,callback) => listen(matchMedia(query),"change",e=>callback(e.matches));
export const ui_platform_uuid = () => crypto.randomUUID();
export const ui_platform_hostname = () => location.hostname;
export const ui_platform_origin = () => location.origin;
export const ui_platform_query = (key) => new URLSearchParams(location.search).get(key) ?? "";
export const ui_platform_preferred_language = () => navigator.language;
export const ui_platform_replace_location = (url) => location.replace(url);
export const ui_platform_viewport_height = () => innerHeight;
export const ui_platform_resolve_url = (path, base) => new URL(path,base).href;
export const ui_platform_format_time = (instant) => new Intl.DateTimeFormat(document.documentElement.lang,{hour:"2-digit",minute:"2-digit",second:"2-digit",hourCycle:"h23"}).format(instant);
export const ui_platform_format_count = (decimal) => new Intl.NumberFormat(document.documentElement.lang).format(decimal);
export const ui_platform_swap_language = (next, dir) => {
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
export const ui_platform_probe_image = (url, timeout, callback) => {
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
