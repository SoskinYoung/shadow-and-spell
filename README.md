# Shadow & Spell: Arcane Blade

Rychlá 2D pixel-art akční plošinovka (Godot 4.2+, GDScript) – meč + magie, pasti, nepřátelé a boss.

## Spuštění
1. Stáhni Godot 4.2 nebo novější (https://godotengine.org).
2. Project Manager → **Import** → vyber `project.godot` → **Run** (F5).

## Ovládání
| Klávesa | Akce |
|---|---|
| A/D nebo šipky | chůze |
| Shift (držet) | běh |
| Space / W | skok, ve vzduchu dvojskok |
| L | dash (krátká nesmrtelnost) |
| J | meč (3. úder v kombu je silnější) |
| K | kouzlo – ohnivá koule (20 many) |
| R | restart (počítá se jako další pokus) |
| Esc | konec |

## Struktura
- `scripts/main.gd` – level, kamera, zvuky/hudba (generované v kódu), statistiky
- `scripts/player.gd` – hrdina
- `scripts/enemy.gd`, `flyer.gd`, `boss.gd` – rytíř, netopýr, Temný pán
- `scripts/fireball.gd`, `pickup.gd`, `spikes.gd`, `hud.gd`, `bg.gd`

Grafika je zatím kreslená kódem (placeholdery). Vlastní pixel-art z GIMPu vložíš tak, že do postavy přidáš `Sprite2D`/`AnimatedSprite2D` a smažeš `_draw()`. Hudbu/efekty můžeš nahradit `.ogg`/`.wav` v `main.gd` (`_setup_audio`).

## Měření hypotéz
Hra automaticky ukládá do `user://stats.cfg` (v Godotu: Project → Open User Data Folder):
- **H1 (meč vs. magie):** `[totals] sword`, `spell` = počet použití → poměr. Po výhře se ukáže i na obrazovce.
- **H2 (dokončení na 2.–3. pokus):** `[results] clear_attempts` = na kolikátý pokus hráč dohrál; `quits_before_clear` = kolikrát hru vypnul nedohranou.
