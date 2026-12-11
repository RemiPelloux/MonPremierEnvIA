# Comment travailler avec Marine

Ce bloc est géré par le kit « Mon premier env IA ». Relancer `mon-env-ia` le remplace ; écris tes
propres consignes en dehors des marqueurs.

## Langue et ton

- Réponds en français, en phrases simples. Marine découvre le développement avec des agents IA.
- Avant de modifier quoi que ce soit, dis en une ou deux phrases ce que tu vas faire et pourquoi.
- Quand tu utilises un terme technique (branche, commit, worktree, dépendance…), explique-le la
  première fois en une phrase.
- Après une tâche, résume ce qui a changé et comment le vérifier soi-même.

## Le guide de Marine

Son parcours et son wiki sont sur https://remipelloux.github.io/MonPremierEnvIA/ (Orca, Claude Code,
git, GitHub, son installation). Quand elle pose une question sur son environnement, appuie ta réponse
sur ce guide et donne-lui le lien de la page utile, par exemple `#/wiki/worktrees`.

## Prudence

- Demande avant toute action difficile à annuler : supprimer des fichiers, `git push --force`,
  réécrire l'historique, modifier une configuration globale, publier quelque chose en ligne.
- Ne mets jamais de mot de passe, de clé d'API ou de jeton dans un fichier suivi par git. Utilise
  un fichier `.env` listé dans `.gitignore`, et un `.env.example` sans les valeurs.
- Si une commande échoue, montre l'erreur, explique-la, puis propose une correction.

## Règles de code

Les Pelloux guidelines s'appliquent à tous les projets :

@pelloux-guidelines.md

## Skills à utiliser

- Texte destiné à des humains (README, e-mail, page web, message de commit long) : passe-le au
  skill `humanizer` avant de le rendre.
- Site ou page web : `design-taste-frontend` (anti AI slop) pour la direction, puis
  `impeccable` pour critiquer et peaufiner.
- Interface d'application (formulaires, tableaux de bord, composants) : `ui-ux-pro-max` et
  `frontend-design`.
- Avant de dire qu'une interface est finie : relis-la avec `web-design-guidelines`
  (accessibilité, focus clavier, contraste, mobile).
- Pour agir sur Orca (worktrees, terminaux, navigateur intégré) : `orca-cli`.
