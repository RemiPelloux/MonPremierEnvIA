# Git en cinq minutes

git garde l'historique de ton projet : chaque version enregistrée, qui l'a faite et pourquoi. Tu
peux toujours revenir en arrière.

## Les mots

**Dépôt (repo).** Le dossier du projet, avec son historique.

**Commit.** Un point de sauvegarde, avec un message qui dit ce qui a changé. On ne commit pas à
chaque ligne : un commit par changement qui a du sens.

**Branche.** Une ligne d'historique parallèle. `main` est la principale. Chaque tâche d'Orca a sa
branche, pour essayer sans risque.

**Worktree.** Une branche ouverte dans son propre dossier. C'est ce qu'Orca crée pour chaque tâche.
Voir [Les worktrees](worktrees.md).

**Fusion (merge).** Faire entrer le travail d'une branche dans `main`.

## Le chemin d'une tâche

```text
main ──●──────────────────●── (la tâche est fusionnée)
        \                /
page-contact ●───●───●──
          (des commits sur la branche de la tâche)
```

1. Orca crée la branche `page-contact` à partir de `main`.
2. Claude travaille, tu fais des commits sur cette branche.
3. Une pull request fusionne la branche dans `main`. Voir [GitHub et les pull requests](github.md).

## Revenir en arrière

Demande à Claude : « Annule mes changements non commités sur index.html » ou « Reviens à l'état du
commit d'hier ». Il te montrera la commande avant de la lancer.
