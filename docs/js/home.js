// L'accueil : reprendre le parcours, la carte de plongée des étapes, le wiki, l'aide-mémoire.
import { PARCOURS, WIKI } from "./pages.js";
import { overall } from "./progress.js";
import { ORCA_SVG } from "./ui.js";

const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);
const INSTALL = "curl -fsSL https://raw.githubusercontent.com/RemiPelloux/MonPremierEnvIA/main/install.sh | bash";
const TOTAL_MIN = PARCOURS.reduce((n, s) => n + s.minutes, 0);

export function homeHTML() {
  const o = overall();
  return `<div class="home">
    <section class="hero">
      <h1 tabindex="-1">Bonjour Marine.</h1>
      <p class="hero-lead">Ton Mac, prêt à coder avec Claude. Suis le parcours une étape à la fois ;
        le wiki et le chat en bas à droite répondent au reste.</p>
      ${heroAction(o)}
    </section>
    <section class="home-section" aria-labelledby="h-parcours">
      <div class="section-head"><h2 id="h-parcours">Le parcours</h2>
        <p>${PARCOURS.length} étapes, environ ${Math.round(TOTAL_MIN / 5) * 5} minutes en tout. Chaque étape descend de 5 mètres.</p></div>
      ${diveHTML(o)}
    </section>
    <section class="home-section" aria-labelledby="h-wiki">
      <div class="section-head"><h2 id="h-wiki">Le wiki</h2>
        <p>Une page par sujet, à garder sous la main. <kbd>⌘</kbd> <kbd>K</kbd> pour chercher.</p></div>
      ${wikiGroupsHTML()}
    </section>
    <section class="home-section" aria-labelledby="h-memo">
      <div class="section-head"><h2 id="h-memo">Aide-mémoire</h2></div>
      <dl class="memo">
        <div><dt><kbd>⌘</kbd> <kbd>J</kbd></dt><dd>Passer d'une tâche à l'autre dans Orca</dd></div>
        <div><dt><kbd>⇧ Maj</kbd> <kbd>Tab</kbd></dt><dd>Mettre Claude en mode plan</dd></div>
        <div><dt><kbd>Échap</kbd></dt><dd>Arrêter Claude</dd></div>
        <div><dt><code>/clear</code></dt><dd>Repartir d'une conversation vide</dd></div>
        <div><dt><code>mon-env-ia --check</code></dt><dd>Le bilan de ton installation</dd></div>
      </dl>
    </section>
  </div>`;
}

function heroAction(o) {
  if (!o.started) {
    return `<div class="code code-sh hero-cmd"><div class="code-bar"><span>À coller dans l'app Terminal</span>` +
      `<button class="copy" type="button">Copier</button></div><pre><code>${INSTALL}</code></pre></div>
      <p class="hero-actions"><a class="btn btn-primary" href="#/parcours/installer">Commencer le parcours</a>
      <span>La première étape explique la commande en détail.</span></p>`;
  }
  if (!o.next) {
    return `<p class="hero-done"><strong>Parcours terminé.</strong> Tout se passe maintenant dans Orca.
      Garde le wiki sous la main.</p><p class="hero-actions"><a class="btn btn-primary" href="#/wiki">Ouvrir le wiki</a></p>`;
  }
  const n = PARCOURS.findIndex((s) => s.slug === o.next.slug);
  return `<a class="resume" href="#/parcours/${o.next.slug}">
      <span class="resume-label">Reprendre là où tu en étais</span>
      <span class="resume-title">Étape ${n + 1} : ${esc(o.next.title)}</span>
      <span class="resume-meter" aria-hidden="true">${o.steps.map((s) =>
        `<span class="${s.complete ? "is-done" : s.slug === o.next.slug ? "is-current" : ""}"></span>`).join("")}</span>
      <span class="resume-foot"><span>${o.completed} étape${o.completed > 1 ? "s" : ""} sur ${o.total}</span>
      <span class="btn btn-primary">Continuer</span></span></a>`;
}

function diveHTML(o) {
  const current = o.next?.slug;
  return `<ol class="dive">` + o.steps.map((s, i) => {
    const state = s.complete ? "is-done" : s.slug === current ? "is-current" : s.done ? "is-started" : "";
    const note = s.complete ? "Fait" : s.done ? `${s.done} sur ${s.total}` : `${s.minutes} min`;
    return `<li class="${state}" style="--i:${i}"><a href="#/parcours/${s.slug}">
      <span class="dive-line" aria-hidden="true"></span>
      <span class="dive-dot" aria-hidden="true">${s.slug === current ? ORCA_SVG : ""}</span>
      <span class="dive-depth">${i === 0 ? "0 m" : "−" + i * 5 + " m"}</span>
      <span class="dive-title">${esc(s.title)}</span>
      <span class="dive-note">${note}</span></a></li>`;
  }).join("") + `</ol>`;
}

export function wikiGroupsHTML(level = 3) {
  return `<div class="wiki-groups">` + WIKI.map((g) => `<section class="wiki-group"><h${level}>${esc(g.group)}</h${level}><ul>` +
    g.pages.map((p) => `<li><a href="#/wiki/${p.slug}"><span class="wiki-link-title">${esc(p.title)}</span>` +
      `<span class="wiki-link-summary">${esc(p.summary)}</span></a></li>`).join("") + `</ul></section>`).join("") + `</div>`;
}
