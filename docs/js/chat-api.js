// Appel au modèle (API au format OpenAI, en flux), avec le guide entier comme connaissance.
import { CHAT } from "./chat-config.js";
import { loadAll } from "./content.js";
import { routeOf } from "./pages.js";

const reveal = () => String.fromCharCode(...CHAT.k.map((n, i) => n ^ CHAT.s.charCodeAt(i % CHAT.s.length)));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let knowledge = null;

async function getKnowledge() {
  if (!knowledge) {
    const all = await loadAll();
    knowledge = all.map(({ page, md }) =>
      `=== ${page.group} > ${page.title} (lien : ${routeOf(page)}) ===\n${md.replace(/^!\[.*$/gm, "").trim()}`).join("\n\n");
  }
  return knowledge;
}

export async function systemPrompt(page) {
  const where = page ? `Marine regarde la page « ${page.title} » (${routeOf(page)}).` : "Marine est sur l'accueil du guide.";
  return `Tu es l'assistant du « Carnet de bord », le guide qui aide Marine à installer et utiliser son environnement de développement avec l'IA sur son Mac : le kit mon-env-ia, Orca, Claude Code, git, GitHub, les skills et les Pelloux guidelines. Rémi a préparé ce kit pour elle.

Règles :
- Réponds en français, tutoie Marine, avec des phrases simples. Elle débute.
- Sois bref : quelques lignes, ou des étapes numérotées quand il y a des actions à faire.
- Appuie-toi d'abord sur le guide ci-dessous, qui décrit exactement son installation. N'invente pas de bouton, de menu ou de commande qui n'y figure pas. Si tu n'es pas sûr, dis-le et propose de lancer \`mon-env-ia --check\` ou de demander à Rémi.
- Quand une page du guide répond, ajoute un lien Markdown vers elle avec son adresse exacte, par exemple [Dépannage](#/wiki/depannage).
- Mets les commandes à taper dans des blocs de code.
- Ne demande jamais de mot de passe, de jeton ni de clé.
- Pour une question sans rapport avec son environnement ou le code avec Claude, réponds en une phrase et ramène-la au guide.

${where}

Le guide :

${await getKnowledge()}`;
}

async function post(body, signal) {
  for (let attempt = 0; ; attempt++) {
    let res, text = "";
    try {
      res = await fetch(CHAT.url, {
        method: "POST", signal, body,
        headers: { "Content-Type": "application/json", Authorization: `Bearer ${reveal()}` },
      });
      if (res.ok) return res;
      text = await res.text();
    } catch (err) {
      if (err.name === "AbortError") throw err;
    }
    // Le service a parfois de courtes coupures : on réessaie, comme le relais de Rémi.
    const transient = !res || [429, 500, 502, 503, 504, 529].includes(res.status) || /upstream_error|temporarily unavailable/.test(text);
    if (!transient || attempt >= 3) throw new Error(res ? `HTTP ${res.status}` : "réseau");
    await sleep(800 * 2 ** attempt);
  }
}

// Envoie la conversation et appelle onText avec la réponse au fur et à mesure.
export async function ask(history, page, { onText, onThinking, signal }) {
  const messages = [{ role: "system", content: await systemPrompt(page) }, ...history.slice(-12)];
  const res = await post(JSON.stringify({ model: CHAT.model, stream: true, max_tokens: 4000, messages }), signal);
  const reader = res.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "", answer = "";
  for (;;) {
    const { value, done } = await reader.read();
    if (done) break;
    buffer += decoder.decode(value, { stream: true });
    const lines = buffer.split("\n");
    buffer = lines.pop();
    for (const line of lines) {
      if (!line.startsWith("data:") || line.includes("[DONE]")) continue;
      const delta = JSON.parse(line.slice(5)).choices?.[0]?.delta || {};
      if (delta.reasoning_content) onThinking();
      if (delta.content) { answer += delta.content; onText(answer); }
    }
  }
  if (!answer.trim()) throw new Error("réponse vide");
  return answer;
}
