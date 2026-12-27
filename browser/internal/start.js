const adapters = {
  host, "moonbit:ffi": closureImports,
  "ui.binary": {}, "ui.nodes": {}, "ui.platform": {}, "ui.http": {}, "ui.upload": {}, "ui.loader": {}
};

async function instantiate(name, signal) {
  const asset = document.getElementsByName("ui-wasm-" + name)[0];
  if (!asset) throw new Error("Unknown Wasm entry " + name);
  const response = await fetch(asset.content, {signal});
  if (!response.ok) throw new Error("Wasm request failed " + response.status);
  const options = {builtins:["js-string"], importedStringConstants:"_"};
  const result = await WebAssembly.instantiateStreaming(response, adapters, options);
  if (!signal?.aborted) result.instance.exports._start();
}
