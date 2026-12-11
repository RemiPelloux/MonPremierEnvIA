// Petits comportements partagés : copier, agrandir une capture, menu mobile, mouvement.
export const motionOK = () => !matchMedia("(prefers-reduced-motion: reduce)").matches;
const EASE_EAU = "cubic-bezier(0.22, 0.8, 0.24, 1)";

// Une page qui arrive glisse dans le sens du parcours (dir = 1 suivante, -1 précédente, 0 ailleurs).
export function enter(el, dir = 0) {
  if (!el || !motionOK()) return;
  el.animate([{ opacity: 0, transform: `translate(${dir * 28}px, ${dir ? 0 : 10}px)` }, { opacity: 1, transform: "none" }],
    { duration: 340, easing: EASE_EAU });
}

export function riseIn(el) {
  if (!el || !motionOK()) return;
  el.animate([{ opacity: 0, transform: "translateY(-6px)" }, { opacity: 1, transform: "none" }], { duration: 380, easing: EASE_EAU });
}

// Étape terminée : des bulles remontent du bloc « À faire ».
export function bubbles(box, n = 16) {
  if (!box || !motionOK()) return;
  for (let i = 0; i < n; i++) {
    const b = document.createElement("span");
    b.className = "bulle";
    b.setAttribute("aria-hidden", "true");
    b.style.setProperty("--t", `${6 + Math.random() * 11}px`);
    b.style.left = `${4 + Math.random() * 92}%`;
    box.append(b);
    const rise = 80 + Math.random() * 110, drift = (Math.random() - 0.5) * 36;
    b.animate([
      { transform: "translate(0, 0) scale(0.3)", opacity: 0 },
      { opacity: 1, offset: 0.15 },
      { transform: `translate(${drift}px, -${rise}px) scale(1)`, opacity: 0 },
    ], { duration: 1000 + Math.random() * 800, delay: Math.random() * 300, easing: EASE_EAU, fill: "both" })
      .finished.then(() => b.remove(), () => b.remove());
  }
}
export function wireCopy() {
  document.addEventListener("click", async (event) => {
    const button = event.target.closest(".copy");
    if (!button) return;
    const code = button.closest(".code")?.querySelector("code");
    if (!code) return;
    await navigator.clipboard.writeText(code.textContent.trim());
    button.textContent = "Copié";
    button.dataset.done = "";
    setTimeout(() => { button.textContent = "Copier"; delete button.dataset.done; }, 1800);
  });
}

export function wireLightbox() {
  const box = document.getElementById("lightbox");
  const big = box.querySelector("img");
  document.addEventListener("click", (event) => {
    const zoom = event.target.closest(".zoom");
    if (zoom) {
      const img = zoom.querySelector("img");
      big.src = img.currentSrc || img.src;
      big.alt = img.alt;
      box.showModal();
    } else if (event.target === box) {
      box.close();
    }
  });
}

export function wireDrawer() {
  const open = document.getElementById("menu-open");
  const sidebar = document.getElementById("sidebar");
  const scrim = document.getElementById("scrim");
  const set = (state) => {
    document.body.classList.toggle("drawer-open", state);
    open.setAttribute("aria-expanded", String(state));
    scrim.hidden = !state;
    if (state) sidebar.querySelector("a, button")?.focus();
  };
  open.addEventListener("click", () => set(true));
  scrim.addEventListener("click", () => set(false));
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && document.body.classList.contains("drawer-open")) { set(false); open.focus(); }
  });
  return () => set(false);
}

export const ORCA_SVG = `<svg class="orca" viewBox="0 0 64 30" aria-hidden="true"><path d="M8 18 C14 9 32 7 47 11 C55 13 61 16 62 19 C57 23 42 26 25 25 C16 24 11 22 8 18 Z"/><path d="M31 11 L33 1 L39 10 Z"/><path d="M10 18 L1 11 L5 18 L1 25 Z"/><ellipse class="orca-light" cx="50" cy="14.5" rx="4" ry="1.7"/><path class="orca-light" d="M27 23 C37 24 50 22 58 19 C50 22.5 38 24.5 27 23 Z"/></svg>`;
