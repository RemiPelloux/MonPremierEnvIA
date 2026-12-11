# Permissions et modes

Claude peut lire tes fichiers, les modifier et lancer des commandes. Par défaut, il te demande la
permission avant chaque modification ou commande.

## Répondre à une demande

Claude affiche ce qu'il veut faire, puis te propose :

- **Yes** : d'accord, cette fois.
- **Yes, and don't ask again** pour ce type d'action : il ne redemandera plus pendant cette
  session. Pratique pour les modifications de fichiers dans ta tâche.
- **No** : refuse, et dis-lui ce que tu veux à la place.

Lis avant d'accepter. Si tu ne comprends pas la commande, réponds non et demande : « Explique-moi
cette commande avant de la lancer. »

> [!WARNING]
> Dis toujours non si Claude veut supprimer des fichiers hors de ton projet, utiliser `sudo`, ou
> lancer `git push --force`, sauf si tu sais exactement pourquoi.

## Les modes

<kbd>⇧ Maj</kbd> <kbd>Tab</kbd> passe d'un mode à l'autre. Le mode actif est écrit sous la zone de
texte.

| Mode | Ce que fait Claude |
|---|---|
| Normal | demande la permission avant chaque modification ou commande |
| Accepter les modifications | modifie les fichiers sans demander, mais demande avant les commandes |
| Plan | réfléchit et propose un plan, sans rien toucher |

Commence une tâche en mode plan, valide le plan, puis laisse-le travailler en mode normal.

## Arrêter Claude

<kbd>Échap</kbd> l'arrête tout de suite, même au milieu d'une action. Tu peux ensuite corriger sa
direction.

## Et le mode Yolo d'Orca ?

La case **Yolo / Dangerously skip permissions** lance Claude sans aucune demande de permission. C'est
rapide, mais tu ne vois plus ce qu'il fait avant qu'il le fasse. Garde-la décochée tant que tu
débutes.
