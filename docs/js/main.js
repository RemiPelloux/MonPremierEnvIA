// Point d'entrée : routeur par adresse (#/parcours/…, #/wiki/…), barre latérale, recherche, chat.
import { findPage, WIKI_PAGES } from "./pages.js";
import { loadAll, loadPage, countTodos } from "./content.js";
import { setTotal, setChecked } from "./progress.js";
import { buildNav, updateNav } from "./nav.js";
import { renderHome, renderStep, refreshStep, renderWiki, renderWikiIndex, renderNotFound } from "./views.js";
import { buildIndex, wireSearch } from "./search.js";
import { wireCopy, wireLightbox, wireDrawer, enter } from "./ui.js";
import { initChat } from "./chat.js";

const view = document.getElementById("view");
const SITE = "Carnet de bord de Marine";
let shown = null; // { key, page }
let closeDrawer = () => {};

function parseHash() {
  const h = location.hash;
  if (!h || h === "#" || h === "#/") return { name: "home" };
  if (!h.startsWith("#/")) return null; // ancre ordinaire, pas une route
  const [kind, slug, anchor] = h.slice(2).split("/");
  if (kind === "wiki" && !slug) return { name: "wiki-index" };
  const page = slug && findPage(kind, slug);
  return page ? { name: kind, page, anchor } : { name: "missing" };
}

async function route(first = false) {
  const r = parseHash();
  if (!r) return;
  closeDrawer();
  for (const d of document.querySelectorAll("dialog[open]")) d.close();
  const key = r.page ? r.page.kind + "/" + r.page.slug : r.name;
  if (shown?.key !== key) {
    const dir = direction(shown?.page, r.page);
    await show(r);
    shown = { key, page: r.page };
    if (!first) enter(view.firstElementChild, dir);
    if (!first) view.querySelector("h1")?.focus({ preventScroll: true });
  }
  const target = r.anchor && document.getElementById(r.anchor);
  if (target) target.scrollIntoView({ block: "start" });
  else if (!first || !r.anchor) window.scrollTo(0, 0);
  updateNav(location.hash);
}

// Vers l'étape ou la page suivante : 1 ; vers la précédente : -1 ; ailleurs : 0.
function direction(from, to) {
  if (!from || !to || from.kind !== to.kind) return 0;
  const at = (p) => (p.kind === "parcours" ? p.index : WIKI_PAGES.findIndex((w) => w.slug === p.slug));
  return Math.sign(at(to) - at(from));
}

async function show(r) {
  if (r.name === "home") renderHome(view, { arriving: true });
  else if (r.name === "wiki-index") renderWikiIndex(view);
  else if (r.name === "missing") renderNotFound(view);
  else {
    const md = await loadPage(r.page).catch(() => null);
    if (md === null) return renderNotFound(view);
    (r.name === "parcours" ? renderStep : renderWiki)(view, r.page, md);
  }
  document.title = r.page ? `${r.page.title} | ${SITE}` : SITE;
}

function wireTodos() {
  view.addEventListener("change", (e) => {
    const id = e.target.dataset?.id;
    if (id) setChecked(id, e.target.checked);
  });
  document.addEventListener("progress", () => {
    updateNav(location.hash);
    if (shown?.page?.kind === "parcours") refreshStep(view, shown.page, { celebrate: true });
    if (shown?.key === "home") renderHome(view);
  });
}

async function boot() {
  buildNav();
  wireCopy();
  wireLightbox();
  closeDrawer = wireDrawer();
  wireSearch();
  wireTodos();
  const all = await loadAll();
  for (const { page, md } of all) if (page.kind === "parcours") setTotal(page.slug, countTodos(md));
  await route(true);
  window.addEventListener("hashchange", () => route());
  buildIndex();
  initChat(() => shown?.page || null);
}

boot();
