extends Node2D

# -------------------------
# GAME SETTINGS
# -------------------------

var base_health = 10
var gold = 100
var wave = 1
var score = 0
var game_over = false

var enemy_speed = 85
var bullet_speed = 500
var tower_range = 260
var tower_damage = 25
var tower_fire_rate = 0.65

var enemy_spawn_timer = 0.0
var enemy_spawn_delay = 1.0
var enemies_to_spawn = 8
var enemies_spawned = 0
var wave_active = true

# -------------------------
# NODE REFERENCES
# -------------------------

var tower
var base
var path_points = []
var enemies = []
var bullets = []
var tower_cooldown = 0.0

var ui_label


# -------------------------
# START GAME
# -------------------------

func _ready():
	create_game_objects()
	create_path()
	start_wave()


# -------------------------
# MAIN LOOP
# -------------------------

func _process(delta):
	if game_over:
		if Input.is_key_pressed(KEY_R):
			get_tree().reload_current_scene()
		return

	update_wave_spawning(delta)
	update_enemies(delta)
	update_tower(delta)
	update_bullets(delta)
	cleanup_dead_objects()
	update_ui()


# -------------------------
# CREATE OBJECTS
# -------------------------

func create_game_objects():
	# Background
	var background = ColorRect.new()
	background.position = Vector2(0, 0)
	background.size = Vector2(1000, 600)
	background.color = Color(0.18, 0.22, 0.18)
	add_child(background)

	# Path visual
	create_path_visuals()

	# Tower
	tower = ColorRect.new()
	tower.position = Vector2(250, 260)
	tower.size = Vector2(60, 60)
	tower.color = Color(0.1, 0.3, 0.9)
	add_child(tower)

	# Tower label
	var tower_label = Label.new()
	tower_label.text = "TOWER"
	tower_label.position = Vector2(245, 235)
	tower_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(tower_label)

	# Base
	base = ColorRect.new()
	base.position = Vector2(820, 260)
	base.size = Vector2(90, 90)
	base.color = Color(0.25, 0.25, 0.25)
	add_child(base)

	# Base label
	var base_label = Label.new()
	base_label.text = "BASE"
	base_label.position = Vector2(840, 235)
	base_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(base_label)

	# UI label
	ui_label = Label.new()
	ui_label.position = Vector2(20, 20)
	ui_label.add_theme_color_override("font_color", Color.WHITE)
	ui_label.add_theme_font_size_override("font_size", 20)
	add_child(ui_label)


func create_path():
	path_points = [
		Vector2(-50, 310),
		Vector2(150, 310),
		Vector2(150, 150),
		Vector2(420, 150),
		Vector2(420, 420),
		Vector2(650, 420),
		Vector2(650, 310),
		Vector2(850, 310)
	]


func create_path_visuals():
	var path_tiles = [
		Rect2(0, 290, 170, 50),
		Rect2(125, 150, 50, 190),
		Rect2(150, 125, 290, 50),
		Rect2(395, 150, 50, 290),
		Rect2(420, 395, 250, 50),
		Rect2(625, 310, 50, 135),
		Rect2(650, 285, 220, 50)
	]

	for rect in path_tiles:
		var path_piece = ColorRect.new()
		path_piece.position = rect.position
		path_piece.size = rect.size
		path_piece.color = Color(0.48, 0.36, 0.22)
		add_child(path_piece)


# -------------------------
# WAVES
# -------------------------

func start_wave():
	wave_active = true
	enemies_spawned = 0
	enemies_to_spawn = 6 + wave * 2
	enemy_spawn_delay = max(0.35, 1.0 - wave * 0.04)


func update_wave_spawning(delta):
	if not wave_active:
		return

	enemy_spawn_timer -= delta

	if enemies_spawned < enemies_to_spawn and enemy_spawn_timer <= 0:
		spawn_enemy()
		enemies_spawned += 1
		enemy_spawn_timer = enemy_spawn_delay

	if enemies_spawned >= enemies_to_spawn and enemies.size() == 0:
		wave += 1
		gold += 25
		start_wave()


func spawn_enemy():
	var enemy = ColorRect.new()
	enemy.position = path_points[0]
	enemy.size = Vector2(42, 42)
	enemy.color = Color(0.75, 0.08, 0.06)
	add_child(enemy)

	var enemy_data = {
		"node": enemy,
		"hp": 60 + wave * 12,
		"max_hp": 60 + wave * 12,
		"path_index": 1,
		"speed": enemy_speed + wave * 3,
		"alive": true
	}

	enemies.append(enemy_data)


# -------------------------
# ENEMY LOGIC
# -------------------------

func update_enemies(delta):
	for enemy_data in enemies:
		if not enemy_data.alive:
			continue

		var enemy_node = enemy_data.node

		if enemy_data.path_index >= path_points.size():
			damage_base(enemy_data)
			continue

		var target = path_points[enemy_data.path_index]
		var direction = target - enemy_node.position

		if direction.length() < 5:
			enemy_data.path_index += 1
		else:
			enemy_node.position += direction.normalized() * enemy_data.speed * delta

		update_enemy_color(enemy_data)


func update_enemy_color(enemy_data):
	var hp_percent = float(enemy_data.hp) / float(enemy_data.max_hp)

	if hp_percent > 0.6:
		enemy_data.node.color = Color(0.75, 0.08, 0.06)
	elif hp_percent > 0.3:
		enemy_data.node.color = Color(0.9, 0.45, 0.05)
	else:
		enemy_data.node.color = Color(0.95, 0.1, 0.05)


func damage_base(enemy_data):
	base_health -= 1
	enemy_data.alive = false
	enemy_data.node.queue_free()

	if base_health <= 0:
		end_game()


# -------------------------
# TOWER LOGIC
# -------------------------

func update_tower(delta):
	tower_cooldown -= delta

	if tower_cooldown > 0:
		return

	var target_enemy = find_nearest_enemy_in_range()

	if target_enemy != null:
		shoot_at_enemy(target_enemy)
		tower_cooldown = tower_fire_rate


func find_nearest_enemy_in_range():
	var tower_center = tower.position + tower.size / 2
	var nearest_enemy = null
	var nearest_distance = tower_range

	for enemy_data in enemies:
		if not enemy_data.alive:
			continue

		var enemy_center = enemy_data.node.position + enemy_data.node.size / 2
		var distance = tower_center.distance_to(enemy_center)

		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy_data

	return nearest_enemy


func shoot_at_enemy(enemy_data):
	var bullet = ColorRect.new()
	bullet.size = Vector2(14, 14)
	bullet.color = Color(1.0, 0.85, 0.05)

	var tower_center = tower.position + tower.size / 2
	var enemy_center = enemy_data.node.position + enemy_data.node.size / 2

	bullet.position = tower_center - bullet.size / 2
	add_child(bullet)

	var bullet_data = {
		"node": bullet,
		"target": enemy_data,
		"speed": bullet_speed,
		"damage": tower_damage,
		"alive": true
	}

	bullets.append(bullet_data)


# -------------------------
# BULLET LOGIC
# -------------------------

func update_bullets(delta):
	for bullet_data in bullets:
		if not bullet_data.alive:
			continue

		var bullet_node = bullet_data.node
		var target_enemy = bullet_data.target

		if target_enemy == null or not target_enemy.alive:
			bullet_data.alive = false
			bullet_node.queue_free()
			continue

		var enemy_center = target_enemy.node.position + target_enemy.node.size / 2
		var bullet_center = bullet_node.position + bullet_node.size / 2
		var direction = enemy_center - bullet_center

		if direction.length() < 12:
			hit_enemy(bullet_data, target_enemy)
		else:
			bullet_node.position += direction.normalized() * bullet_data.speed * delta


func hit_enemy(bullet_data, enemy_data):
	enemy_data.hp -= bullet_data.damage

	bullet_data.alive = false
	bullet_data.node.queue_free()

	if enemy_data.hp <= 0:
		kill_enemy(enemy_data)


func kill_enemy(enemy_data):
	enemy_data.alive = false
	enemy_data.node.queue_free()

	gold += 10
	score += 1

	create_destroy_effect(enemy_data.node.position)


func create_destroy_effect(pos):
	var effect = ColorRect.new()
	effect.position = pos
	effect.size = Vector2(45, 45)
	effect.color = Color(0.9, 0.55, 0.1)
	add_child(effect)

	await get_tree().create_timer(0.15).timeout

	if is_instance_valid(effect):
		effect.queue_free()


# -------------------------
# CLEANUP
# -------------------------

func cleanup_dead_objects():
	enemies = enemies.filter(func(e): return e.alive)
	bullets = bullets.filter(func(b): return b.alive)


# -------------------------
# UI / GAME OVER
# -------------------------

func update_ui():
	ui_label.text = "Solar Ironline Godot Prototype\nWave: %s\nBase HP: %s\nGold: %s\nEnemies Defeated: %s\nPress R to restart if game ends" % [
		wave,
		base_health,
		gold,
		score
	]


func end_game():
	game_over = true

	var game_over_label = Label.new()
	game_over_label.text = "BASE FALLEN\nPress R to Restart"
	game_over_label.position = Vector2(360, 250)
	game_over_label.add_theme_color_override("font_color", Color.RED)
	game_over_label.add_theme_font_size_override("font_size", 34)
	add_child(game_over_label)
