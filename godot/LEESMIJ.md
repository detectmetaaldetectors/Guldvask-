# Lilla Guldbäcken – Godot-versie

De goudwasgame uit de webversie, nagebouwd in **Godot 4.7** (GDScript).
Alles zit erin: het beginscherm, de brief van tante Britt, de pan met de vijf stappen, het dorp
met de vier winkels, de stuga met meubels, de rugzak, de helpsectie, dag en nacht, geluid en
drie talen (Nederlands, Svenska, English).

## Openen
1. Start Godot 4.7.
2. Kies **Import** en selecteer `project.godot` in deze map.
3. Godot importeert de plaatjes de eerste keer (duurt even). Druk daarna op **F5** (of ▶) om te spelen.

Het venster staat rechtop (420 × 880), zoals een telefoon. Met de muis tik en veeg je net als met een vinger.

## Hoe het in elkaar zit
| Map / bestand | Wat |
|---|---|
| `scenes/main.tscn` | Startscène; alle schermen worden in code opgebouwd |
| `scripts/main.gd` | Kopbalk, menu, beek, dorp, stuga, rugzak, meldingen, vensters, help |
| `scripts/pan.gd` | De pan: zeven, klei, schudden, kantelen, goud zoeken (natuurkunde + tekenen) |
| `scripts/painted_scene.gd` | Geschilderde plekken met ochtend-, avond- en nachtlicht en de kat |
| `scripts/room_scene.gd` | De kamer in de stuga met de gekochte meubels |
| `scripts/title_scene.gd` | Beginscherm met twinkelend goud |
| `scripts/data.gd` | Vondsten, plekken, pannen, gereedschap, meubels, prijzen (autoload `Data`) |
| `scripts/game.gd` | Spelstand en opslaan in `user://save.json` (autoload `Game`) |
| `scripts/i18n.gd` | Teksten in drie talen (autoload `I18n`) |
| `scripts/sfx.gd` | Geluid en trillen (autoload `Sfx`) |
| `scripts/ui.gd` | Kleuren, lettertype en knoppen in de stijl van de webversie |
| `shaders/daylight.gdshader` | Het licht van de dag over de schilderijen |
| `data/i18n.json`, `data/help.json` | Teksten en helpsectie, gemaakt uit de webversie |
| `assets/` | Schilderijen, lettertype (Nunito) en geluiden |

## Hulpscripts (`tools/`)
- `node godot/tools/export_texts.mjs` – teksten en help opnieuw uit de webversie halen (vanuit de hoofdmap van de repo).
- `python3 godot/tools/make_sfx.py` – de geluiden opnieuw maken.
- `tools/shot.gd` en `tools/input_test.gd` – automatische tests die schermafbeeldingen maken en tikken/vegen nabootsen.

## Verschillen met de webversie
- **Bewegen** (schudden en kantelen met de telefoon) zit erin, maar is nog niet op een echte telefoon getest.
- Het beginscherm heeft geen kantel-effect (dieptebeeld) zoals de webversie.
- Er is geen "op je beginscherm zetten": voor een app op je telefoon maak je in Godot een Android-export
  (Project → Export, dan de Android-sjablonen installeren).
- De voortgang staat los van de webversie.
