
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
