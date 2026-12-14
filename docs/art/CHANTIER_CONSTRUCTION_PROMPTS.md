# Chantier de construction : 3 images à générer

Quand le joueur commande un bâtiment, la carte montrera un chantier au lieu du bâtiment fini, en 3 étapes selon l'avancement du travail :

| Étape | Avancement du chantier | Fichier attendu |
|---|---|---|
| 1. Livraison | de 0 à un tiers | `game/art/buildings/site_1.png` |
| 2. Fondations et charpente | d'un tiers aux deux tiers | `game/art/buildings/site_2.png` |
| 3. Palissades et échafaudages | des deux tiers à la fin | `game/art/buildings/site_3.png` |

Une seule série sert pour tous les bâtiments : ils ont tous la même emprise de 2 × 2 cases.

## Ce qu'il faut joindre à ChatGPT

Pour chaque image, joindre ces trois images de référence, dans cet ordre :

1. `game/art/buildings/b12_l1.png` (la forge) : référence d'**emprise, de caméra et de taille**. Le chantier doit occuper exactement le même losange au sol et la même largeur.
2. `game/art/buildings/b02_l1.png` (logements populaires) : référence de **matières et de cendre**.
3. `game/art/buildings/b20_l1.png` (cour des expéditions) : référence de **matières, de véhicules et de cendre**.

Pour les étapes 2 et 3, joindre aussi l'image de l'étape précédente déjà validée, pour garder la continuité du même chantier.

## Contraintes communes (à respecter pour les 3 images)

- PNG à **fond transparent**, **500 px de large**, hauteur libre (les bâtiments font entre 237 et 324 px de haut), sujet entier avec une petite marge, rien de coupé.
- Même caméra que les bâtiments : vue isométrique haute, axes diagonaux à ±26,565°, même losange 2 × 2 au sol que la forge, même ligne de contact au sol.
- Univers SOUPIR : post-apocalyptique, industriel, matériaux de récupération (tôle ondulée rapiécée, acier récupéré avec sangles et rivets, bois grisé, béton fissuré), métal gris-brun, suie, patine mate. Palette sourde, comme les bâtiments existants.
- **Cendre volcanique grise et sèche** déposée sur toutes les surfaces tournées vers le haut : bâches, planches, poutres, tas de matériaux, capots des véhicules, avec une accumulation du côté du vent, comme sur les références.
- Pas de personnages, pas de végétation, pas de neige, pas de texte ni de logo, pas de contour dessiné, pas de sol détaché ni de décor autour du losange.

## Prompt 1 : la livraison

> Create a new SOUPIR building-site sprite, stage 1 of 3: "delivery". The FIRST image (Forge B12 level 1) is the reference for footprint, camera and scale ONLY: the site must cover exactly the same 2×2 isometric diamond, the same width and the same ground contact baseline, with true screen-facing diagonal axes ±26.565 degrees and the exact same high isometric camera. The SECOND and THIRD images (workers' housing B02 and Expedition Yard B20) are material, vehicle and ash references ONLY. Return exactly one isolated subject on an alpha-transparent canvas, 500 px wide, with clear padding and nothing cropped.
> Content: a freshly marked, levelled plot of packed grey earth inside the 2×2 diamond, with survey stakes and a taut cord outlining the future walls. One or two small battered salvage utility trucks or a flat cart, parked on the plot, partly unloaded. Stacked building materials ready to use: piles of grey weathered planks and beams strapped together, sheets of patched corrugated iron, a pile of reclaimed steel girders, a few cement sacks, coils of cable and a covered heap under a stained canvas tarp held by ropes. No structure built yet: everything stays low, the tallest element is a truck or a stack.
> Style: post-apocalyptic industrial salvage, grey-brown metal, soot, matte patina, subdued palette matching the references, wood grain, rivets and dents readable at small sprite scale. Dry volcanic grey ash deposited on every up-facing surface (tarp folds, planks, girders, truck bonnets and roofs, sacks), with windward accumulation, as on the references.
> No background, no detached ground outside the diamond, no people, no greenery, no snow, no writing or logos, no outlined look.

## Prompt 2 : fondations et charpente

> Create a new SOUPIR building-site sprite, stage 2 of 3: "foundations and frame". The FIRST image (Forge B12 level 1) is the reference for footprint, camera and scale ONLY: same 2×2 isometric diamond, same width, same ground contact baseline, true screen-facing diagonal axes ±26.565 degrees, exact same high isometric camera. The SECOND and THIRD images (B02 and B20) are material and ash references ONLY. The FOURTH image is the stage 1 site already approved: keep the same plot, the same palette and some of the same material piles, now partly used. Return exactly one isolated subject on an alpha-transparent canvas, 500 px wide, with clear padding and nothing cropped.
> Content: a cracked grey concrete foundation slab poured over most of the diamond, with its edges and a few rebar ends visible. On it, a bare structural frame about half the height of a finished building: vertical posts of weathered timber and reclaimed steel I-beams, horizontal beams bolted with steel plates and straps, a few diagonal braces, the first floor joists in place, no walls and no roof yet, so the inside of the frame stays visible. A rough wooden ladder leaning against the frame, a simple rope pulley or small hand winch on top of a post. Smaller remaining piles of planks, corrugated sheets and girders at one side of the slab, one cement mixer drum or a few buckets.
> Style: post-apocalyptic industrial salvage, grey-brown metal, soot, matte patina, subdued palette matching the references, wood grain, bolts and rivets readable at small sprite scale. Dry volcanic grey ash on every up-facing surface (beam tops, joists, slab, piles, ladder rungs), with windward accumulation.
> No background, no detached ground outside the diamond, no people, no greenery, no snow, no writing or logos, no outlined look.

## Prompt 3 : palissades et échafaudages

> Create a new SOUPIR building-site sprite, stage 3 of 3: "hoardings and scaffolding". The FIRST image (Forge B12 level 1) is the reference for footprint, camera and scale ONLY: same 2×2 isometric diamond, same width, same ground contact baseline, true screen-facing diagonal axes ±26.565 degrees, exact same high isometric camera. The SECOND and THIRD images (B02 and B20) are material and ash references ONLY. The FOURTH image is the stage 2 site already approved: keep the same plot and palette; the frame has now grown to the full height of a finished building. Return exactly one isolated subject on an alpha-transparent canvas, 500 px wide, with clear padding and nothing cropped.
> Content: the building itself is hidden. A continuous hoarding of mismatched salvaged panels (corrugated iron, plywood, old metal doors, rusted sheets) runs along both visible faces at ground level, about one storey high, with one closed gate in it. Above and behind it, a full scaffold of lashed poles and planks with walkways on two or three levels, wrapped on most of its height in stained, patched grey-beige protective tarps and netting that hide what is inside; only the top of a roof frame and one hoisting gantry or small crane arm show above the tarps. The overall silhouette is as tall as a finished building and fills the diamond like one.
> Style: post-apocalyptic industrial salvage, grey-brown metal, soot, matte patina, subdued palette matching the references, panel seams, lashings and tarp folds readable at small sprite scale. Dry volcanic grey ash on every up-facing surface (scaffold planks, hoarding tops, tarp folds, gantry), with windward accumulation.
> No background, no detached ground outside the diamond, no people, no greenery, no snow, no writing or logos, no outlined look.

## Image facultative : l'échafaudage d'amélioration

Pendant une amélioration (passage au niveau 2 ou 3), le bâtiment continue de fonctionner et reste affiché. Cette image se pose **par-dessus** le bâtiment existant.

Fichier attendu : `game/art/buildings/site_upgrade.png`.

> Create a SOUPIR scaffolding overlay sprite for a building being upgraded. The FIRST image (Forge B12 level 1) is the reference for footprint, camera and scale ONLY: same 2×2 isometric diamond, same width, same ground contact baseline, true screen-facing diagonal axes ±26.565 degrees, exact same high isometric camera. The SECOND and THIRD images (B02 and B20) are material and ash references ONLY. Return exactly one isolated subject on an alpha-transparent canvas, 500 px wide, with clear padding.
> Content: ONLY a light scaffold standing along the two visible faces of an invisible building: lashed vertical poles, plank walkways on two levels, a ladder, a few hanging tarp strips, one small hoist at the top corner, a short stack of planks and corrugated sheets at its foot. Everything between the poles must stay fully transparent, so that the building drawn behind it remains visible through the scaffold. No walls, no roof, no hoarding.
> Style: post-apocalyptic industrial salvage, weathered wood and reclaimed steel, soot, matte patina, subdued palette; dry volcanic grey ash on up-facing planks and tarp folds.
> No background, no ground, no people, no greenery, no snow, no writing or logos, no outlined look.

## Vérifications avant de me les donner

- Posée à la place de la forge, l'image tombe exactement sur le même losange : pas de décalage, pas plus large.
- Les 3 étapes se suivent visiblement : même terrain, même lumière, mêmes matériaux.
- Le fond est bien transparent : pas de damier blanc et gris incrusté dans l'image.
