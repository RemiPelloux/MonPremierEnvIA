# Dépannage

Quelque chose ne marche pas ? Commence par le bilan, puis cherche ton cas ci-dessous.

## Le bilan

Dans un terminal d'Orca (le **+** des onglets, puis **New Terminal**) :

```sh
mon-env-ia --check
```

Chaque ligne rouge est un élément qui manque. Pour réparer, lance `mon-env-ia` : ce qui est déjà en
place est gardé.

## Les cas fréquents

**« command not found ».** Le terminal a été ouvert avant l'installation. Ferme-le et ouvres-en un
nouveau.

**Claude n'est plus connecté.** Dans Claude, tape `/login`.

**GitHub refuse l'envoi.** Relance `mon-env-ia` : il reconnecte ton compte GitHub.

**Orca ne voit pas tes dossiers.** Réglages Système, Confidentialité et sécurité, Fichiers et
dossiers : autorise Orca.

**La commande `orca` est introuvable.** Dans Orca, réglages (<kbd>⌘</kbd> <kbd>,</kbd>), section
**Orca CLI** : active **Shell command**.

![Réglages d'Orca, section Orca CLI : interrupteur Shell command.](../../img/orca-reglage-cli.webp "Réglages, General, Orca CLI.")

**Create project échoue.** git ne connaît pas encore ton nom. Relance `mon-env-ia`, il te le
demandera.

**Le site ne s'affiche pas dans le navigateur.** Demande à Claude de relancer le site, puis recharge
avec <kbd>⌘</kbd> <kbd>R</kbd>.

## Demander de l'aide

Le journal de l'installation est dans `~/.mon-env-ia.log`. Confie-le à Claude :

```prompt
Lis ~/.mon-env-ia.log et dis-moi ce qui a échoué, puis comment le réparer.
```

Sinon, pose ta question au chat en bas à droite de ce guide, ou envoie à Rémi une capture d'écran
(<kbd>⌘</kbd> <kbd>⇧ Maj</kbd> <kbd>4</kbd>) et le résultat de `mon-env-ia --check`.
