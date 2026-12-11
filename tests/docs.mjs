// Vérifie le wiki : chaque page listée a son fichier, chaque fichier est listé,
// chaque lien et chaque image pointent vers un fichier qui existe. Usage : node tests/docs.mjs
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { ALL_PAGES, IMAGE_SIZES } from "../docs/js/pages.js";

const docs = resolve(dirname(fileURLToPath(import.meta.url)), "../docs");
const errors = [];
const listed = new Set(ALL_PAGES.map((p) => `${p.kind}/${p.slug}.md`));

for (const kind of ["parcours", "wiki"]) {
  for (const file of readdirSync(join(docs, "content", kind))) {
    if (!listed.has(`${kind}/${file}`)) errors.push(`${kind}/${file} n'est pas listé dans docs/js/pages.js`);
  }
}

for (const page of ALL_PAGES) {
  const rel = `content/${page.kind}/${page.slug}.md`;
  const path = join(docs, rel);
  if (!existsSync(path)) { errors.push(`${rel} manque`); continue; }
  const md = readFileSync(path, "utf8");
  if (!md.startsWith("# ")) errors.push(`${rel} : doit commencer par un titre « # »`);
  if (page.kind === "parcours" && !/^- \[ \] /m.test(md)) errors.push(`${rel} : une étape a besoin d'une liste « À faire »`);
  for (const [, target] of md.matchAll(/\]\(([^)\s]+)(?:\s+"[^"]*")?\)/g)) {
    if (/^(https?:|#)/.test(target)) continue;
    const file = target.split("#")[0];
    if (!existsSync(join(dirname(path), file))) errors.push(`${rel} : lien cassé vers ${target}`);
    if (file.endsWith(".webp") && !IMAGE_SIZES[file.split("/").pop()]) errors.push(`${rel} : ${file} manque dans IMAGE_SIZES`);
  }
}

if (errors.length) {
  console.error(errors.map((e) => "  ✗ " + e).join("\n"));
  process.exit(1);
}
console.log(`Wiki OK : ${ALL_PAGES.length} pages, liens et images vérifiés.`);
