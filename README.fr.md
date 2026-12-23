# NexCatalog

[English](README.md) · [Deutsch](README.de.md) · **Français**

Catalogue de butin pour WildStar (API 16), dans l'esprit d'AtlasLoot : indique quel boss lâche quels objets
dans les aventures, donjons et raids, avec une liste de souhaits qui vous alerte quand un objet voulu tombe.
Conçu pour les serveurs [Bezgelor](https://github.com/voxan-dev/bezgelor), mais fonctionne avec tout client API 16.

Basé sur l'addon **Catalog** de Zhevron (Thomas Lokshall, 2014, API 9).

![Aperçu de NexCatalog : journal d'instances et vue du butin (français)](docs/preview.fr.png)

*Aperçu dessiné à partir de la mise en page et des couleurs de l'addon (pas une capture d'écran) ; page d'accueil du journal d'instances et vue du butin d'une instance ; les images des tuiles sont des aplats de couleur.*

## Installation

1. Téléchargez `Catalog-<version>.zip` depuis les [releases](https://github.com/voxan-dev/NexCatalog/releases).
2. Décompressez-le dans `%APPDATA%\NCSOFT\WildStar\Addons\`, de sorte qu'un dossier `Catalog` contienne `toc.xml`.
3. En jeu, tapez `/reloadui` ou reconnectez-vous.

Installation directe depuis le dépôt : copiez son contenu dans `Addons\Catalog`
(le dossier doit s'appeler `Catalog`). Le jeu n'a pas besoin de `tools/` ni des fichiers Git.

## Utilisation

Le catalogue fonctionne comme un journal d'instances : la page d'accueil affiche les aventures, donjons et raids sous forme de vignettes
(onglets en bas, tri par niveau ou par nom, couleur du niveau : rouge = trop bas, vert = adapté, gris = trivial).
Un clic sur une vignette ouvre l'instance avec ses boss à gauche et les onglets **Aperçu**, **Butin** et **Carte**
à droite. La recherche filtre les vignettes sur la page d'accueil et le butin dans une instance ;
le butin peut aussi être filtré par type d'objet.


| Commande | Effet |
|---|---|
| `/catalog` ou `/loot` | Ouvrir/fermer le catalogue (aussi depuis le menu de l'interface) |
| `/catalogreset` | Réinitialiser la position de la fenêtre |

- **Ctrl + clic droit** sur un objet : aperçu dans la cabine d'essayage (ou aperçu de décoration)
- **Maj + clic droit** : lier l'objet dans le chat
- **Étoile** : ajouter l'objet à la liste de souhaits ; une alerte s'affiche quand il tombe
- Les types d'objets peuvent être affichés ou masqués depuis leur ligne de type
- L'onglet Carte affiche la carte d'instance du client (expérimental ; changer de niveau avec les flèches)
- **Langue :** Auto (client du jeu), Deutsch, English ou Français – à changer dans la fenêtre des réglages ; le choix est enregistré pour le compte et s'applique immédiatement.

## Contenu inclus

| Type | Contenu |
|---|---|
| Aventures | Riot in the Void, Hycrest Insurrection, War of the Wilds, Siege of Tempest Refuge, Crimelords of Whitevale, Malgrave Trail, Bay of Betrayal |
| Donjons | Stormtalon's Lair, Ruins of Kel Voreth, Skullcano Island, Sanctuary of the Swordmaiden, Protogames Academy, Ultimate Protogames, Coldblood Citadel (butin Prime uniquement, sans boss) |
| Raids | Genetic Archives, The Datascape, Initialization Core Y-83, Redmoon Terror |

### Pas encore inclus

| Type | Contenu | Raison |
|---|---|---|
| Donjon | Coldblood Citadel (boss) | absent du dump Jabbithole (sorti après la version 7 du jeu) |

Dans les instances couvertes, certains boss n'ont aucun butin car Jabbithole ne l'a jamais enregistré
(par ex. Icebox Mk. 2 dans Protogames Academy, Mondo's Monstrosity dans Ultimate Protogames).

## Origine des données

La base d'origine date de 2014. Bay of Betrayal, Protogames Academy, Ultimate Protogames, The Datascape et Y-83 sont générés
à partir d'un dump de données Jabbithole (versions du jeu jusqu'à 7). Limites :

- Carbine gardait les tables de butin côté serveur ; le client ne contient aucune correspondance boss → objet.
  Jabbithole était alimenté par les joueurs, les listes peuvent donc être incomplètes.
- Les nouvelles entrées n'ont que des noms anglais.
- Protogames Academy : le butin n'a été enregistré que pour un seul des boss aléatoires d'une salle ;
  les autres reçoivent le butin de leur salle (hypothèse).
- Y-83 : le butin n'a été enregistré que pour le raid entier, il est donc groupé par niveau d'objet (106/116/120).
- Bay of Betrayal : les lieutenants aléatoires sont regroupés en une entrée ; aucun équipement n'est enregistré pour Calidor Antevian.
- The Datascape : seulement les objets de qualité Excellente ou plus ; les paires élémentaires sont regroupées sous « Elemental Guardians ».
- Redmoon Terror, les objets récents des Genetic Archives et le butin Prime des donjons proviennent de deux listes BiS
  de la communauté (« Primal Matrix BiS Lists TFP », « Prime GA BiS Lists », 2016/17). Les identifiants ont été cherchés
  par nom dans la table Item2 du client. Pour le butin Prime, les listes ne donnent que l'instance : une entrée par donjon,
  « Butin Prime (boss inconnu) ». Les listes BiS ne contiennent que les meilleurs objets, pas les tables de butin complètes.
- Les objets Prime n'existent dans le client que comme modèles (niveau d'objet 5). Pour le butin Prime, Catalog affiche
  dans l'infobulle les statistiques secondaires au niveau choisi (130-150), calculées avec la formule de la liste BiS (écart de 1-2 possible).

## Régénérer la base de données

```bash
python3 tools/jabbithole_extract.py jabbithole-dump.sql ext/
python3 tools/jabbithole_to_catalog.py ext/ .
```

La première étape lit le dump SQL ligne par ligne et n'écrit que les tables nécessaires au format TSV.
La seconde génère les fichiers sous `Database/`. Les instances et l'attribution des boss (ids de créatures Jabbithole)
se configurent dans `INSTANCES` en haut de `tools/jabbithole_to_catalog.py`. Les nouveaux fichiers doivent être ajoutés à `toc.xml`.

## Licence

GPL v3, voir [LICENSE.txt](LICENSE.txt). Inclut les bibliothèques GeminiAddon et GeminiLocale.
