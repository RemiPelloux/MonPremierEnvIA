// Chargement des pages Markdown, avec un cache, et leur texte brut pour la recherche et le chat.
import { ALL_PAGES } from "./pages.js";

const cache = new Map();
export const mdUrl = (page) => new URL(`content/${page.kind}/${page.slug}.md`, document.baseURI).href;

export async function loadPage(page) {
  const key = page.kind + "/" + page.slug;
  if (!cache.has(key)) {
    cache.set(key, fetch(mdUrl(page)).then((r) => {
      if (!r.ok) throw new Error(`${r.status} ${key}`);
      return r.text();
    }));
  }
  return cache.get(key);
}

export async function loadAll() {
  const texts = await Promise.all(ALL_PAGES.map((p) => loadPage(p).catch(() => "")));
  return ALL_PAGES.map((page, i) => ({ page, md: texts[i] }));
}

export const countTodos = (md) => (md.match(/^\s*[-*] \[[ xX]\] /gm) || []).length;

// Texte lisible sans la syntaxe Markdown : pour chercher et pour les extraits.
export function plainText(md) {
  return md
    .replace(/!\[[^\]]*\]\([^)]*\)/g, "")
    .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1")
    .replace(/<\/?kbd>/g, "")
    .replace(/^```.*$/gm, "")
    .replace(/^\s*[-*] \[[ xX]\] /gm, "")
    .replace(/^\|?[-| ]+\|?$/gm, "")
    .replace(/[#>*`|]/g, " ")
    .replace(/\[!(NOTE|TIP|WARNING|IMPORTANT)\]/g, "")
    .replace(/\s+/g, " ")
    .trim();
}

export function headingsOf(md) {
  return [...md.matchAll(/^##\s+(.+)$/gm)].map((m) => ({ text: m[1].trim(), id: slugify(m[1]) }));
}

export function slugify(text) {
  return text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase()
    .replace(/<[^>]+>/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
}
