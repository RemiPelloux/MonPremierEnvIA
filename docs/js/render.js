// Markdown -> HTML, puis enrichissement : captures, encadrés, commandes à copier, listes « À faire ».
import { marked } from "../vendor/marked.esm.js";
import { IMAGE_SIZES } from "./pages.js";
import { slugify } from "./content.js";
import { todoId, isChecked } from "./progress.js";

const CALLOUTS = { NOTE: "À savoir", TIP: "Astuce", WARNING: "Attention", IMPORTANT: "Important" };

export function renderMarkdown(md, { baseUrl, slug, untrusted } = {}) {
  // Un <template> est inerte : les images ne se chargent pas avant d'avoir leur bonne adresse.
  const template = document.createElement("template");
  template.innerHTML = marked.parse(md);
  const root = template.content;
  if (untrusted) sanitize(root);
  fixLinks(root, baseUrl);
  addHeadingIds(root);
  buildFigures(root, baseUrl);
  buildCallouts(root);
  buildCodeBlocks(root);
  wrapTables(root);
  if (slug) buildTodos(root, slug);
  const article = document.createElement("article");
  article.append(root);
  return article;
}

// Les liens entre fichiers .md (qui marchent aussi sur GitHub) deviennent des routes du site.
function fixLinks(root, baseUrl) {
  for (const a of root.querySelectorAll("a[href]")) {
    const href = a.getAttribute("href");
    if (/^https?:/.test(href)) { a.target = "_blank"; a.rel = "noopener"; continue; }
    if (!baseUrl || href.startsWith("#")) continue;
    const url = new URL(href, baseUrl);
    const m = url.pathname.match(/content\/(parcours|wiki)\/([\w-]+)\.md$/);
    if (m) a.setAttribute("href", `#/${m[1]}/${m[2]}${url.hash ? "/" + url.hash.slice(1) : ""}`);
  }
}

function addHeadingIds(root) {
  for (const h of root.querySelectorAll("h2, h3")) h.id = slugify(h.textContent);
  const h1 = root.querySelector("h1");
  if (h1) h1.tabIndex = -1;
}

function figureFor(img, baseUrl) {
  const src = baseUrl ? new URL(img.getAttribute("src"), baseUrl).href : img.src;
  const size = IMAGE_SIZES[src.split("/").pop()];
  const fig = document.createElement("figure");
  fig.className = "shot";
  fig.innerHTML = `<button class="zoom" type="button" aria-label="Agrandir la capture"></button>`;
  const copy = Object.assign(document.createElement("img"), { src, alt: img.alt, loading: "lazy", decoding: "async" });
  if (size) { copy.width = size[0]; copy.height = size[1]; }
  fig.firstChild.append(copy);
  if (img.title) fig.append(Object.assign(document.createElement("figcaption"), { textContent: img.title }));
  return fig;
}

function buildFigures(root, baseUrl) {
  for (const p of root.querySelectorAll("p")) {
    const imgs = [...p.querySelectorAll("img")];
    if (!imgs.length || p.textContent.trim()) continue;
    const figs = imgs.map((img) => figureFor(img, baseUrl));
    if (figs.length === 1) { p.replaceWith(figs[0]); continue; }
    const gallery = document.createElement("div");
    gallery.className = "gallery";
    gallery.append(...figs);
    p.replaceWith(gallery);
  }
}

function buildCallouts(root) {
  for (const quote of root.querySelectorAll("blockquote")) {
    const first = quote.querySelector("p");
    const m = first && first.firstChild?.nodeValue?.match(/^\[!(\w+)\]\s*/);
    if (!m || !CALLOUTS[m[1]]) continue;
    first.firstChild.nodeValue = first.firstChild.nodeValue.slice(m[0].length);
    const aside = document.createElement("aside");
    aside.className = `callout callout-${m[1].toLowerCase()}`;
    aside.innerHTML = `<p class="callout-label">${CALLOUTS[m[1]]}</p>`;
    aside.append(...quote.childNodes);
    quote.replaceWith(aside);
  }
}

function buildCodeBlocks(root) {
  for (const pre of root.querySelectorAll("pre")) {
    const lang = (pre.querySelector("code")?.className.match(/language-(\w+)/) || [])[1] || "text";
    const box = document.createElement("div");
    box.className = `code code-${lang === "bash" ? "sh" : lang}`;
    pre.replaceWith(box);
    box.append(pre);
    if (lang === "sh" || lang === "bash" || lang === "prompt") {
      const label = lang === "prompt" ? "À dire à Claude" : "Terminal";
      box.insertAdjacentHTML("afterbegin", `<div class="code-bar"><span>${label}</span><button class="copy" type="button">Copier</button></div>`);
    }
  }
}

function wrapTables(root) {
  for (const table of root.querySelectorAll("table")) {
    const heads = [...table.querySelectorAll("thead th")].map((th) => th.textContent.trim());
    if (heads.length > 2) {
      for (const tr of table.querySelectorAll("tbody tr")) {
        [...tr.children].forEach((td, i) => { if (i > 0 && heads[i]) td.dataset.label = heads[i]; });
      }
    }
    const wrap = document.createElement("div");
    wrap.className = "table-wrap";
    table.replaceWith(wrap);
    wrap.append(table);
  }
}

function buildTodos(root, slug) {
  let index = 0;
  for (const ul of root.querySelectorAll("ul")) {
    const items = [...ul.children].filter((li) => li.querySelector(":scope > input[type=checkbox]"));
    if (!items.length) continue;
    const heading = ul.previousElementSibling;
    if (heading?.tagName === "H2" && /faire/i.test(heading.textContent)) heading.remove();
    const box = document.createElement("section");
    box.className = "todo";
    box.setAttribute("aria-label", "À faire");
    box.innerHTML = `<div class="todo-head"><h2 id="a-faire">À faire</h2><p class="todo-count" aria-live="polite"></p></div>`;
    const list = document.createElement("ul");
    for (const li of items) list.append(todoItem(li, todoId(slug, index++)));
    box.append(list);
    ul.replaceWith(box);
  }
}

function todoItem(li, id) {
  li.querySelector("input").remove();
  const item = document.createElement("li");
  item.innerHTML = `<label><input type="checkbox"><span></span></label>`;
  const input = item.querySelector("input");
  input.dataset.id = id;
  input.checked = isChecked(id);
  item.querySelector("span").append(...li.childNodes);
  return item;
}

// Texte venu du modèle : on ne garde que des balises de mise en forme et des liens sûrs.
const SAFE = new Set(["P", "UL", "OL", "LI", "STRONG", "EM", "CODE", "PRE", "A", "H2", "H3", "H4",
  "BLOCKQUOTE", "TABLE", "THEAD", "TBODY", "TR", "TH", "TD", "BR", "HR", "KBD", "DEL"]);

function sanitize(root) {
  for (const el of [...root.querySelectorAll("*")]) {
    if (!SAFE.has(el.tagName)) { el.replaceWith(...(/^(SCRIPT|STYLE|IFRAME|OBJECT)$/.test(el.tagName) ? [] : el.childNodes)); continue; }
    for (const attr of [...el.attributes]) {
      const keep = (attr.name === "href" && /^(https?:|#\/)/.test(attr.value)) || (attr.name === "class" && el.tagName === "CODE");
      if (!keep) el.removeAttribute(attr.name);
    }
  }
}
