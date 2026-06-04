extends Node2D

const SCREEN_W: int = 1000
const SCREEN_H: int = 600
const TILE_SIZE: int = 40
const GRID_COLS: int = 25
const GRID_ROWS: int = 15
const START_CELL: Vector2i = Vector2i(0, 7)
const END_CELL: Vector2i = Vector2i(23, 7)
const MAX_WAVE: int = 20

# =========================================================
# VISUAL CLASSES
# =========================================================

class TowerVisual extends Node2D:
	var tower_type: String = "Ironclad"
	var tower_level: int = 1
	var aim_angle: float = 0.0
	var fire_flash: float = 0.0
	var tower_range: float = 250.0

	func fire() -> void:
		fire_flash = 1.0

	func _process(delta: float) -> void:
		fire_flash = max(fire_flash - delta * 3.5, 0.0)
		queue_redraw()

	func _draw() -> void:
		draw_circle(Vector2(0, 18), 21, Color(0, 0, 0, 0.24))

		if tower_type == "Brzina":
			_draw_rapid_tower()
		else:
			_draw_cannon_tower()

		for i in range(tower_level):
			draw_circle(Vector2(-10 + i * 10, 24), 3.0, Color(1.0, 0.84, 0.20))

	func _draw_cannon_tower() -> void:
		draw_rect(Rect2(-25, -4, 50, 25), Color(0.20, 0.21, 0.22))
		draw_rect(Rect2(-21, -8, 42, 19), Color(0.38, 0.39, 0.40))
		draw_circle(Vector2(0, -10), 15, Color(0.15, 0.17, 0.16))
		draw_circle(Vector2(0, -12), 12, Color(0.33, 0.38, 0.34))

		var barrel_end: Vector2 = Vector2(cos(aim_angle), sin(aim_angle)) * 30.0
		draw_line(Vector2(0, -12), barrel_end + Vector2(0, -12), Color(0.10, 0.10, 0.10), 9.0)
		draw_line(Vector2(0, -12), barrel_end + Vector2(0, -12), Color(0.42, 0.42, 0.44), 5.0)
		draw_circle(Vector2(0, -12), 5, Color(1.0, 0.74, 0.20))

		if fire_flash > 0.0:
			var tip: Vector2 = barrel_end + Vector2(0, -12)
			draw_circle(tip, 5 + fire_flash * 5.0, Color(1.0, 0.58, 0.12, 0.85 * fire_flash))
			draw_circle(tip, 2 + fire_flash * 3.0, Color(1.0, 0.95, 0.70, 0.95 * fire_flash))

	func _draw_rapid_tower() -> void:
		draw_rect(Rect2(-22, -2, 44, 22), Color(0.12, 0.18, 0.24))
		draw_rect(Rect2(-18, -7, 36, 17), Color(0.18, 0.38, 0.54))
		draw_circle(Vector2(0, -10), 12, Color(0.08, 0.18, 0.24))
		draw_circle(Vector2(0, -11), 9, Color(0.20, 0.55, 0.72))

		var barrel_end: Vector2 = Vector2(cos(aim_angle), sin(aim_angle)) * 26.0
		draw_line(Vector2(0, -11), barrel_end + Vector2(0, -11), Color(0.06, 0.08, 0.10), 6.0)
		draw_line(Vector2(0, -11), barrel_end + Vector2(0, -11), Color(0.55, 0.70, 0.78), 3.0)
		draw_rect(Rect2(-10, -25, 7, 11), Color(0.08, 0.12, 0.16))
		draw_rect(Rect2(3, -25, 7, 11), Color(0.08, 0.12, 0.16))
		draw_circle(Vector2(0, -11), 4, Color(0.60, 0.90, 1.0))

		if fire_flash > 0.0:
			var tip: Vector2 = barrel_end + Vector2(0, -11)
			draw_circle(tip, 4 + fire_flash * 4.0, Color(0.55, 0.90, 1.0, 0.85 * fire_flash))


class BaseVisual extends Node2D:
	var hp_pct: float = 1.0
	var hit_flash: float = 0.0

	func take_hit() -> void:
		hit_flash = 1.0

	func _process(delta: float) -> void:
		hit_flash = max(hit_flash - delta * 2.0, 0.0)
		queue_redraw()

	func _draw() -> void:
		draw_circle(Vector2(0, 28), 38, Color(0, 0, 0, 0.22))
		draw_rect(Rect2(-46, -16, 92, 48), Color(0.16, 0.16, 0.16))
		draw_rect(Rect2(-42, -22, 84, 42), Color(0.42, 0.44, 0.46))
		draw_rect(Rect2(-34, -42, 68, 22), Color(0.28, 0.30, 0.32))
		draw_rect(Rect2(-28, -46, 56, 18), Color(0.56, 0.58, 0.60))
		draw_rect(Rect2(-10, 2, 20, 26), Color(0.12, 0.12, 0.12))
		draw_rect(Rect2(-7, 6, 14, 18), Color(0.24, 0.16, 0.10))
		draw_rect(Rect2(-44, -36, 14, 30), Color(0.32, 0.34, 0.36))
		draw_rect(Rect2(30, -36, 14, 30), Color(0.32, 0.34, 0.36))
		draw_line(Vector2(0, -46), Vector2(0, -62), Color(0.18, 0.18, 0.18), 2.0)
		draw_arc(Vector2(0, -66), 10, PI, TAU, 16, Color(0.75, 0.80, 0.84), 2.0)
		draw_circle(Vector2(0, -66), 2, Color(0.90, 0.22, 0.22))
		draw_rect(Rect2(-40, -60, 80, 8), Color(0, 0, 0, 0.45))

		var hp_color: Color = Color(0.22, 0.85, 0.30)
		if hp_pct <= 0.55:
			hp_color = Color(0.95, 0.80, 0.16)
		if hp_pct <= 0.28:
			hp_color = Color(0.92, 0.20, 0.18)
		draw_rect(Rect2(-40, -60, 80 * hp_pct, 8), hp_color)

		if hit_flash > 0.0:
			draw_rect(Rect2(-50, -50, 100, 90), Color(1.0, 0.2, 0.2, 0.16 * hit_flash), false, 3.0)


class EnemyVisual extends Node2D:
	var unit_type: String = "runner"
	var hp_pct: float = 1.0
	var hit_flash: float = 0.0
	var walk_time: float = 0.0
	var slowed: bool = false

	func flash_hit() -> void:
		hit_flash = 1.0

	func _process(delta: float) -> void:
		hit_flash = max(hit_flash - delta * 5.0, 0.0)
		walk_time += delta * 7.0
		queue_redraw()

	func _draw() -> void:
		draw_circle(Vector2(0, 18), 15, Color(0, 0, 0, 0.18))

		match unit_type:
			"fast":
				_draw_fast()
			"armored":
				_draw_armored()
			"tank":
				_draw_tank()
			"boss":
				_draw_boss()
			_:
				_draw_runner()

		if slowed:
			draw_circle(Vector2.ZERO, 24, Color(0.10, 0.55, 0.95, 0.18))
			draw_arc(Vector2.ZERO, 24, 0, TAU, 24, Color(0.35, 0.75, 1.0, 0.65), 2.0)

		draw_rect(Rect2(-18, -30, 36, 5), Color(0, 0, 0, 0.45))

		var hp_color: Color = Color(0.22, 0.85, 0.30)
		if hp_pct <= 0.60:
			hp_color = Color(0.95, 0.82, 0.16)
		if hp_pct <= 0.30:
			hp_color = Color(0.90, 0.20, 0.16)
		draw_rect(Rect2(-18, -30, 36 * hp_pct, 5), hp_color)

	func _draw_runner() -> void:
		var swing: float = sin(walk_time) * 3.0
		draw_line(Vector2(-5, 7), Vector2(-7, 16 + swing), Color(0.20, 0.12, 0.10), 3.0)
		draw_line(Vector2(5, 7), Vector2(7, 16 - swing), Color(0.20, 0.12, 0.10), 3.0)
		draw_rect(Rect2(-9, -6, 18, 16), Color(0.44, 0.12, 0.10))
		draw_rect(Rect2(-7, -8, 14, 13), Color(0.62, 0.18, 0.15))
		draw_circle(Vector2(0, -14), 6, Color(0.82, 0.64, 0.45))
		draw_rect(Rect2(-7, -20, 14, 5), Color(0.28, 0.34, 0.24))
		draw_rect(Rect2(4, -2, 10, 4), Color(0.14, 0.14, 0.14))
		if hit_flash > 0.0:
			draw_rect(Rect2(-11, -22, 22, 36), Color(1, 1, 1, 0.35 * hit_flash))

	func _draw_fast() -> void:
		var pulse: float = 0.55 + 0.25 * sin(walk_time * 1.5)
		draw_rect(Rect2(-12, -8, 24, 14), Color(0.08, 0.26, 0.38))
		draw_rect(Rect2(-10, -10, 20, 12), Color(0.13, 0.48, 0.66))
		draw_colored_polygon(PackedVector2Array([Vector2(12, -7), Vector2(20, -1), Vector2(12, 5)]), Color(0.05, 0.18, 0.26))
		draw_circle(Vector2(-13, -1), 3.5, Color(0.34, 0.92, 1.0, pulse))
		if hit_flash > 0.0:
			draw_rect(Rect2(-16, -18, 38, 28), Color(1, 1, 1, 0.35 * hit_flash))

	func _draw_armored() -> void:
		draw_rect(Rect2(-10, -10, 20, 20), Color(0.30, 0.34, 0.42))
		draw_rect(Rect2(-8, -12, 16, 17), Color(0.52, 0.56, 0.68))
		draw_rect(Rect2(-7, -22, 14, 11), Color(0.38, 0.42, 0.52))
		draw_rect(Rect2(-4, -19, 8, 3), Color(0.92, 0.18, 0.18))
		draw_rect(Rect2(6, -10, 13, 23), Color(0.32, 0.36, 0.48))
		if hit_flash > 0.0:
			draw_rect(Rect2(-12, -25, 32, 42), Color(1, 1, 1, 0.35 * hit_flash))

	func _draw_tank() -> void:
		var tread_offset: float = fmod(walk_time * 8.0, 8.0)
		draw_rect(Rect2(-20, -12, 38, 18), Color(0.22, 0.28, 0.16))
		draw_rect(Rect2(-18, -14, 34, 14), Color(0.40, 0.48, 0.28))
		draw_colored_polygon(PackedVector2Array([Vector2(18, -11), Vector2(25, -5), Vector2(18, 2)]), Color(0.52, 0.60, 0.36))
		draw_rect(Rect2(-22, 3, 42, 9), Color(0.10, 0.10, 0.10))
		for i in range(5):
			draw_rect(Rect2(-20 + i * 8 + tread_offset, 5, 4, 4), Color(0.25, 0.25, 0.25))
		draw_circle(Vector2(-2, -8), 9, Color(0.26, 0.34, 0.18))
		draw_line(Vector2(3, -9), Vector2(24, -9), Color(0.12, 0.12, 0.12), 6.0)
		if hit_flash > 0.0:
			draw_rect(Rect2(-24, -18, 52, 34), Color(1, 1, 1, 0.35 * hit_flash))

	func _draw_boss() -> void:
		draw_rect(Rect2(-28, -18, 56, 30), Color(0.22, 0.16, 0.12))
		draw_rect(Rect2(-24, -22, 48, 26), Color(0.48, 0.22, 0.13))
		draw_circle(Vector2(0, -19), 13, Color(0.34, 0.12, 0.10))
		draw_circle(Vector2(0, -21), 9, Color(0.75, 0.28, 0.16))
		draw_line(Vector2(-18, -10), Vector2(-32, 10), Color(0.12, 0.10, 0.08), 5.0)
		draw_line(Vector2(18, -10), Vector2(32, 10), Color(0.12, 0.10, 0.08), 5.0)
		draw_rect(Rect2(-18, 8, 36, 9), Color(0.10, 0.10, 0.10))
		if hit_flash > 0.0:
			draw_rect(Rect2(-30, -30, 60, 50), Color(1, 1, 1, 0.35 * hit_flash))


class BulletVisual extends Node2D:
	var rotation_angle: float = 0.0
	var bullet_type: String = "Ironclad"
	var pulse: float = 0.0

	func _process(delta: float) -> void:
		pulse += delta * 18.0
		queue_redraw()

	func _draw() -> void:
		if bullet_type == "Brzina":
			_draw_rapid_bullet()
		elif bullet_type == "Tar":
			_draw_tar_bullet()
		elif bullet_type == "Perista":
			_draw_perista_bullet()
		elif bullet_type == "Minobac":
			_draw_minobac_bullet()
		else:
			_draw_cannon_bullet()

	func _draw_cannon_bullet() -> void:
		var glow: float = 0.55 + 0.25 * sin(pulse)
		draw_line(Vector2(-12, 0).rotated(rotation_angle), Vector2(-3, 0).rotated(rotation_angle), Color(1.0, 0.82, 0.18, 0.22), 3.0)
		draw_circle(Vector2.ZERO, 6, Color(1.0, 0.65, 0.12, glow))
		draw_circle(Vector2.ZERO, 3, Color(1.0, 0.96, 0.82))

	func _draw_rapid_bullet() -> void:
		draw_line(Vector2(-14, 0).rotated(rotation_angle), Vector2(3, 0).rotated(rotation_angle), Color(0.60, 0.95, 1.0, 0.70), 3.0)
		draw_circle(Vector2.ZERO, 3.5, Color(0.75, 0.95, 1.0))

	func _draw_tar_bullet() -> void:
		draw_line(Vector2(-10, 0).rotated(rotation_angle), Vector2.ZERO, Color(0.04, 0.03, 0.02, 0.70), 5.0)
		draw_circle(Vector2.ZERO, 5, Color(0.08, 0.06, 0.03))

	func _draw_perista_bullet() -> void:
		draw_line(Vector2(-20, 0).rotated(rotation_angle), Vector2(4, 0).rotated(rotation_angle), Color(1.0, 0.95, 0.70, 0.70), 2.0)
		draw_circle(Vector2.ZERO, 4, Color(1.0, 0.92, 0.50))

	func _draw_minobac_bullet() -> void:
		var glow: float = 0.55 + 0.25 * sin(pulse)
		draw_circle(Vector2.ZERO, 8, Color(1.0, 0.42, 0.10, glow))
		draw_circle(Vector2.ZERO, 4, Color(0.20, 0.12, 0.08))


class PopEffect extends Node2D:
	var life: float = 0.35
	var max_life: float = 0.35
	var color: Color = Color(1.0, 0.55, 0.12)

	func _process(delta: float) -> void:
		life -= delta
		if life <= 0.0:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var t: float = 1.0 - (life / max_life)
		var radius: float = 8.0 + t * 18.0
		var alpha: float = 1.0 - t
		for i in range(6):
			var ang: float = (TAU / 6.0) * i
			var off: Vector2 = Vector2(cos(ang), sin(ang)) * radius * 0.45
			draw_circle(off, 5 + t * 4, Color(color.r, color.g, color.b, 0.55 * alpha))
		draw_circle(Vector2.ZERO, 5 + t * 8, Color(1.0, 0.92, 0.75, 0.7 * alpha))


# =========================================================
# GAME DATA
# =========================================================

var base_health: int = 10
var max_base_health: int = 10
var gold: int = 180
var wave: int = 1
var score: int = 0
var game_over: bool = false
var game_won: bool = false
var game_started: bool = false

var selected_tower_type: String = "Ironclad"

var tower_defs: Dictionary = {
	"Ironclad": {"name": "Ironclad", "cost": 60, "damage": 28, "range": 245.0, "fire_rate": 0.95, "bullet_speed": 520.0},
	"Brzina": {"name": "Brzina", "cost": 90, "damage": 8, "range": 215.0, "fire_rate": 0.23, "bullet_speed": 650.0},
	"Tar": {"name": "Tar", "cost": 110, "damage": 1, "range": 210.0, "fire_rate": 0.50, "bullet_speed": 500.0, "slow_pct": 0.45, "slow_time": 4.0},
	"Perista": {"name": "Perista", "cost": 160, "damage": 75, "range": 500.0, "fire_rate": 2.35, "bullet_speed": 900.0},
	"Minobac": {"name": "Minobac", "cost": 200, "damage": 48, "range": 270.0, "fire_rate": 1.55, "bullet_speed": 420.0, "splash_radius": 90.0, "splash_damage": 26}
}

var base: BaseVisual
var ui_label: Label = null
var status_label: Label = null
var overlay_label: Label = null

var path_points: Array = []
var water_cells: Dictionary = {}
var bridge_cells: Dictionary = {}
var terrain_block_cells: Dictionary = {}
var towers: Array = []
var enemies: Array = []
var bullets: Array = []

var wave_active: bool = false
var enemies_to_spawn: int = 0
var enemies_spawned: int = 0
var enemy_spawn_timer: float = 0.0
var enemy_spawn_delay: float = 0.9


# =========================================================
# READY / INPUT / DRAW
# =========================================================

func _ready() -> void:
	randomize()
	create_map_obstacles()
	path_points = find_dynamic_path([])
	create_game_objects()
	show_start_screen()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if not game_started and event.keycode == KEY_SPACE:
			start_game()
			return

		if game_over and event.keycode == KEY_R:
			get_tree().reload_current_scene()
			return

		if event.keycode == KEY_1:
			selected_tower_type = "Ironclad"
		elif event.keycode == KEY_2:
			selected_tower_type = "Brzina"
		elif event.keycode == KEY_3:
			selected_tower_type = "Tar"
		elif event.keycode == KEY_4:
			selected_tower_type = "Perista"
		elif event.keycode == KEY_5:
			selected_tower_type = "Minobac"

	if game_over or not game_started:
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			try_place_tower(get_global_mouse_position())
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			try_upgrade_tower(get_global_mouse_position())

func _draw() -> void:
	if not game_started and not game_over:
		draw_start_background()
		return

	draw_battlefield()
	draw_dynamic_path()
	draw_placement_preview()

func _process(delta: float) -> void:
	if game_over or not game_started:
		return

	update_wave_spawning(delta)
	update_enemies(delta)
	update_towers(delta)
	update_bullets(delta)
	cleanup_dead_objects()
	update_ui()
	queue_redraw()


# =========================================================
# SETUP / START SCREEN
# =========================================================

func create_game_objects() -> void:
	base = BaseVisual.new()
	base.position = cell_to_world(END_CELL)
	$Base.add_child(base)

	ui_label = get_node_or_null("UI/StatsLabel") as Label
	status_label = get_node_or_null("UI/StatusLabel") as Label

	if ui_label == null:
		push_error("StatsLabel not found. Check scene tree: Main > UI > StatsLabel")
		return
	if status_label == null:
		push_error("StatusLabel not found. Check scene tree: Main > UI > StatusLabel")
		return

	ui_label.position = Vector2(18, 16)
	ui_label.add_theme_color_override("font_color", Color.WHITE)
	ui_label.add_theme_font_size_override("font_size", 18)
	ui_label.visible = false

	status_label.position = Vector2(18, 140)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.26))
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.visible = false

	base.visible = false

func show_start_screen() -> void:
	overlay_label = Label.new()
	overlay_label.text = "SOLAR IRONLINE

Press SPACE to Start
Left Click: Place Tower
Right Click: Upgrade Tower
Keys 1-5: Select Tower

Survive through Wave 20 to win."
	overlay_label.position = Vector2(260, 150)
	overlay_label.add_theme_color_override("font_color", Color.WHITE)
	overlay_label.add_theme_font_size_override("font_size", 26)
	add_child(overlay_label)

func start_game() -> void:
	game_started = true
	if overlay_label != null and is_instance_valid(overlay_label):
		overlay_label.queue_free()

	if ui_label != null:
		ui_label.visible = true
	if status_label != null:
		status_label.visible = true
	if base != null:
		base.visible = true

	place_starting_tower()
	start_wave()
	update_ui()
	queue_redraw()

func place_starting_tower() -> void:
	create_tower(Vector2(300, 300), "Ironclad")
	recalculate_paths_for_enemies()


# =========================================================
# MAP OBSTACLES / GRID PATHFINDING
# =========================================================

func create_map_obstacles() -> void:
	water_cells.clear()
	bridge_cells.clear()
	terrain_block_cells.clear()

	# River: full vertical river from top to bottom.
	# Enemies may only cross at the bridge cells.
	for y in range(0, GRID_ROWS):
		water_cells[Vector2i(12, y)] = true

	bridge_cells[Vector2i(12, 7)] = true
	bridge_cells[Vector2i(12, 8)] = true

	# Natural blockers force a long up/down route around the whole map.
	# Left-side wall sends enemies upward first.
	for x in range(2, 10):
		terrain_block_cells[Vector2i(x, 7)] = true
	for y in range(2, 8):
		terrain_block_cells[Vector2i(9, y)] = true

	# Top-side wall forces enemies back down toward the bridge.
	for x in range(3, 12):
		terrain_block_cells[Vector2i(x, 2)] = true

	# Middle blockers prevent a simple left-to-right bridge rush.
	for x in range(10, 12):
		terrain_block_cells[Vector2i(x, 6)] = true
		terrain_block_cells[Vector2i(x, 9)] = true

	# Right-side maze sends enemies downward after bridge, then back up to base.
	for x in range(14, 22):
		terrain_block_cells[Vector2i(x, 7)] = true
	for y in range(7, 13):
		terrain_block_cells[Vector2i(14, y)] = true
	for x in range(14, 21):
		terrain_block_cells[Vector2i(x, 13)] = true
	for y in range(9, 14):
		terrain_block_cells[Vector2i(21, y)] = true

	# Extra staggered rocks to make the visible path feel less like a straight corridor.
	for x in range(15, 20):
		terrain_block_cells[Vector2i(x, 4)] = true
	for y in range(4, 7):
		terrain_block_cells[Vector2i(19, y)] = true

	terrain_block_cells.erase(START_CELL)
	terrain_block_cells.erase(END_CELL)
	for bridge_cell in bridge_cells.keys():
		terrain_block_cells.erase(bridge_cell)

# =========================================================
# GRID PATHFINDING
# =========================================================

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE_SIZE + TILE_SIZE * 0.5, cell.y * TILE_SIZE + TILE_SIZE * 0.5)

func world_to_cell(pos: Vector2) -> Vector2i:
	return Vector2i(clampi(int(floor(pos.x / TILE_SIZE)), 0, GRID_COLS - 1), clampi(int(floor(pos.y / TILE_SIZE)), 0, GRID_ROWS - 1))

func is_reserved_cell(cell: Vector2i) -> bool:
	if cell == START_CELL or cell == END_CELL:
		return true
	# Keep a small spawn/end lane open so the game cannot be sealed instantly.
	if cell.x <= 1 and cell.y == START_CELL.y:
		return true
	if cell.x >= GRID_COLS - 3 and cell.y == END_CELL.y:
		return true
	if water_cells.has(cell) and not bridge_cells.has(cell):
		return true
	if terrain_block_cells.has(cell):
		return true
	if bridge_cells.has(cell):
		return true
	return false

func get_blocked_cells(extra_cell: Vector2i = Vector2i(-999, -999)) -> Dictionary:
	var blocked: Dictionary = {}

	for tower_data in towers:
		var tower_node: TowerVisual = tower_data["node"]
		if is_instance_valid(tower_node):
			blocked[world_to_cell(tower_node.position)] = true

	if extra_cell.x >= 0:
		blocked[extra_cell] = true

	return blocked

func find_dynamic_path(extra_blocked: Array) -> Array:
	var blocked: Dictionary = get_blocked_cells()
	for c in extra_blocked:
		blocked[c] = true

	var open: Array = [START_CELL]
	var came_from: Dictionary = {}
	var visited: Dictionary = {START_CELL: true}
	var dirs: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

	while not open.is_empty():
		var current: Vector2i = open.pop_front()
		if current == END_CELL:
			break

		for dir in dirs:
			var next_cell: Vector2i = current + dir
			if next_cell.x < 0 or next_cell.x >= GRID_COLS or next_cell.y < 1 or next_cell.y >= GRID_ROWS:
				continue
			if visited.has(next_cell):
				continue
			if blocked.has(next_cell) and next_cell != START_CELL and next_cell != END_CELL:
				continue
			if terrain_block_cells.has(next_cell) and next_cell != START_CELL and next_cell != END_CELL:
				continue
			if water_cells.has(next_cell) and not bridge_cells.has(next_cell):
				continue

			visited[next_cell] = true
			came_from[next_cell] = current
			open.append(next_cell)

	if not visited.has(END_CELL):
		return []

	var cells: Array = []
	var cur: Vector2i = END_CELL
	cells.push_front(cur)

	while cur != START_CELL:
		cur = came_from[cur]
		cells.push_front(cur)

	var points: Array = []
	for cell in cells:
		points.append(cell_to_world(cell))

	return points

func get_path_with_extra_tower(cell: Vector2i) -> Array:
	return find_dynamic_path([cell])

func recalculate_paths_for_enemies() -> void:
	var new_path: Array = find_dynamic_path([])
	if new_path.is_empty():
		return

	path_points = new_path

	for enemy_data in enemies:
		if not bool(enemy_data["alive"]):
			continue
		var enemy_node: EnemyVisual = enemy_data["node"]
		if not is_instance_valid(enemy_node):
			continue
		enemy_data["path"] = path_points.duplicate()
		enemy_data["path_index"] = get_closest_future_path_index(enemy_node.position, path_points)

func get_closest_future_path_index(pos: Vector2, path: Array) -> int:
	var best_index: int = 1
	var best_distance: float = 999999.0

	for i in range(1, path.size()):
		var d: float = pos.distance_to(path[i])
		if d < best_distance:
			best_distance = d
			best_index = i

	return best_index


# =========================================================
# TOWER PLACEMENT / UPGRADES
# =========================================================

func snap_to_grid(pos: Vector2) -> Vector2:
	return cell_to_world(world_to_cell(pos))

func try_place_tower(pos: Vector2) -> void:
	if not tower_defs.has(selected_tower_type):
		return

	var tower_def: Dictionary = tower_defs[selected_tower_type]
	var snapped: Vector2 = snap_to_grid(pos)
	var cell: Vector2i = world_to_cell(snapped)
	var cost: int = int(tower_def["cost"])

	if gold < cost:
		return
	if not can_place_tower(snapped):
		return

	var test_path: Array = get_path_with_extra_tower(cell)
	if test_path.is_empty():
		return

	gold -= cost
	create_tower(snapped, selected_tower_type)
	path_points = test_path
	recalculate_paths_for_enemies()

func create_tower(pos: Vector2, tower_type: String) -> void:
	if not tower_defs.has(tower_type):
		return

	var tower_def: Dictionary = tower_defs[tower_type]
	var tower_node: TowerVisual = TowerVisual.new()
	tower_node.position = pos
	tower_node.tower_type = tower_type
	tower_node.tower_range = float(tower_def["range"])
	$Towers.add_child(tower_node)

	var tower_data: Dictionary = {
		"node": tower_node,
		"type": tower_type,
		"level": 1,
		"max_level": 3,
		"base_cost": int(tower_def["cost"]),
		"damage": int(tower_def["damage"]),
		"range": float(tower_def["range"]),
		"fire_rate": float(tower_def["fire_rate"]),
		"bullet_speed": float(tower_def["bullet_speed"]),
		"cooldown": 0.0
	}

	towers.append(tower_data)

func can_place_tower(pos: Vector2) -> bool:
	var cell: Vector2i = world_to_cell(pos)

	if cell.x < 2 or cell.x > GRID_COLS - 4:
		return false
	if cell.y < 2 or cell.y > GRID_ROWS - 2:
		return false
	if is_reserved_cell(cell):
		return false

	for tower_data in towers:
		var tower_node: TowerVisual = tower_data["node"]
		if is_instance_valid(tower_node) and world_to_cell(tower_node.position) == cell:
			return false

	if base != null:
		var base_rect: Rect2 = Rect2(base.position - Vector2(60, 70), Vector2(120, 120))
		if base_rect.has_point(pos):
			return false

	return true

func draw_placement_preview() -> void:
	if game_over or not game_started:
		return
	if not tower_defs.has(selected_tower_type):
		return

	var mouse: Vector2 = snap_to_grid(get_global_mouse_position())
	var cell: Vector2i = world_to_cell(mouse)
	var tower_def: Dictionary = tower_defs[selected_tower_type]
	var tower_cost: int = int(tower_def["cost"])
	var tower_range: float = float(tower_def["range"])
	var test_path: Array = get_path_with_extra_tower(cell)
	var valid: bool = can_place_tower(mouse) and gold >= tower_cost and not test_path.is_empty()

	var preview_color: Color = Color(0.2, 1.0, 0.25, 0.28)
	if not valid:
		preview_color = Color(1.0, 0.15, 0.15, 0.28)

	draw_circle(mouse, tower_range, Color(preview_color.r, preview_color.g, preview_color.b, 0.10))
	draw_rect(Rect2(mouse - Vector2(20, 20), Vector2(40, 40)), preview_color, true)
	draw_rect(Rect2(mouse - Vector2(20, 20), Vector2(40, 40)), Color(preview_color.r, preview_color.g, preview_color.b, 0.85), false, 2.0)

func find_tower_at(pos: Vector2) -> Dictionary:
	var clicked_cell: Vector2i = world_to_cell(pos)
	for tower_data in towers:
		var tower_node: TowerVisual = tower_data["node"]
		if is_instance_valid(tower_node) and world_to_cell(tower_node.position) == clicked_cell:
			return tower_data
	return {}

func try_upgrade_tower(pos: Vector2) -> void:
	var tower_data: Dictionary = find_tower_at(pos)
	if tower_data.is_empty():
		return
	upgrade_tower(tower_data)

func get_upgrade_cost(tower_data: Dictionary) -> int:
	# Upgrade price is the same as the original tower price each level.
	return int(tower_data["base_cost"])

func upgrade_tower(tower_data: Dictionary) -> void:
	if int(tower_data["level"]) >= int(tower_data["max_level"]):
		return

	var cost: int = get_upgrade_cost(tower_data)
	if gold < cost:
		return

	gold -= cost
	tower_data["level"] = int(tower_data["level"]) + 1
	tower_data["damage"] = int(round(float(tower_data["damage"]) * 1.28))
	tower_data["range"] = float(tower_data["range"]) + 16.0
	tower_data["fire_rate"] = max(0.10, float(tower_data["fire_rate"]) * 0.94)

	var tower_node: TowerVisual = tower_data["node"]
	if is_instance_valid(tower_node):
		tower_node.tower_level = int(tower_data["level"])
		tower_node.tower_range = float(tower_data["range"])


# =========================================================
# BACKGROUND
# =========================================================

func draw_start_background() -> void:
	draw_rect(Rect2(0, 0, SCREEN_W, SCREEN_H), Color(0.07, 0.09, 0.12))
	draw_rect(Rect2(0, 0, SCREEN_W, SCREEN_H), Color(0.02, 0.03, 0.04, 0.35))

	for i in range(18):
		var x: float = 80.0 + float(i * 53 % 900)
		var y: float = 70.0 + float(i * 97 % 460)
		draw_circle(Vector2(x, y), 2.0 + float(i % 3), Color(1.0, 0.74, 0.20, 0.18))

	draw_rect(Rect2(210, 115, 580, 370), Color(0.10, 0.13, 0.16, 0.92))
	draw_rect(Rect2(210, 115, 580, 370), Color(1.0, 0.74, 0.20, 0.75), false, 3.0)

func draw_battlefield() -> void:
	draw_rect(Rect2(0, 0, SCREEN_W, SCREEN_H), Color(0.23, 0.38, 0.22))
	for row in range(0, SCREEN_H, TILE_SIZE):
		for col in range(0, SCREEN_W, TILE_SIZE):
			var alt: int = int((row / TILE_SIZE) + (col / TILE_SIZE)) % 3
			var tile_color: Color = Color(0.24, 0.40, 0.23)
			if alt == 1:
				tile_color = Color(0.22, 0.36, 0.21)
			elif alt == 2:
				tile_color = Color(0.26, 0.42, 0.24)
			draw_rect(Rect2(col, row, TILE_SIZE, TILE_SIZE), tile_color)

	# Water river.
	for cell in water_cells.keys():
		var pos: Vector2 = Vector2(cell.x * TILE_SIZE, cell.y * TILE_SIZE)
		draw_rect(Rect2(pos, Vector2(TILE_SIZE, TILE_SIZE)), Color(0.10, 0.34, 0.58))
		draw_line(pos + Vector2(4, 11), pos + Vector2(36, 7), Color(0.42, 0.72, 0.95, 0.45), 2.0)
		draw_line(pos + Vector2(3, 28), pos + Vector2(34, 24), Color(0.42, 0.72, 0.95, 0.35), 2.0)

	# Bridge across the river.
	for cell in bridge_cells.keys():
		var pos: Vector2 = Vector2(cell.x * TILE_SIZE, cell.y * TILE_SIZE)
		draw_rect(Rect2(pos, Vector2(TILE_SIZE, TILE_SIZE)), Color(0.43, 0.28, 0.15))
		for plank_y in [6, 16, 26, 36]:
			draw_line(pos + Vector2(2, plank_y), pos + Vector2(38, plank_y), Color(0.66, 0.45, 0.24), 2.0)
		draw_line(pos + Vector2(4, 0), pos + Vector2(4, 40), Color(0.20, 0.12, 0.06), 2.0)
		draw_line(pos + Vector2(36, 0), pos + Vector2(36, 40), Color(0.20, 0.12, 0.06), 2.0)

	# Natural blockers that create turns before any towers are placed.
	for cell in terrain_block_cells.keys():
		var center: Vector2 = cell_to_world(cell)
		draw_circle(center + Vector2(0, 8), 15, Color(0, 0, 0, 0.18))
		draw_rect(Rect2(center - Vector2(15, 11), Vector2(30, 22)), Color(0.23, 0.25, 0.19))
		draw_rect(Rect2(center - Vector2(11, 15), Vector2(22, 20)), Color(0.34, 0.38, 0.27))

func draw_dynamic_path() -> void:
	if path_points.size() < 2:
		return

	for i in range(path_points.size() - 1):
		var from_pos: Vector2 = path_points[i]
		var to_pos: Vector2 = path_points[i + 1]
		draw_line(from_pos, to_pos, Color(0.55, 0.43, 0.28), 34.0)
		draw_line(from_pos, to_pos, Color(0.72, 0.58, 0.38), 18.0)


# =========================================================
# WAVES
# =========================================================

func start_wave() -> void:
	if wave > MAX_WAVE:
		win_game()
		return

	wave_active = true
	enemies_spawned = 0

	if wave % 5 == 0:
		enemies_to_spawn = 1
		enemy_spawn_delay = 0.5
	else:
		enemies_to_spawn = 6 + wave * 2
		enemy_spawn_delay = max(0.35, 0.95 - wave * 0.03)

	enemy_spawn_timer = 0.2

func update_wave_spawning(delta: float) -> void:
	if not wave_active:
		return

	enemy_spawn_timer -= delta

	if enemies_spawned < enemies_to_spawn and enemy_spawn_timer <= 0.0:
		spawn_enemy()
		enemies_spawned += 1
		enemy_spawn_timer = enemy_spawn_delay

	if enemies_spawned >= enemies_to_spawn and enemies.is_empty():
		if wave >= MAX_WAVE:
			win_game()
			return
		wave += 1
		gold += 35
		start_wave()

func choose_enemy_type() -> String:
	if wave % 5 == 0:
		return "boss"

	var pool: Array = ["runner", "runner", "runner"]
	if wave >= 2:
		pool.append("fast")
		pool.append("fast")
	if wave >= 3:
		pool.append("armored")
	if wave >= 6:
		pool.append("tank")
	if wave >= 8:
		pool.append("tank")
	return str(pool[randi() % pool.size()])

func spawn_enemy() -> void:
	var enemy_type: String = choose_enemy_type()
	var enemy_node: EnemyVisual = EnemyVisual.new()
	enemy_node.unit_type = enemy_type
	enemy_node.position = path_points[0]
	$Enemies.add_child(enemy_node)

	var hp: int = 70 + wave * 10
	var speed: float = 85.0 + wave * 2.0
	var reward: int = 10

	match enemy_type:
		"runner":
			hp = 70 + wave * 12
			speed = 88.0 + wave * 2.5
			reward = 8
		"fast":
			hp = 50 + wave * 9
			speed = 125.0 + wave * 3.0
			reward = 10
		"armored":
			hp = 150 + wave * 20
			speed = 70.0 + wave * 1.5
			reward = 16
		"tank":
			hp = 280 + wave * 34
			speed = 52.0 + wave * 1.2
			reward = 26
		"boss":
			hp = 1500 + wave * 180
			speed = 42.0 + wave * 0.8
			reward = 250 + wave * 20

	var enemy_data: Dictionary = {
		"node": enemy_node,
		"type": enemy_type,
		"hp": hp,
		"max_hp": hp,
		"path": path_points.duplicate(),
		"path_index": 1,
		"speed": speed,
		"reward": reward,
		"alive": true,
		"slow_timer": 0.0,
		"slow_multiplier": 1.0
	}
	enemies.append(enemy_data)


# =========================================================
# ENEMIES
# =========================================================

func update_enemies(delta: float) -> void:
	for enemy_data in enemies:
		if not bool(enemy_data["alive"]):
			continue

		var enemy_node: EnemyVisual = enemy_data["node"]
		if not is_instance_valid(enemy_node):
			enemy_data["alive"] = false
			continue

		if float(enemy_data["slow_timer"]) > 0.0:
			enemy_data["slow_timer"] = float(enemy_data["slow_timer"]) - delta
			enemy_node.slowed = true
		else:
			enemy_data["slow_multiplier"] = 1.0
			enemy_node.slowed = false

		var enemy_path: Array = enemy_data["path"]
		if int(enemy_data["path_index"]) >= enemy_path.size():
			damage_base(enemy_data)
			continue

		var target: Vector2 = enemy_path[int(enemy_data["path_index"])]
		var direction: Vector2 = target - enemy_node.position

		if direction.length() < 6.0:
			enemy_data["path_index"] = int(enemy_data["path_index"]) + 1
		else:
			var final_speed: float = float(enemy_data["speed"]) * float(enemy_data["slow_multiplier"])
			enemy_node.position += direction.normalized() * final_speed * delta

		enemy_node.hp_pct = float(enemy_data["hp"]) / float(enemy_data["max_hp"])

func damage_base(enemy_data: Dictionary) -> void:
	enemy_data["alive"] = false
	var enemy_node: EnemyVisual = enemy_data["node"]
	if is_instance_valid(enemy_node):
		enemy_node.queue_free()

	base_health -= 1
	base.hp_pct = float(base_health) / float(max_base_health)
	base.take_hit()

	if base_health <= 0:
		end_game()


# =========================================================
# TOWERS
# =========================================================

func update_towers(delta: float) -> void:
	for tower_data in towers:
		tower_data["cooldown"] = float(tower_data["cooldown"]) - delta
		var target_enemy = find_nearest_enemy_in_range(tower_data)
		var tower_node: TowerVisual = tower_data["node"]

		if not is_instance_valid(tower_node):
			continue

		if target_enemy != null and is_instance_valid(target_enemy["node"]):
			var enemy_node: EnemyVisual = target_enemy["node"]
			tower_node.aim_angle = (enemy_node.position - tower_node.position).angle()

		if float(tower_data["cooldown"]) > 0.0:
			continue

		if target_enemy != null:
			shoot_at_enemy(tower_data, target_enemy)
			tower_node.fire()
			tower_data["cooldown"] = float(tower_data["fire_rate"])

func find_nearest_enemy_in_range(tower_data: Dictionary):
	var nearest_enemy = null
	var nearest_distance: float = float(tower_data["range"])
	var tower_node: TowerVisual = tower_data["node"]
	if not is_instance_valid(tower_node):
		return null

	for enemy_data in enemies:
		if not bool(enemy_data["alive"]):
			continue
		var enemy_node: EnemyVisual = enemy_data["node"]
		if not is_instance_valid(enemy_node):
			continue
		var distance: float = tower_node.position.distance_to(enemy_node.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy_data
	return nearest_enemy

func shoot_at_enemy(tower_data: Dictionary, enemy_data: Dictionary) -> void:
	var tower_node: TowerVisual = tower_data["node"]
	if not is_instance_valid(tower_node):
		return

	var bullet_node: BulletVisual = BulletVisual.new()
	bullet_node.position = tower_node.position + Vector2(0, -10)
	bullet_node.bullet_type = str(tower_data["type"])
	$Bullets.add_child(bullet_node)

	var bullet_data: Dictionary = {
		"node": bullet_node,
		"target": enemy_data,
		"speed": float(tower_data["bullet_speed"]),
		"damage": int(tower_data["damage"]),
		"type": str(tower_data["type"]),
		"alive": true
	}
	bullets.append(bullet_data)


# =========================================================
# BULLETS
# =========================================================

func update_bullets(delta: float) -> void:
	for bullet_data in bullets:
		if not bool(bullet_data["alive"]):
			continue

		var bullet_node: BulletVisual = bullet_data["node"]
		var target_enemy: Dictionary = bullet_data["target"]

		if target_enemy == null or not bool(target_enemy["alive"]):
			bullet_data["alive"] = false
			if is_instance_valid(bullet_node):
				bullet_node.queue_free()
			continue

		var enemy_node: EnemyVisual = target_enemy["node"]
		if not is_instance_valid(enemy_node):
			bullet_data["alive"] = false
			if is_instance_valid(bullet_node):
				bullet_node.queue_free()
			continue

		var target_pos: Vector2 = enemy_node.position + Vector2(0, -4)
		var direction: Vector2 = target_pos - bullet_node.position
		bullet_node.rotation_angle = direction.angle()

		if direction.length() < 12.0:
			hit_enemy(bullet_data, target_enemy)
		else:
			bullet_node.position += direction.normalized() * float(bullet_data["speed"]) * delta

func hit_enemy(bullet_data: Dictionary, enemy_data: Dictionary) -> void:
	var enemy_node: EnemyVisual = enemy_data["node"]
	var bullet_type: String = str(bullet_data["type"])
	var damage: int = int(bullet_data["damage"])
	enemy_data["hp"] = int(enemy_data["hp"]) - damage

	if bullet_type == "Tar":
		enemy_data["slow_multiplier"] = 0.45
		enemy_data["slow_timer"] = 4.0

	if bullet_type == "Minobac" and is_instance_valid(enemy_node):
		apply_splash_damage(enemy_node.position, 90.0, 26, enemy_data)
		create_destroy_effect(enemy_node.position)

	if is_instance_valid(enemy_node):
		enemy_node.flash_hit()
		enemy_node.hp_pct = float(max(int(enemy_data["hp"]), 0)) / float(enemy_data["max_hp"])

	var bullet_node: BulletVisual = bullet_data["node"]
	if is_instance_valid(bullet_node):
		bullet_node.queue_free()
	bullet_data["alive"] = false

	if int(enemy_data["hp"]) <= 0:
		kill_enemy(enemy_data)

func apply_splash_damage(center: Vector2, radius: float, damage: int, direct_target: Dictionary) -> void:
	for enemy_data in enemies:
		if not bool(enemy_data["alive"]):
			continue
		if enemy_data["node"] == direct_target["node"]:
			continue
		var enemy_node: EnemyVisual = enemy_data["node"]
		if not is_instance_valid(enemy_node):
			continue
		if enemy_node.position.distance_to(center) <= radius:
			enemy_data["hp"] = int(enemy_data["hp"]) - damage
			enemy_node.flash_hit()
			enemy_node.hp_pct = float(max(int(enemy_data["hp"]), 0)) / float(enemy_data["max_hp"])
			if int(enemy_data["hp"]) <= 0:
				kill_enemy(enemy_data)

func kill_enemy(enemy_data: Dictionary) -> void:
	if not bool(enemy_data["alive"]):
		return

	enemy_data["alive"] = false
	var death_pos: Vector2 = Vector2.ZERO
	var enemy_node: EnemyVisual = enemy_data["node"]
	if is_instance_valid(enemy_node):
		death_pos = enemy_node.position
		enemy_node.queue_free()

	gold += int(enemy_data["reward"])
	score += 1
	create_destroy_effect(death_pos)


# =========================================================
# EFFECTS / CLEANUP
# =========================================================

func create_destroy_effect(pos: Vector2) -> void:
	var effect: PopEffect = PopEffect.new()
	effect.position = pos
	$Effects.add_child(effect)

func cleanup_dead_objects() -> void:
	enemies = enemies.filter(func(enemy_data): return bool(enemy_data["alive"]))
	bullets = bullets.filter(func(bullet_data): return bool(bullet_data["alive"]))


# =========================================================
# UI / GAME OVER
# =========================================================

func update_ui() -> void:
	if ui_label == null or status_label == null:
		return

	if not game_started:
		ui_label.visible = false
		status_label.visible = false
		return

	ui_label.visible = true
	status_label.visible = true

	if not tower_defs.has(selected_tower_type):
		return

	var selected: Dictionary = tower_defs[selected_tower_type]
	var hovered_tower: Dictionary = find_tower_at(get_global_mouse_position())
	var upgrade_text: String = "Right click tower to upgrade. Upgrade price = same as tower price."
	if not hovered_tower.is_empty():
		if int(hovered_tower["level"]) >= int(hovered_tower["max_level"]):
			upgrade_text = "Hovered tower: MAX LEVEL"
		else:
			upgrade_text = "Hovered tower upgrade: $%d" % get_upgrade_cost(hovered_tower)

	ui_label.text = "Wave: %d / %d
Base HP: %d / %d
Gold: %d
Enemies Defeated: %d" % [wave, MAX_WAVE, base_health, max_base_health, gold, score]

	status_label.text = "1 Ironclad $%d | 2 Brzina $%d | 3 Tar $%d
4 Perista $%d | 5 Minobac $%d
Selected: %s | Left click place | %s" % [
		int(tower_defs["Ironclad"]["cost"]),
		int(tower_defs["Brzina"]["cost"]),
		int(tower_defs["Tar"]["cost"]),
		int(tower_defs["Perista"]["cost"]),
		int(tower_defs["Minobac"]["cost"]),
		str(selected["name"]),
		upgrade_text
	]

func end_game() -> void:
	game_over = true
	game_won = false
	show_end_label("BASE FALLEN")

func win_game() -> void:
	game_over = true
	game_won = true
	show_end_label("VICTORY - WAVE 20 CLEARED")

func show_end_label(title: String) -> void:
	var game_over_label: Label = Label.new()
	game_over_label.text = "%s
Wave Reached: %d / %d
Enemies Defeated: %d
Press R to Restart" % [title, wave, MAX_WAVE, score]
	game_over_label.position = Vector2(300, 230)
	game_over_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.20))
	game_over_label.add_theme_font_size_override("font_size", 30)
	add_child(game_over_label)
