// Les vues : accueil, étape du parcours, page du wiki, sommaire du wiki, page introuvable.
import { PARCOURS, WIKI_PAGES, REPO } from "./pages.js";
import { mdUrl } from "./content.js";
import { renderMarkdown } from "./render.js";
import { stepProgress } from "./progress.js";
import { esc } from "./nav.js";
import { homeHTML, wikiGroupsHTML } from "./home.js";
import { motionOK, bubbles, riseIn } from "./ui.js";

const editLink = (page) =>
  `<p class="edit"><a href="https://github.com/${REPO}/edit/main/docs/content/${page.kind}/${page.slug}.md" target="_blank" rel="noopener">Modifier cette page sur GitHub</a></p>`;

const pagerLink = (page, rel, label) => page
  ? `<a class="pager-${rel}" href="#/${page.kind || "parcours"}/${page.slug}"><span class="pager-label">${label}</span><span class="pager-title">${esc(page.title)}</span></a>`
  : "<span></span>";

export function renderHome(view, { arriving = false } = {}) {
  view.innerHTML = homeHTML();
  if (arriving && motionOK()) view.querySelector(".home").classList.add("is-arriving");
}

export function renderStep(view, page, md) {
  const i = page.index;
  const article = renderMarkdown(md, { baseUrl: mdUrl(page), slug: page.slug });
  article.className = "prose";
  article.insertAdjacentHTML("afterbegin",
    `<header class="step-head"><p class="step-meta"><span>Étape ${i + 1} sur ${PARCOURS.length}</span>` +
    `<span>Environ ${page.minutes} min</span></p><div class="step-meter" aria-hidden="true">` +
    PARCOURS.map((s) => `<span data-slug="${s.slug}"></span>`).join("") + `</div></header>`);
  const next = PARCOURS[i + 1] && { ...PARCOURS[i + 1], kind: "parcours" };
  const prev = PARCOURS[i - 1] && { ...PARCOURS[i - 1], kind: "parcours" };
  article.insertAdjacentHTML("beforeend",
    `<div class="step-done" hidden><p><strong>Étape terminée.</strong> ${next ? "Tu peux passer à la suivante." : "Tu as fini le parcours. Bravo !"}</p></div>` +
    `<nav class="pager" aria-label="Étapes">${pagerLink(prev, "prev", "Étape précédente")}` +
    `${next ? pagerLink(next, "next", "Étape suivante") : `<a class="pager-next" href="#/"><span class="pager-label">Parcours terminé</span><span class="pager-title">Retour à l'accueil</span></a>`}</nav>` +
    editLink(page));
  view.replaceChildren(wrapPage(article, null, "page-step"));
  refreshStep(view, page);
}

export function refreshStep(view, page, { celebrate = false } = {}) {
  const { done, total, complete } = stepProgress(page.slug);
  const todo = view.querySelector(".todo");
  const justDone = celebrate && complete && todo && !todo.classList.contains("is-complete");
  if (todo) {
    todo.classList.toggle("is-complete", complete);
    todo.querySelector(".todo-count").textContent = complete ? "Fait" : `${done} sur ${total}`;
  }
  const banner = view.querySelector(".step-done");
  if (banner) banner.hidden = !complete;
  if (justDone) { bubbles(todo); riseIn(banner); }
  view.querySelector(".pager-next")?.classList.toggle("is-ready", complete);
  for (const seg of view.querySelectorAll(".step-meter span")) {
    const p = stepProgress(seg.dataset.slug);
    seg.className = p.complete ? "is-done" : seg.dataset.slug === page.slug ? "is-current" : p.done ? "is-started" : "";
  }
}

export function renderWiki(view, page, md) {
  const article = renderMarkdown(md, { baseUrl: mdUrl(page) });
  article.className = "prose";
  article.insertAdjacentHTML("afterbegin",
    `<p class="crumbs"><a href="#/wiki">Wiki</a> <span aria-hidden="true">/</span> ${esc(page.group)}</p>`);
  const i = WIKI_PAGES.findIndex((p) => p.slug === page.slug);
  const prev = WIKI_PAGES[i - 1] && { ...WIKI_PAGES[i - 1], kind: "wiki" };
  const next = WIKI_PAGES[i + 1] && { ...WIKI_PAGES[i + 1], kind: "wiki" };
  article.insertAdjacentHTML("beforeend",
    `<nav class="pager" aria-label="Pages du wiki">${pagerLink(prev, "prev", "Précédent")}${pagerLink(next, "next", "Suivant")}</nav>` +
    editLink(page));
  const toc = tocFor(article, page);
  view.replaceChildren(wrapPage(article, toc, "page-wiki"));
  if (toc) watchToc(article, toc);
}

// Le sommaire met en avant la partie en cours de lecture.
let tocObserver = null;
function watchToc(article, toc) {
  tocObserver?.disconnect();
  tocObserver = new IntersectionObserver((entries) => {
    const seen = entries.find((e) => e.isIntersecting);
    if (!seen) return;
    for (const a of toc.querySelectorAll("a")) a.classList.toggle("is-active", a.dataset.target === seen.target.id);
  }, { rootMargin: "0px 0px -70% 0px" });
  article.querySelectorAll("h2[id]").forEach((h) => tocObserver.observe(h));
}

function tocFor(article, page) {
  const heads = [...article.querySelectorAll("h2")];
  if (heads.length < 2) return null;
  const nav = document.createElement("nav");
  nav.className = "toc";
  nav.setAttribute("aria-label", "Sur cette page");
  nav.innerHTML = `<p class="toc-title">Sur cette page</p><ul>` +
    heads.map((h) => `<li><a href="#/wiki/${page.slug}/${h.id}" data-target="${h.id}">${esc(h.textContent)}</a></li>`).join("") + "</ul>";
  return nav;
}

function wrapPage(article, toc, cls) {
  const wrap = document.createElement("div");
  wrap.className = `page ${cls}`;
  wrap.append(article);
  if (toc) wrap.append(toc);
  return wrap;
}

export function renderWikiIndex(view) {
  view.innerHTML = `<div class="page page-wiki"><article class="prose prose-wide">
    <h1 tabindex="-1">Le wiki</h1>
    <p class="lead">Tout ce qu'il faut savoir sur Orca, Claude Code, git et ton installation. Une page par sujet ;
      <kbd>⌘</kbd> <kbd>K</kbd> pour chercher.</p>
    ${wikiGroupsHTML(2)}</article></div>`;
}

export function renderNotFound(view) {
  view.innerHTML = `<div class="page"><article class="prose"><h1 tabindex="-1">Cette page n'existe pas</h1>
    <p>Le lien est peut-être ancien. Repars de <a href="#/">l'accueil</a> ou cherche avec <kbd>⌘</kbd> <kbd>K</kbd>.</p></article></div>`;
}

