// Cases cochées, gardées dans le navigateur. Un événement « progress » prévient les vues.
import { PARCOURS } from "./pages.js";

const KEY = "mon-env-ia:v2";
const totals = new Map(); // slug d'étape -> nombre de cases
let checked = load();

function load() {
  try { return new Set(JSON.parse(localStorage.getItem(KEY)) || []); } catch { return new Set(); }
}
function save() {
  localStorage.setItem(KEY, JSON.stringify([...checked]));
  document.dispatchEvent(new CustomEvent("progress"));
}

export const todoId = (slug, i) => `${slug}:${i}`;
export const isChecked = (id) => checked.has(id);
export const setTotal = (slug, n) => totals.set(slug, n);

export function setChecked(id, value) {
  if (value) checked.add(id); else checked.delete(id);
  save();
}

export function resetAll() {
  checked = new Set();
  save();
}

export function stepProgress(slug) {
  const total = totals.get(slug) || 0;
  let done = 0;
  for (let i = 0; i < total; i++) if (checked.has(todoId(slug, i))) done++;
  return { done, total, complete: total > 0 && done === total };
}

export function overall() {
  const steps = PARCOURS.map((s) => ({ ...s, ...stepProgress(s.slug) }));
  const completed = steps.filter((s) => s.complete).length;
  const next = steps.find((s) => !s.complete) || null;
  const started = steps.some((s) => s.done > 0);
  return { steps, completed, total: steps.length, next, started };
}

// Les autres onglets du navigateur restent à jour.
window.addEventListener("storage", (e) => {
  if (e.key !== KEY) return;
  checked = load();
  document.dispatchEvent(new CustomEvent("progress"));
});
