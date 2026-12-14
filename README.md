# Leatherworking Assistant

**For World of Warcraft: Forever.** A small window that tells you what to craft next to level Leatherworking from 1 to 300, and which materials you still need.

## Features

- Detects your Leatherworking skill and shows the current step of the route: the recipe, its range, and about how many crafts are left.
- Lists the materials for the rest of the step, with what you have in your bags and bank (green when you have enough, red when you don't).
- Tells you where the recipe comes from: already known, your trainer, or where to get the pattern: vendor and zone (for your faction), monster, zone and level if it drops, quest and zone if a quest gives it.
- Reminds you to train the next rank (Journeyman, Expert, Artisan) when you reach it, with the character level it needs.
- **Keep for later**: when a step makes something later steps use again (Light Leather, Fine Leather Belt, Cured Heavy Hide), a note under the materials tells you to keep it, how many later steps need, and how many extra to craft or buy.
- **Gear to craft and wear**: under the materials, up to three pieces you can craft now and wear at your level, one per slot, picked for your class (leather, mail, cloaks, quivers for Hunters). Pieces whose recipe you know and that still give skill points come first; otherwise the note says where to get the pattern: the vendor and zone, the monster with its zone and level, or the quest. Pieces you already have, or slots where you already wear gear of the same or higher level, are hidden.
- Smart shopping list from your current skill to 300. It counts what the route makes for you (Light Leather, Fine Leather Belt, Cured Heavy Hide): you don't buy what you will craft. When the route needs more of them than it makes, it tells you how many extra to craft and adds their materials. Progress bar per material and a button to hide what you already have.
- **Auction House prices**: each missing material shows what it costs at the Auction House, with the total for the current step and for the whole shopping list. Prices come from your own Auction House searches, from Gold Rush when it is installed (full scans), or from Auctionator or TSM. The tooltip shows the price of one unit, where it comes from and how old it is. Materials sold by a merchant (threads, dyes, salt, flux, vials, spices...) are left out. Can be turned off in the settings.
- Opens by itself next to the Leatherworking window, and closes with it. You can turn this off in the settings.
- Recipe and item names come from the game, so they appear in your client's language. The interface is in English and French.
- Hover a recipe or a material to see its tooltip.
- **Merchant's Favor**: the 81 patterns sold by the Azeroth Commerce Authority (Alliance) and Durotar Supply and Logistics (Horde) camps show their price in Merchant's Favor, the reputation they need (Friendly or Honored) and how to earn the Favor (fill Waylaid Crates and hand them in at the camp).
- **Camp tab**: the camp objects of the profession (Camp Tent (trainer, skill 20), Tanning Rack (blueprint from Razorclaw the Butcher, Shadowfang Keep, skill 125) and Sewing Machine (blueprint from Vectus, Scholomance, skill 300; its Undeath Engine also drops from Vectus)), whether you know each one, and its materials. Below, every reputation your recipes ask for: your standing, how much you still need, and how to gain it (repeatable turn-ins with the items and how many, quests and zones). Recipes sold against a reputation also show how much you still need.

## Commands

- `/lwa` or `/tdc`: show or hide the window
- `/lwa list` or `/tdc courses`: open the shopping list tab
- **Prix à l'hôtel des ventes** : chaque composant qui manque affiche son prix à l'hôtel des ventes, avec le total pour l'étape en cours et pour toute la liste de courses. Les prix viennent de tes propres recherches à l'hôtel des ventes, de Gold Rush s'il est installé (relevés complets), ou d'Auctionator ou TSM. L'infobulle montre le prix d'une unité, d'où il vient et de quand il date. Les composants vendus par un marchand (fils, teintures, sel, flux, fioles, épices…) sont laissés de côté. Se désactive dans les réglages.
- `/lwa reset`: move the window back to its default position
- `/lwa help` or `/tdc aide`: list the commands

You can also open it from the addon menu next to the minimap. Drag the window to move it.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's WoW Forever Leatherworking leveling guide (November 2026). Craft counts are estimates: each craft does not always give a skill point.

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Leatherworking Assistant has its own page in the game menu: Options > AddOns > Leatherworking Assistant.
- To hide or show the minimap button: the checkbox on that page, or `/lwa minimap`.
- The same page has a checkbox to open the window automatically next to the Leatherworking window.

## Names in French

On a French client, the names of vendors, trainers, monsters, quests and containers are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license). Names that WoW Forever added since Classic come from Wowhead's French WoW Forever pages.

## Fonts

The window uses Cinzel and Inter, under the SIL Open Font License (license files in Media/Fonts).

---

# Assistant Travail du cuir

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit quoi fabriquer pour monter le Travail du cuir de 1 à 300, et quels matériaux il te manque.

- Détecte ta compétence et affiche l'étape actuelle : la recette, sa tranche et le nombre de fabrications restantes.
- Liste les matériaux pour finir l'étape, avec ce que tu as dans tes sacs et ta banque.
- Indique où apprendre la recette : déjà connue, chez ton maître, ou où trouver le patron : vendeur et zone (de ta faction), monstre, zone et niveau s'il tombe sur des monstres, quête et zone s'il vient d'une quête.
- Te rappelle d'apprendre le rang suivant au bon moment.
- Liste de courses intelligente jusqu'à 300. Elle compte ce que la route te fait fabriquer (Cuir léger, Ceinture élégante en cuir, Peau lourde traitée) : tu n'achètes pas ce que tu vas fabriquer. Quand la route en utilise plus qu'elle n'en fabrique, elle t'indique combien en fabriquer en plus et ajoute leurs matériaux. Une barre de progression par matériau et un bouton pour masquer ce que tu as déjà.
- S'ouvre tout seul à côté de la fenêtre de Travail du cuir et se ferme avec elle. Tu peux le désactiver dans les réglages.
- **À garder pour la suite** : quand une étape fabrique quelque chose que la route réutilise plus loin (Cuir léger, Ceinture élégante en cuir, Peau lourde traitée), une note sous les matériaux te dit de le garder, combien il en faudra et combien en fabriquer ou en acheter en plus.
- **À fabriquer pour t'équiper** : sous les matériaux, jusqu'à trois pièces que tu peux fabriquer maintenant et porter à ton niveau, une par emplacement, choisies selon ta classe (cuir, mailles, capes, carquois pour les Chasseurs). Les pièces dont tu connais la recette et qui font encore monter ta compétence passent en premier ; sinon, la note dit où trouver le patron : le vendeur et sa zone, le monstre avec sa zone et son niveau, ou la quête. Les pièces que tu as déjà, ou les emplacements où tu portes déjà une pièce de même niveau ou plus, sont cachés.
- **Faveur marchande** : les 81 patrons vendus par les camps de l'Autorité commerciale d'Azeroth (Alliance) et des Transports logistiques Durotar (Horde) indiquent leur prix en Faveurs marchandes, la réputation demandée (Amical ou Honoré) et comment gagner la Faveur (remplir des Caisses égarées et les rapporter au camp).
- **Onglet Camp** : les objets de camp du métier (Tente du camp (maître, compétence 20), Râtelier de tannage (plan sur Tranchegriffe le Boucher, Donjon d'Ombrecroc, compétence 125) et Machine à coudre (plan sur Vectus, Scholomance, compétence 300 ; son Moteur de la non-mort tombe aussi sur Vectus)), si tu connais chacun, et ses composants. En dessous, chaque réputation que demandent tes recettes : où tu en es, combien il te manque et comment la gagner (objets à rendre en boucle et combien, quêtes et zones). Les recettes vendues contre une réputation indiquent aussi combien il te manque.

Commandes : `/tdc` (afficher ou cacher), `/tdc courses` (onglet liste de courses), `/tdc reset` (replacer la fenêtre), `/tdc aide`.

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Assistant Travail du cuir a sa propre page dans le menu du jeu : Options > AddOns > Assistant Travail du cuir.
- Pour cacher ou afficher le bouton de la minicarte : la case de cette page, ou `/tdc minicarte`.
- La même page a une case pour ouvrir la fenêtre automatiquement à côté de la fenêtre de Travail du cuir.

## Noms en français

Sur un client français, les noms des vendeurs, des maîtres, des monstres, des quêtes et des coffres sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT). Les noms que WoW Forever a ajoutés depuis Classic viennent des pages françaises WoW Forever de Wowhead.

## Polices

La fenêtre utilise Cinzel et Inter, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
