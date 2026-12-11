// La liste des pages. Ajouter une page au wiki : écrire content/wiki/<slug>.md, puis l'ajouter ici.
export const REPO = "RemiPelloux/MonPremierEnvIA";

export const PARCOURS = [
  { slug: "installer", title: "Installer en une commande", minutes: 15 },
  { slug: "ouvrir-orca", title: "Ouvrir Orca", minutes: 3 },
  { slug: "creer-projet", title: "Créer ton premier projet", minutes: 2 },
  { slug: "connecter-claude", title: "Ouvrir Claude et te connecter", minutes: 3 },
  { slug: "lier-github", title: "Sauvegarder sur GitHub", minutes: 3 },
  { slug: "premiere-tache", title: "Lancer une tâche", minutes: 3 },
  { slug: "parler-a-claude", title: "Demander à Claude", minutes: 10 },
  { slug: "voir-resultat", title: "Voir le résultat", minutes: 3 },
  { slug: "relire-envoyer", title: "Relire et publier", minutes: 5 },
];

export const WIKI = [
  { group: "Orca", pages: [
    { slug: "orca", title: "Visite d'Orca", summary: "Les trois zones de la fenêtre et les réglages utiles." },
    { slug: "worktrees", title: "Les worktrees", summary: "Une copie du projet par tâche, pour essayer sans risque." },
    { slug: "navigateur", title: "Le navigateur intégré", summary: "Voir ton site à côté de Claude." },
    { slug: "git-dans-orca", title: "Le panneau Git", summary: "Relire les changements, faire un commit, publier." },
  ] },
  { group: "Claude Code", pages: [
    { slug: "bien-demander", title: "Bien demander", summary: "Écrire une demande que Claude comprend du premier coup." },
    { slug: "permissions", title: "Permissions et modes", summary: "Quand dire oui, et le mode plan." },
    { slug: "commandes", title: "Commandes et raccourcis", summary: "Les touches et les commandes / utiles." },
    { slug: "claude-md", title: "CLAUDE.md, la mémoire de Claude", summary: "Les consignes qu'il relit à chaque fois." },
    { slug: "skills", title: "Tes skills", summary: "Les savoir-faire installés, et quand les appeler." },
  ] },
  { group: "Git et GitHub", pages: [
    { slug: "git", title: "Git en cinq minutes", summary: "Commit, branche, fusion : les mots et le chemin d'une tâche." },
    { slug: "github", title: "GitHub et les pull requests", summary: "Sauvegarder en ligne, relire et fusionner." },
  ] },
  { group: "Ton installation", pages: [
    { slug: "installeur", title: "Ce qui est installé", summary: "Les outils, tes commandes, où sont les fichiers." },
    { slug: "pelloux", title: "Les Pelloux guidelines", summary: "Les dix règles de code que suit Claude." },
    { slug: "depannage", title: "Dépannage", summary: "Le bilan et les problèmes fréquents." },
    { slug: "glossaire", title: "Glossaire", summary: "Les mots du métier, en une phrase." },
  ] },
];

// Dimensions des captures, pour réserver leur place avant le chargement.
export const IMAGE_SIZES = {
  "claude-connexion.webp": [810, 414], "orca-ajouter-projet.webp": [568, 410],
  "orca-bienvenue.webp": [1100, 624], "orca-commit.webp": [1440, 900],
  "orca-creer-projet.webp": [568, 404], "orca-menu-onglet.webp": [550, 310],
  "orca-navigateur.webp": [1440, 900], "orca-nouveau-worktree.webp": [568, 576],
  "orca-projet.webp": [1440, 900], "orca-publier.webp": [350, 255],
  "orca-reglage-cli.webp": [830, 420], "orca-worktree-claude.webp": [1440, 900],
};

export const WIKI_PAGES = WIKI.flatMap((g) => g.pages.map((p) => ({ ...p, group: g.group })));
export const ALL_PAGES = [
  ...PARCOURS.map((p, i) => ({ ...p, kind: "parcours", index: i, group: "Parcours" })),
  ...WIKI_PAGES.map((p) => ({ ...p, kind: "wiki" })),
];

export const findPage = (kind, slug) => ALL_PAGES.find((p) => p.kind === kind && p.slug === slug);
export const routeOf = (page, anchor) => `#/${page.kind}/${page.slug}${anchor ? "/" + anchor : ""}`;
