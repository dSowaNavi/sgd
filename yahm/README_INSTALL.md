# YAHM Complete Godot Prototype

This is a from-scratch Godot 4.x top-down Hotline-style prototype.

## Included features

- Main menu
- Pause menu
- HUD
- Player movement with WASD/arrows
- Mouse aiming
- Left-click melee attack
- Right-click shooting with limited ammo
- One-hit kills for player and enemies
- Enemy chase and melee attack
- Q parry, 3 uses per level
- Parry temporarily blocks damage
- Parry pushes nearby enemies away
- R restarts the level
- Death restarts the level
- Score system
- Fast-kill multiplier combo system
- Exit zone that only works after all enemies are dead
- Clean modular scripts, no god manager

## How to use

1. Extract the zip.
2. Open the extracted folder in Godot.
3. Press Play.

## Controls

- WASD / arrows: move
- Mouse: aim
- Left click: melee
- Right click: shoot
- Q: parry
- R: restart level
- Esc: pause

## Important scene paths

- Main menu: `res://scenes/ui/main_menu.tscn`
- Level: `res://scenes/levels/level_1.tscn`
- Player: `res://scenes/player/player.tscn`
- Enemy: `res://scenes/enemies/enemy.tscn`

## Adding your own sprites

Open the player or enemy scene, add a Sprite2D or AnimatedSprite2D, assign your texture, then hide/delete the placeholder Polygon2D.
Keep the CollisionShape2D and scripts.

## Adding sounds

Put audio in `res://assets/audio/sfx/`.
Open `AudioManager.gd` as an autoload scene if you want exported assignment, or assign streams in the Autoload setup.
The code already calls:

- `AudioManager.player_shoot`
- `AudioManager.player_melee`
- `AudioManager.enemy_attack`
- `AudioManager.parry`
- `AudioManager.enemy_death`
- `AudioManager.player_death`
- `AudioManager.empty_gun`

## Collision layers

1. World
2. Player
3. Enemy
4. PlayerAttack
5. EnemyAttack

## Architecture

- GameEvents: signals only
- GameState: pause/current state only
- ScoreManager: score/combo only
- LevelController: death/restart/enemy count only
- ExitZone: end-level zone only
- PlayerController: movement/aim/parry only
- WeaponController: melee/shoot/ammo only
- EnemyController: chase/attack/death only
- HUD: interface only
