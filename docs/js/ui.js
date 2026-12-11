// Petits comportements partagés : copier, agrandir une capture, menu mobile.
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
