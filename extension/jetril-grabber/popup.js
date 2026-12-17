const el = id => document.getElementById(id);
const types = {
  Archives: "zip rar 7z tar bz2 gz tgz xz zst iso",
  Media: "mp3 mp4 m4a wav ogg flac avi mkv webm mov jpg jpeg png gif webp",
  Documents: "pdf epub doc docx txt ppt pptx csv xls xlsx",
  Installers: "exe msi dmg apk deb rpm msix",
  Torrents: "torrent"
};
let items = [], visible = [], selectionOnly = false, message = "", error = "";
const picked = new Set();
function classify(item) {
  const ext = item.name.match(/\.([a-z0-9]{1,7})$/i)?.[1].toLowerCase();
  item.kind = item.magnet ? "Torrents" :
    Object.keys(types).find(type => types[type].split(" ").includes(ext)) || "Other";
  item.tag = item.magnet ? "magnet" : ext || "link";
}
function marked() { return visible.filter(item => picked.has(item.href)); }
function update() {
  const n = marked().length;
  el("all").disabled = !visible.length;
  el("all").checked = !!n && n === visible.length;
  el("all").indeterminate = n > 0 && n < visible.length;
  el("save").disabled = el("copy").disabled = !n;
  el("copy").textContent = n ? "Copy for Jetril (" + n + ")" : "Copy for Jetril";
  el("status").textContent = message || (n + " selected in this view");
}
function draw() {
  const query = el("search").value.toLowerCase().trim();
  const kind = el("kind").value;
  visible = items.filter(i => (!selectionOnly || i.selected) && (!kind || i.kind === kind)
    && (i.name+" "+i.href).toLowerCase().includes(query));
  el("page").setAttribute("aria-pressed", String(!selectionOnly));
  el("highlight").setAttribute("aria-pressed", String(selectionOnly));
  el("count").textContent = visible.length + " of " + items.length + " links";
  el("empty").hidden = !!visible.length;
  el("empty").textContent = error || (!items.length ? "No links found. Open a page containing links and scan again." :
    selectionOnly && !items.some(i => i.selected) ? "Highlight links on the page, then reopen Jetril." : "Try another search or file type.");
  const list = el("list");
  const rows = document.createDocumentFragment();
  for (const item of visible) {
    const row = document.createElement("label");
    row.className = "row";
    const check = document.createElement("input");
    check.type = "checkbox";
    check.checked = picked.has(item.href);
    check.onchange = () => {
      if (check.checked) picked.add(item.href); else picked.delete(item.href);
      update();
    };
    const text = document.createElement("span");
    const name = document.createElement("b");
    const address = document.createElement("small");
    const type = document.createElement("em");
    name.textContent = item.name;
    address.textContent = item.href;
    row.title = item.href;
    type.textContent = item.tag;
    text.append(name,address);
    row.append(check,text,type);
    rows.append(row);
  }
  list.replaceChildren(rows);
  list.scrollTop = 0;
  update();
}
async function scan() {
  el("refresh").disabled = true;
  items = []; error = "Scanning…"; message = error;
  el("kind").value = el("search").value = "";
  picked.clear();
  draw();
  try {
    const [tab] = await chrome.tabs.query({active:true,currentWindow:true});
    const [{result}] = await chrome.scripting.executeScript({target:{tabId:tab.id},func:grabPage});
    if (!result) throw new Error();
    items = result.items;
    items.forEach(classify);
    selectionOnly = items.some(i => i.selected);
    for (const i of items) if (i.selected) picked.add(i.href);
    error = "";
    message = result.skipped ? "Scan limit reached. Some links were skipped." : "";
  } catch {
    error = "This tab cannot be scanned. Open a regular HTTP or HTTPS page and try again.";
    message = "Page unavailable";
  } finally {
    el("refresh").disabled = false;
    draw();
  }
}
el("page").onclick = () => { selectionOnly = false; draw(); };
el("highlight").onclick = () => { selectionOnly = true; draw(); };
el("refresh").onclick = scan;
el("search").oninput = el("kind").onchange = draw;
el("all").onchange = () => {
  const on = el("all").checked;
  for (const item of visible) if (on) picked.add(item.href); else picked.delete(item.href);
  for (const check of el("list").querySelectorAll("input")) check.checked = on;
  update();
};
function batch() { return marked().map(i => i.href).join("\r\n"); }
el("copy").onclick = async () => {
  try {
    await navigator.clipboard.writeText(batch());
    el("status").textContent = "Copied. Switch to the Jetril dashboard.";
  } catch { el("status").textContent = "Clipboard unavailable. Save a text file instead."; }
};
el("save").onclick = () => {
  const a = document.createElement("a");
  a.href = URL.createObjectURL(new Blob([batch()],{type:"text/plain;charset=utf-8"}));
  a.download = "Jetril-links.txt";
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 30000);
  el("status").textContent = "Drag the saved text file onto Jetril to import.";
};
scan();
