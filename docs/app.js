// Guide de Marine : boutons Copier, listes « À faire » gardées dans le navigateur,
// jauge de profondeur avec l'orque qui suit la lecture, captures agrandissables.
const STORAGE_KEY = "mon-env-ia:todo";
const chapters = [...document.querySelectorAll(".chapter[data-depth]")];
const list = document.getElementById("gauge-list");
const marker = document.getElementById("marker");
const rail = document.querySelector(".rail");
const railFill = document.getElementById("rail-fill");
const bar = document.getElementById("gauge-bar");
const statusText = document.getElementById("gauge-status");
const isNarrow = () => window.innerWidth <= 900;
let currentId = chapters[0].id;

function loadChecked() {
  try { return new Set(JSON.parse(localStorage.getItem(STORAGE_KEY)) || []); }
  catch { return new Set(); }
}
const checked = loadChecked();
const save = () => localStorage.setItem(STORAGE_KEY, JSON.stringify([...checked]));
const boxesOf = (chapter) => [...chapter.querySelectorAll(".todo input[data-id]")];

function progressOf(chapter) {
  const boxes = boxesOf(chapter);
  const done = boxes.filter((b) => checked.has(b.dataset.id)).length;
  return { done, total: boxes.length, complete: boxes.length > 0 && done === boxes.length };
}

function addCopyButtons() {
  for (const block of document.querySelectorAll(".cmd")) {
    const button = document.createElement("button");
    button.type = "button";
    button.className = "copy";
    button.textContent = "Copier";
    button.addEventListener("click", async () => {
      await navigator.clipboard.writeText(block.querySelector("code").textContent.trim());
      button.textContent = "Copié";
      button.dataset.done = "";
      setTimeout(() => { button.textContent = "Copier"; delete button.dataset.done; }, 1800);
    });
    block.append(button);
  }
}

function buildGauge() {
  for (const chapter of chapters) {
    const depth = chapter.dataset.depth === "0" ? "0" : "−" + chapter.dataset.depth;
    const li = document.createElement("li");
    li.dataset.target = chapter.id;
    li.innerHTML = `<a href="#${chapter.id}"><span class="tick"></span>` +
      `<span class="m">${depth} m</span><span class="t">${chapter.dataset.short}</span></a>`;
    list.append(li);
  }
}

function renderTodos() {
  for (const chapter of chapters) {
    for (const box of boxesOf(chapter)) box.checked = checked.has(box.dataset.id);
    const { done, total, complete } = progressOf(chapter);
    const todo = chapter.querySelector(".todo");
    todo.classList.toggle("is-complete", complete);
    todo.querySelector(".todo-count").textContent = complete ? "Fait" : `${done} sur ${total}`;
  }
}

function renderGauge() {
  const items = [...list.children];
  let deepest = -1;
  items.forEach((li, i) => {
    const { done, total, complete } = progressOf(chapters[i]);
    li.style.setProperty("--p", total ? Math.round((done / total) * 100) : 0);
    li.classList.toggle("is-started", done > 0);
    li.classList.toggle("is-done", complete);
    if (complete) deepest = i;
  });
  const center = (li) => list.offsetTop + li.offsetTop + li.offsetHeight / 2;
  const top = center(items[0]);
  rail.style.top = `${top}px`;
  rail.style.height = `${center(items[items.length - 1]) - top}px`;
  railFill.style.height = deepest < 0 ? "0" : `${center(items[deepest]) - top}px`;
  const completed = chapters.filter((c) => progressOf(c).complete).length;
  bar.style.width = `${(completed / chapters.length) * 100}%`;
  renderStatus(completed);
}

function renderStatus(completed = chapters.filter((c) => progressOf(c).complete).length) {
  if (isNarrow()) {
    const chapter = document.getElementById(currentId);
    statusText.textContent = `${chapter.querySelector(".depth-label").textContent} : ${chapter.dataset.short}`;
  } else if (completed === chapters.length) {
    statusText.textContent = "Tout est fait. Bonne plongée !";
  } else {
    statusText.textContent = `${completed} étape${completed > 1 ? "s" : ""} sur ${chapters.length}`;
  }
}

function setCurrent(id) {
  currentId = id;
  for (const li of list.children) {
    const isCurrent = li.dataset.target === id;
    li.classList.toggle("is-current", isCurrent);
    if (!isCurrent) continue;
    const y = list.offsetTop + li.offsetTop + li.offsetHeight / 2 - marker.getBoundingClientRect().height / 2;
    marker.style.setProperty("--y", `${y}px`);
  }
  renderStatus();
}

function watchReading() {
  const observer = new IntersectionObserver((entries) => {
    const visible = entries.filter((e) => e.isIntersecting);
    if (visible.length) setCurrent(visible[0].target.id);
  }, { rootMargin: "-30% 0px -60% 0px" });
  chapters.forEach((chapter) => observer.observe(chapter));
}

function render() { renderTodos(); renderGauge(); }

function wireTodos() {
  document.addEventListener("change", (event) => {
    const id = event.target.dataset && event.target.dataset.id;
    if (!id) return;
    if (event.target.checked) checked.add(id); else checked.delete(id);
    save();
    render();
  });
  document.getElementById("reset").addEventListener("click", () => {
    if (!checked.size || !confirm("Décocher toutes les étapes ?")) return;
    checked.clear();
    save();
    render();
  });
  document.getElementById("resume").addEventListener("click", () => {
    const next = chapters.find((c) => !progressOf(c).complete) || chapters[chapters.length - 1];
    // Étape commencée : on va droit à sa liste. Sinon, au début de l'étape.
    (progressOf(next).done > 0 ? next.querySelector(".todo") : next).scrollIntoView({ block: "start" });
  });
}

function wireLightbox() {
  const box = document.getElementById("lightbox");
  const big = box.querySelector("img");
  document.addEventListener("click", (event) => {
    const zoom = event.target.closest(".zoom");
    if (zoom) {
      const img = zoom.querySelector("img");
      big.src = img.currentSrc || img.src;
      big.alt = img.alt;
      box.showModal();
      return;
    }
    if (event.target === box) box.close(); // clic sur le fond
  });
}

addCopyButtons();
buildGauge();
wireTodos();
wireLightbox();
render();
setCurrent(currentId);
watchReading();
const relayout = () => { renderGauge(); setCurrent(currentId); };
window.addEventListener("resize", relayout);
document.fonts.ready.then(relayout);
