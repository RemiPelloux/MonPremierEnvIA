// Recherche dans tout le guide (⌘K) : titres, intertitres et texte des pages.
import { loadAll, plainText, headingsOf } from "./content.js";
import { routeOf, findPage } from "./pages.js";
import { esc } from "./nav.js";

const norm = (s) => s.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
let entries = [];
let active = 0;
let results = [];

export async function buildIndex() {
  const all = await loadAll();
  entries = all.flatMap(({ page, md }) => {
    const text = plainText(md);
    const heads = headingsOf(md).filter((h) => !/faire/i.test(h.text))
      .map((h) => ({ page, title: h.text, parent: page.title, route: routeOf(page, h.id), key: norm(h.text) }));
    return [{ page, title: page.title, parent: page.group, route: routeOf(page), text, key: norm(page.title), body: norm(text) }, ...heads];
  });
}

function search(query) {
  const terms = norm(query).split(/\s+/).filter((t) => t.length > 1);
  if (!terms.length) return [];
  return entries.map((e) => {
    if (!terms.every((t) => e.key.includes(t) || e.body?.includes(t))) return null;
    const score = terms.reduce((n, t) => n + (e.key.includes(t) ? (e.body ? 10 : 6) : 1), 0);
    return { ...e, score };
  }).filter(Boolean).sort((a, b) => b.score - a.score).slice(0, 8)
    .map((e) => ({ ...e, snippet: e.text ? snippet(e.text, terms) : "" }));
}

function snippet(text, terms) {
  const body = norm(text);
  const hits = terms.map((t) => body.indexOf(t)).filter((i) => i >= 0);
  const at = Math.max(0, Math.min(...hits) - 50);
  const raw = text.slice(at, at + 150);
  return (at > 0 ? "…" : "") + highlight(raw, terms) + (at + 150 < text.length ? "…" : "");
}

// Surligne les termes trouvés ; le texte normalisé garde la même longueur que l'original.
function highlight(raw, terms) {
  const n = norm(raw);
  const marked = new Array(raw.length).fill(false);
  for (const t of terms) {
    for (let i = n.indexOf(t); i >= 0; i = n.indexOf(t, i + t.length)) marked.fill(true, i, i + t.length);
  }
  let out = "";
  for (let i = 0; i < raw.length; i++) {
    if (marked[i] && !marked[i - 1]) out += "<mark>";
    out += esc(raw[i]);
    if (marked[i] && !marked[i + 1]) out += "</mark>";
  }
  return out;
}

const suggestions = () => ["depannage", "bien-demander", "commandes", "worktrees"]
  .map((slug) => findPage("wiki", slug)).map((page) => ({ page, title: page.title, parent: page.group, route: routeOf(page), snippet: "" }));

function render(list, box, input, query) {
  results = list;
  active = 0;
  box.innerHTML = !list.length && query
    ? `<p class="search-empty">Rien trouvé pour « ${esc(query)} ». Essaie un autre mot, ou pose la question au chat.</p>`
    : (query ? "" : `<p class="search-hint">Pages utiles</p>`) + `<ul role="listbox" id="search-list">` + list.map((r, i) =>
      `<li role="option" id="sr-${i}" aria-selected="${i === 0}"><a href="${r.route}"><span class="sr-parent">${esc(r.parent)}</span>` +
      `<span class="sr-title">${esc(r.title)}</span>${r.snippet ? `<span class="sr-snippet">${r.snippet}</span>` : ""}</a></li>`).join("") + `</ul>`;
  input.setAttribute("aria-activedescendant", list.length ? "sr-0" : "");
}

function move(box, input, delta) {
  if (!results.length) return;
  active = (active + delta + results.length) % results.length;
  box.querySelectorAll("[role=option]").forEach((li, i) => li.setAttribute("aria-selected", String(i === active)));
  input.setAttribute("aria-activedescendant", `sr-${active}`);
  box.querySelector(`#sr-${active}`).scrollIntoView({ block: "nearest" });
}

export function wireSearch() {
  const dialog = document.getElementById("search");
  const input = dialog.querySelector("input");
  const box = dialog.querySelector(".search-results");
  const open = () => { input.value = ""; render(suggestions(), box, input, ""); dialog.showModal(); input.focus(); };
  const go = (route) => { dialog.close(); location.hash = route; };
  document.querySelectorAll("[data-search]").forEach((b) => b.addEventListener("click", open));
  document.addEventListener("keydown", (e) => {
    const typing = /INPUT|TEXTAREA/.test(document.activeElement?.tagName);
    if ((e.key === "k" && (e.metaKey || e.ctrlKey)) || (e.key === "/" && !typing && !dialog.open)) { e.preventDefault(); open(); }
  });
  input.addEventListener("input", () => {
    const q = input.value.trim();
    render(q ? search(q) : suggestions(), box, input, q);
  });
  input.addEventListener("keydown", (e) => {
    if (e.key === "ArrowDown" || e.key === "ArrowUp") { e.preventDefault(); move(box, input, e.key === "ArrowDown" ? 1 : -1); }
    if (e.key === "Enter" && results[active]) { e.preventDefault(); go(results[active].route); }
  });
  box.addEventListener("click", (e) => { const a = e.target.closest("a"); if (a) { e.preventDefault(); go(a.getAttribute("href")); } });
  dialog.addEventListener("click", (e) => { if (e.target === dialog) dialog.close(); });
}
