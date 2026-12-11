# CLAUDE.md, la mémoire de Claude

Claude ne se souvient pas d'une conversation à l'autre. Les fichiers `CLAUDE.md` lui donnent les
consignes à relire à chaque fois.

## Tes consignes pour tous les projets

`~/.claude/CLAUDE.md` vaut pour tous tes projets. L'installeur y a ajouté un bloc qui lui demande de :

- répondre en français, simplement, en expliquant les termes techniques ;
- dire ce qu'il va faire avant de le faire ;
- demander avant toute action difficile à annuler ;
- ne jamais écrire de mot de passe dans un fichier suivi par git ;
- suivre les [Pelloux guidelines](pelloux.md) et utiliser les bons [skills](skills.md).

Ce bloc est entre deux marqueurs `mon-env-ia`. Relancer `mon-env-ia` le met à jour. Tu peux écrire
tes propres consignes au-dessus ou en dessous : elles sont gardées.

## Les consignes d'un projet

Dans un projet, tape `/init` : Claude lit le projet et écrit un `CLAUDE.md` à sa racine. Complète-le
avec ce qu'il doit savoir :

- à quoi sert le projet et pour qui ;
- comment le lancer et le tester ;
- tes préférences : couleurs, ton des textes, ce qu'il ne faut pas toucher.

Fais un commit de ce fichier : il fait partie du projet.

## Ajouter une consigne en cours de route

Demande-le simplement : « Ajoute dans le CLAUDE.md du projet que les textes sont toujours en
français. » La commande `/memory` ouvre aussi ces fichiers pour les modifier.
