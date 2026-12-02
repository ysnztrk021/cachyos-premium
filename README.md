# CachyOS Premium — Midnight Glass

Personnalisation de KDE Plasma 6, développée sur CachyOS Plasma 6.8.3 / Wayland. Ce dépôt n'est pas une distribution Linux indépendante. Installation vierge non encore validée.

## Installation

Depuis le dossier du projet, en utilisateur normal :

```sh
./install.sh --check
./install.sh --apply
```

Les ressources doivent déjà être présentes dans le dépôt. Dépendances principales : Python 3, Plasma Workspace, Plasma Desktop, Kvantum. Installer les paquets manquants via le gestionnaire de paquets de CachyOS (éviter les mises à niveau partielles). Le script ne télécharge aucun paquet et ne compile pas d'AUR automatiquement.

`--apply --layout` remplace la disposition des panneaux après confirmation. Ne pas utiliser sur un bureau déjà personnalisé sans sauvegarde. La disposition adaptative multi-écrans reste à valider.

## Options facultatives

- `--rounded-corners` : exige une version du plugin déjà installée et compatible avec KWin actif. Applique le groupe Round-Corners et charge l'effet. Reconnexion éventuellement nécessaire. Ne compile pas le plugin.
- `--plymouth` : exige Plymouth, mkinitcpio, le hook plymouth et le paramètre splash déjà configurés. Installe le thème et reconstruit les initramfs après confirmation. En cas d'échec, tentative de retour au thème antérieur ; ne pas redémarrer tant que la reconstruction n'a pas réussi.
- `--login-manager` : installe les ressources globales après confirmation. Puis ouvrir `kcmshell6 kcm_plasmalogin`, appliquer la configuration Plasma et choisir le fond CachyOS Premium. Ne change ni PAM ni autologin, ne redémarre pas le service.
- `--full` : applique le thème et lance les trois options précédentes. N'écrase pas la disposition des panneaux sauf avec `--layout`. Les étapes sont indépendantes, pas une transaction globale.

## Restauration

Les sauvegardes utilisateur sont dans `~/.local/state/cachyos-premium/` (ou XDG_STATE_HOME). Quitter complètement la session Plasma, passer dans un TTY et lancer `./install.sh --restore CHEMIN` sans sudo. Si plusieurs étapes ont créé des sauvegardes, restaurer dans l'ordre inverse.

Les sauvegardes système sont dans `/var/lib/cachyos-premium/backups/`. `./install.sh --restore-system CHEMIN` restaure les ressources de l'étape indiquée et, pour Plymouth, reconstruit les initramfs. Les réglages du module de connexion modifiés manuellement doivent être restaurés séparément. Ne pas redémarrer après une erreur de reconstruction.

L'écran de verrouillage personnalisé reste expérimental, jamais activé par cet installateur. Les animations KWin ne sont pas personnalisées.

## Publication

Avant distribution : vérifier les licences de chaque ressource dérivée (KDE, Kvantum, CachyOS et autres), les crédits, et les chemins/données personnels présents dans l'export KDE et ses captures. Ne pas publier de sauvegardes privées. Aucun droit de redistribution global n'est affirmé ici. Tester sur une VM vierge, puis tester la restauration.

Références : https://wiki.archlinux.org/title/Plymouth ; https://github.com/KDE/plasma-login-manager

## Audit de préparation (2 décembre 2026)

Le fichier de disposition source est désormais portable et ne contient plus l'historique de positions des raccourcis du bureau. Les aperçus exportés depuis la session ont été remplacés par des aperçus du fond seul pour éviter de diffuser des informations personnelles. Les scripts de génération sont historiques : ils peuvent créer des sauvegardes et ne doivent pas être relancés pour installer le thème. Voir `THIRD-PARTY-NOTICES.md` pour les licences non résolues. Cette archive est destinée à un usage privé jusqu'à validation des droits et des tests réels.
