// Écrit docs/js/chat-config.js à partir de .env : CHAT_API_KEY, et en option CHAT_API_URL et CHAT_MODEL.
// La clé y est brouillée pour échapper aux robots qui scannent GitHub. Ce n'est pas un chiffrement :
// quelqu'un qui lit le code de la page peut la retrouver. Garde une limite de dépense sur la clé.
// Usage : node tools/chat-key.mjs
import { readFileSync, writeFileSync } from "node:fs";
import { randomBytes } from "node:crypto";

const env = Object.fromEntries(readFileSync(new URL("../.env", import.meta.url), "utf8")
  .split("\n").filter((l) => /^\w+=/.test(l))
  .map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1).trim().replace(/^["']|["']$/g, "")]));

if (!env.CHAT_API_KEY) {
  console.error("CHAT_API_KEY manque dans .env (voir .env.example)");
  process.exit(1);
}
const s = randomBytes(12).toString("hex");
const k = [...env.CHAT_API_KEY].map((c, i) => c.charCodeAt(0) ^ s.charCodeAt(i % s.length));
const config = {
  url: env.CHAT_API_URL || "https://codex-everywhere.com/v1/chat/completions",
  model: env.CHAT_MODEL || "deepseek-flash",
  s, k,
};
writeFileSync(new URL("../docs/js/chat-config.js", import.meta.url),
  `// Généré par tools/chat-key.mjs à partir de .env : ne pas modifier à la main.\n` +
  `export const CHAT = ${JSON.stringify(config)};\n`);
console.log(`docs/js/chat-config.js écrit (modèle ${config.model}).`);
