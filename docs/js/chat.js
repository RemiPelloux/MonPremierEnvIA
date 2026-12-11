// Le chat en bas à droite : une question sur l'installation, Orca ou Claude, réponse tirée du guide.
import { ask } from "./chat-api.js";
import { renderMarkdown } from "./render.js";
import { ORCA_SVG } from "./ui.js";

const STORE = "mon-env-ia:chat";
const ICONS = {
  send: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M4 12h14M13 6l6 6-6 6"/></svg>`,
  stop: `<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="7" y="7" width="10" height="10" rx="1.5"/></svg>`,
  close: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>`,
  fresh: `<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>`,
};
const BASE_QUESTIONS = ["Claude me demande une permission, je fais quoi\u00a0?", "Le bilan affiche une ligne rouge",
  "C'est quoi un worktree\u00a0?"];

let history = load();
let controller = null;
let el = {};

function load() {
  try { return JSON.parse(localStorage.getItem(STORE)) || []; } catch { return []; }
}
const save = () => localStorage.setItem(STORE, JSON.stringify(history.slice(-30)));

export function initChat(currentPage) {
  document.body.insertAdjacentHTML("beforeend", `
    <button class="chat-launcher" type="button" aria-expanded="false" aria-controls="chat-panel">${ORCA_SVG}<span>Une question&nbsp;?</span></button>
    <section class="chat-panel" id="chat-panel" role="dialog" aria-labelledby="chat-title" hidden>
      <header class="chat-head">
        <div><h2 id="chat-title">Une question&nbsp;?</h2><p>Je réponds à partir de ce guide.</p></div>
        <button class="chat-icon" type="button" data-act="fresh" aria-label="Nouvelle conversation" title="Nouvelle conversation">${ICONS.fresh}</button>
        <button class="chat-icon" type="button" data-act="close" aria-label="Fermer le chat">${ICONS.close}</button>
      </header>
      <div class="chat-log" role="log" aria-live="polite"></div>
      <form class="chat-form">
        <label class="visually-hidden" for="chat-input">Ta question</label>
        <textarea id="chat-input" rows="1" placeholder="Pose ta question…" enterkeyhint="send"></textarea>
        <button class="chat-send" type="submit" aria-label="Envoyer">${ICONS.send}</button>
      </form>
      <p class="chat-note">Réponses écrites par une IA. Relis une commande avant de la lancer.</p>
    </section>`);
  el = {
    launcher: document.querySelector(".chat-launcher"), panel: document.getElementById("chat-panel"),
    log: document.querySelector(".chat-log"), form: document.querySelector(".chat-form"),
    input: document.getElementById("chat-input"), send: document.querySelector(".chat-send"), currentPage,
  };
  wire();
}

function wire() {
  el.launcher.addEventListener("click", () => toggle(el.panel.hidden));
  el.panel.addEventListener("click", (e) => {
    const act = e.target.closest("[data-act]")?.dataset.act;
    if (act === "close") toggle(false);
    if (act === "fresh") { controller?.abort(); history = []; save(); renderLog(); el.input.focus(); }
    const chip = e.target.closest(".chat-chip");
    if (chip) send(chip.textContent);
    if (e.target.closest(".chat-retry")) retry();
    if (e.target.closest('a[href^="#/"]') && window.innerWidth < 640) toggle(false);
  });
  el.panel.addEventListener("keydown", (e) => { if (e.key === "Escape") { toggle(false); el.launcher.focus(); } });
  el.form.addEventListener("submit", (e) => {
    e.preventDefault();
    if (controller) return controller.abort();
    send(el.input.value);
  });
  el.input.addEventListener("keydown", (e) => {
    if (e.key === "Enter" && !e.shiftKey && !e.isComposing) { e.preventDefault(); el.form.requestSubmit(); }
  });
  el.input.addEventListener("input", autosize);
}

function toggle(open) {
  el.panel.hidden = !open;
  el.launcher.setAttribute("aria-expanded", String(open));
  document.body.classList.toggle("chat-open", open);
  if (open) { renderLog(); el.input.focus(); }
}

function autosize() {
  el.input.style.height = "auto";
  el.input.style.height = Math.min(el.input.scrollHeight, 140) + "px";
}

function bubble(role, html) {
  const div = document.createElement("div");
  div.className = `chat-msg chat-${role}`;
  div.innerHTML = html;
  el.log.append(div);
  return div;
}

function answerHTML(md) {
  const root = renderMarkdown(md, { untrusted: true });
  return root.innerHTML;
}

function renderLog() {
  el.log.innerHTML = "";
  if (!history.length) return renderWelcome();
  for (const m of history) {
    if (m.role === "user") bubble("user", "").textContent = m.content;
    else bubble("bot", answerHTML(m.content));
  }
  el.log.scrollTop = el.log.scrollHeight;
}

function renderWelcome() {
  const page = el.currentPage();
  const questions = page?.kind === "parcours" ? [`Je bloque à l'étape « ${page.title} »`, ...BASE_QUESTIONS] : BASE_QUESTIONS;
  bubble("bot", `<p>Bonjour Marine ! Pose-moi une question sur l'installation, Orca, Claude Code ou GitHub.</p>`);
  const chips = document.createElement("div");
  chips.className = "chat-chips";
  for (const q of questions) {
    const b = Object.assign(document.createElement("button"), { type: "button", className: "chat-chip", textContent: q });
    chips.append(b);
  }
  el.log.append(chips);
}

async function send(text) {
  text = text.trim();
  if (!text || controller) return;
  if (!history.length) el.log.innerHTML = "";
  el.log.querySelector(".chat-chips")?.remove();
  history.push({ role: "user", content: text });
  save();
  bubble("user", "").textContent = text;
  el.input.value = "";
  autosize();
  await answer();
}

function retry() {
  el.log.querySelector(".chat-error")?.remove();
  answer();
}

async function answer() {
  const out = bubble("bot", `<p class="chat-typing"><span>Je cherche dans le guide…</span>` +
    `<span class="bulles" aria-hidden="true"><i></i><i></i><i></i></span></p>`);
  out.setAttribute("aria-busy", "true");
  controller = new AbortController();
  setBusy(true);
  let frame = 0;
  try {
    const text = await ask(history, el.currentPage(), {
      signal: controller.signal,
      onThinking: () => { const t = out.querySelector(".chat-typing span"); if (t) t.textContent = "Je réfléchis…"; },
      onText: (md) => {
        cancelAnimationFrame(frame);
        frame = requestAnimationFrame(() => { out.innerHTML = answerHTML(md); el.log.scrollTop = el.log.scrollHeight; });
      },
    });
    cancelAnimationFrame(frame);
    out.innerHTML = answerHTML(text);
    history.push({ role: "assistant", content: text });
    save();
  } catch (err) {
    out.remove();
    if (err.name !== "AbortError") showError();
  } finally {
    out.removeAttribute("aria-busy");
    controller = null;
    setBusy(false);
    el.log.scrollTop = el.log.scrollHeight;
  }
}

function showError() {
  bubble("bot chat-error", `<p>Je n'arrive pas à répondre pour l'instant. Réessaie dans un moment, ou cherche
    dans le guide avec <kbd>⌘</kbd> <kbd>K</kbd>.</p><button class="chat-retry" type="button">Réessayer</button>`);
}

function setBusy(busy) {
  el.send.innerHTML = busy ? ICONS.stop : ICONS.send;
  el.send.setAttribute("aria-label", busy ? "Arrêter la réponse" : "Envoyer");
  el.send.classList.toggle("is-busy", busy);
}
