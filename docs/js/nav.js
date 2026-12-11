// Barre latérale : le parcours avec sa progression, puis les pages du wiki par groupe.
import { PARCOURS, WIKI } from "./pages.js";
import { overall, stepProgress } from "./progress.js";

const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);

export function buildNav() {
  document.getElementById("nav-parcours").innerHTML = PARCOURS.map((s, i) =>
    `<li data-slug="${s.slug}"><a href="#/parcours/${s.slug}"><span class="tick" aria-hidden="true"></span>` +
    `<span class="nav-num">${i + 1}</span><span>${esc(s.title)}</span></a></li>`).join("");
  document.getElementById("nav-wiki").innerHTML = WIKI.map((g) =>
    `<div class="nav-group"><p class="nav-title">${esc(g.group)}</p><ul class="nav-list">` +
    g.pages.map((p) => `<li><a href="#/wiki/${p.slug}">${esc(p.title)}</a></li>`).join("") +
    `</ul></div>`).join("");
}

export function updateNav(hash) {
  const base = hash.split("/").slice(0, 3).join("/");
  for (const a of document.querySelectorAll(".sidebar nav a")) {
    const here = a.getAttribute("href") === base || (base === "" && a.getAttribute("href") === "#/");
    if (here) a.setAttribute("aria-current", "page"); else a.removeAttribute("aria-current");
  }
  for (const li of document.querySelectorAll("#nav-parcours li")) {
    const { done, total, complete } = stepProgress(li.dataset.slug);
    li.style.setProperty("--p", total ? Math.round((done / total) * 100) : 0);
    li.classList.toggle("is-started", done > 0);
    li.classList.toggle("is-done", complete);
    li.querySelector("a").title = complete ? "Étape terminée" : total ? `${done} sur ${total}` : "";
  }
  const { completed, total } = overall();
  document.getElementById("nav-progress").textContent = `${completed} sur ${total}`;
  document.getElementById("nav-meter").style.width = `${(completed / total) * 100}%`;
}

export { esc };
