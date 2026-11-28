# Leatherworking Assistant

**For World of Warcraft: Forever.** A small window that tells you what to craft next to level Leatherworking from 1 to 300, and which materials you still need.

## Features

- Detects your Leatherworking skill and shows the current step of the route: the recipe, its range, and about how many crafts are left.
- Lists the materials for the rest of the step, with what you have in your bags and bank (green when you have enough, red when you don't).
- Tells you where the recipe comes from: already known, your trainer, or the vendor who sells the pattern.
- Reminds you to train the next rank (Journeyman, Expert, Artisan) when you reach it, with the character level it needs.
- **Keep for later**: when a step makes something later steps use again (Light Leather, Fine Leather Belt, Cured Heavy Hide), a note under the materials tells you to keep it, how many later steps need, and how many extra to craft or buy.
- **Gear to craft and wear**: under the materials, up to three pieces you can craft now and wear at your level, one per slot, picked for your class (leather, mail, cloaks, quivers for Hunters). Pieces whose recipe you know and that still give skill points come first; otherwise the note says where to get the pattern (trainer, vendor, loot, quest). Pieces you already have, or slots where you already wear gear of the same or higher level, are hidden.
- Shopping list tab for everything you need from your current skill to 300, with a progress bar per material and a button to hide what you already have.
- Recipe and item names come from the game, so they appear in your client's language. The interface is in English and French.
- Hover a recipe or a material to see its tooltip.

## Commands

- `/lwa` or `/tdc`: show or hide the window
- `/lwa list` or `/tdc courses`: open the shopping list tab
- `/lwa reset`: move the window back to its default position
- `/lwa help` or `/tdc aide`: list the commands

You can also open it from the addon menu next to the minimap. Drag the window to move it.

## Notes

- The bank is only counted after you have opened it once in the session.
- The route follows Wowhead's WoW Forever Leatherworking leveling guide (November 2026). Craft counts are estimates: each craft does not always give a skill point.

---

# Assistant Travail du cuir

**Pour World of Warcraft: Forever.** Une petite fenêtre qui te dit quoi fabriquer pour monter le Travail du cuir de 1 à 300, et quels matériaux il te manque.

- Détecte ta compétence et affiche l'étape actuelle : la recette, sa tranche et le nombre de fabrications restantes.
- Liste les matériaux pour finir l'étape, avec ce que tu as dans tes sacs et ta banque.
- Indique où apprendre la recette : déjà connue, chez ton maître ou chez le vendeur du patron.
- Te rappelle d'apprendre le rang suivant au bon moment.
- Onglet liste de courses jusqu'à 300, avec une barre de progression par matériau et un bouton pour masquer ce que tu as déjà.
- **À garder pour la suite** : quand une étape fabrique quelque chose que la route réutilise plus loin (Cuir léger, Ceinture élégante en cuir, Peau lourde traitée), une note sous les matériaux te dit de le garder, combien il en faudra et combien en fabriquer ou en acheter en plus.
- **À fabriquer pour t'équiper** : sous les matériaux, jusqu'à trois pièces que tu peux fabriquer maintenant et porter à ton niveau, une par emplacement, choisies selon ta classe (cuir, mailles, capes, carquois pour les Chasseurs). Les pièces dont tu connais la recette et qui font encore monter ta compétence passent en premier ; sinon, la note dit où trouver le patron (maître, vendeur, butin, quête). Les pièces que tu as déjà, ou les emplacements où tu portes déjà une pièce de même niveau ou plus, sont cachés.

Commandes : `/tdc` (afficher ou cacher), `/tdc courses` (onglet liste de courses), `/tdc reset` (replacer la fenêtre), `/tdc aide`.
