// Guide de Marine : boutons Copier, étapes cochées (gardées dans le navigateur),
// jauge de profondeur avec l'orque qui suit la lecture.
const STORAGE_KEY = "mon-env-ia:done";
const chapters = [...document.querySelectorAll(".chapter[data-depth]")];
const list = document.getElementById("gauge-list");
const marker = document.getElementById("marker");
const railFill = document.getElementById("rail-fill");
const bar = document.getElementById("gauge-bar");
const statusText = document.getElementById("gauge-status");
const rail = document.querySelector(".rail");
const isNarrow = () => window.innerWidth <= 900;
let currentId = chapters[0].id;

function loadDone() {
  try { return new Set(JSON.parse(localStorage.getItem(STORAGE_KEY)) || []); }
  catch { return new Set(); }
}
const done = loadDone();
const save = () => localStorage.setItem(STORAGE_KEY, JSON.stringify([...done]));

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
    const li = document.createElement("li");
    li.dataset.target = chapter.id;
    li.innerHTML = `<a href="#${chapter.id}"><span class="tick"></span>` +
      `<span class="m">${chapter.dataset.depth === "0" ? "0" : "−" + chapter.dataset.depth} m</span>` +
      `<span class="t">${chapter.dataset.short}</span></a>`;
    list.append(li);
  }
}

function renderProgress() {
  const items = [...list.children];
  let deepest = -1;
  items.forEach((li, i) => {
    const isDone = done.has(li.dataset.target);
    li.classList.toggle("is-done", isDone);
    if (isDone) deepest = i;
  });
  for (const chapter of chapters) chapter.querySelector(".done input").checked = done.has(chapter.id);
  bar.style.width = `${(done.size / chapters.length) * 100}%`;
  const center = (li) => list.offsetTop + li.offsetTop + li.offsetHeight / 2;
  const top = center(items[0]);
  rail.style.top = `${top}px`;
  rail.style.height = `${center(items[items.length - 1]) - top}px`;
  railFill.style.height = deepest < 0 ? "0" : `${center(items[deepest]) - top}px`;
  renderStatus();
}

function renderStatus() {
  const count = done.size;
  if (isNarrow()) {
    const chapter = document.getElementById(currentId);
    statusText.textContent = `${chapter.querySelector(".depth-label").textContent} : ${chapter.dataset.short}`;
  } else if (count === chapters.length) {
    statusText.textContent = "Tout est fait. Bonne plongée !";
  } else {
    statusText.textContent = `${count} étape${count > 1 ? "s" : ""} faite${count > 1 ? "s" : ""} sur ${chapters.length}`;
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

function wireCheckboxes() {
  for (const chapter of chapters) {
    chapter.querySelector(".done input").addEventListener("change", (event) => {
      if (event.target.checked) done.add(chapter.id); else done.delete(chapter.id);
      save();
      renderProgress();
    });
  }
  document.getElementById("reset").addEventListener("click", () => {
    done.clear();
    save();
    renderProgress();
  });
}

addCopyButtons();
buildGauge();
wireCheckboxes();
renderProgress();
setCurrent(chapters[0].id);
watchReading();
const relayout = () => { renderProgress(); setCurrent(currentId); };
window.addEventListener("resize", relayout);
document.fonts.ready.then(relayout);
