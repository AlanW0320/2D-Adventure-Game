
How it fits together:
- `project.godot` registers autoloads:
  - `Global` -> `res://Player/Global.gd` (global state like health)
  - `SoundManager` -> `res://Sounds/sound_manager.tscn` (music/SFX API)
  - `SceneManager` -> `res://Scenes/SceneManager/scene_manager.tscn` (scene flow)
- Levels are stored under `Scenes/Levels/` (each level can include a `node_2d.gd` Area2D that triggers victory)
- UI is driven by `Player/gui.gd` which reads `Global` to render health hearts
- `AnimationSprite/` and `Assets/` hold visual and audio resources the scenes reference

---

## Run the project (shortest path)
1. Install Godot 4.4 (the project lists `4.4` in `project.godot`).
2. Clone the repository:
   git clone https://github.com/AlanW0320/2D-Adventure-Game.git
3. Open Godot and open the project by selecting the repository folder (or open `project.godot`).
4. In the Godot editor press Play to run the main scene (or run the SceneManager/main scene if required).

Notes:
- The Input Map defines actions used by the game: `ui_cancel` (pause), `ui_attack`, `ui_dash`, `ui_skill`. You can view/change them in Project Settings → Input Map.
- If you use the CLI Godot runner, open the project in the editor and run exports or tests from there.

---

## Important files to inspect (for contributors)
- `project.godot` — engine config, autoloads, input map, layers
- `Player/Global.gd` — global game state (health, pause handler)
- `Player/gui.gd` — health UI rendering logic
- `Sounds/sound_manager.gd` & `sound_manager.tscn` — centralized audio controls
- `Scenes/SceneManager/scene_manager.tscn` — scene/level flow autoload
- `Scenes/Levels/*/node_2d.gd` — level trigger scripts (end level / victory logic)
- `AnimationSprite/*.tres` — animation resources and frames for enemies/effects

---

## Controls
- Pause: action `ui_cancel` (configured in Project Settings → Input Map)
- Attack: `ui_attack`
- Dash: `ui_dash`
- Skill: `ui_skill`

(Exact keys/buttons are configurable in the Input Map and some actions may be mapped to mouse buttons or keys by default.)

---

## Contributing
- Open an issue for bugs or feature ideas.
- Fork and submit a pull request for code changes.
- Keep changes focused to one topic per PR; test by running the project in Godot 4.4.
- Follow Godot/GDScript style conventions (clear node paths, use @onready where appropriate, keep scene/script responsibilities isolated).

---

## Credits & notes
- Scripter (in-source): Teh Kuan Yew — Student ID: 2204999 (see `Player/Global.gd` and `Player/gui.gd`)
- The `ChocoPixel_EchoesOfTheHunger` folder contains exported builds and a final report associated with the assignment; it includes large binary files.

---

## License
No license file is present in the repository. If you want this project to be open-source, consider adding a LICENSE (MIT is a common choice for small prototypes).

---

If you'd like, I can:
- Create this README.md in the repository for you, or
- Trim/change sections (add screenshots, exports, or a chosen license) — tell me what to include.
