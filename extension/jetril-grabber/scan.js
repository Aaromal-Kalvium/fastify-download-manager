// Injected only on a toolbar click. Keep this function self-contained.
function grabPage() {
  if (!/^https?:$/.test(location.protocol)) return null;
  const selection = window.getSelection();
  const items = new Map();
  let skipped = false, bytes = 0;
  function add(raw, selected, caption = "") {
    if (!raw || raw.startsWith("#") || raw.length > 16384) return;
    let url;
    try { url = new URL(raw, document.baseURI); } catch { return; }
    const magnet = url.protocol === "magnet:" && /^urn:btih:(?:[a-f0-9]{40}|[a-z2-7]{32})$/i.test(url.searchParams.get("xt"));
    if ((!magnet && !/^https?:$/.test(url.protocol)) || url.username || url.password) return;
    const href = url.href;
    if (items.has(href)) {
      if (selected) items.get(href).selected = true;
      return;
    }
    if (items.size >= 5000 || bytes + href.length > 4000000) { skipped = true; return; }
    bytes += href.length;
    let name = magnet ? url.searchParams.get("dn") || "Magnet link" : url.pathname.split("/").pop();
    if (url.hash && /\.[a-z0-9]{2,7}$/i.test(url.hash)) name = url.hash.slice(1);
    try { name = decodeURIComponent(name); } catch { /* keep the encoded name */ }
    items.set(href, {href, selected, name: (name || caption || url.hostname).slice(0,240), magnet});
  }
  function plain(text, selected) {
    for (const m of text.matchAll(/(?:https?:\/\/|magnet:\?)[^\s<>"`]+/gi)) {
      // A query or fragment may end in literal punctuation, including signed tokens.
      let value = m[0];
      if (!/[?#]/.test(value)) value = value.replace(/[.,;!]+$/, "");
      if (m.index > 0 && text[m.index - 1] === "(" && value.endsWith(")") &&
          value.split(")").length > value.split("(").length) value = value.slice(0,-1);
      add(value, selected);
    }
  }
  for (const a of document.querySelectorAll("a[href],area[href]")) {
    const raw = a.getAttribute("href").trim();
    const selected = !!selection && !selection.isCollapsed && selection.containsNode(a,true);
    add(raw, selected, a.textContent.trim().slice(0,240));
  }
  if (selection && !selection.isCollapsed) plain(selection.toString(), true);
  plain(document.body?.innerText || "", false);
  return {items: [...items.values()], skipped};
}
