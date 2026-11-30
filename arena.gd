extends Node2D

const FIELD := Rect2(32, 82, 896, 482)
const EXIT := Rect2(880, 290, 48, 70)
const ROOMS := [
	{"name": "Relay Bay", "walls": [Rect2(410, 210, 90, 220)],
	 "enemies": [Vector2(670, 190), Vector2(744, 454)]},
	{"name": "Split Junction", "walls": [Rect2(345, 82, 44, 260), Rect2(580, 320, 44, 244)],
	 "enemies": [Vector2(488, 225), Vector2(740, 148), Vector2(774, 466)]},
	{"name": "Cooling Array", "walls": [Rect2(385, 177, 110, 84), Rect2(385, 393, 110, 84), Rect2(646, 267, 92, 100)],
	 "enemies": [Vector2(540, 152), Vector2(536, 490), Vector2(806, 211), Vector2(815, 440)]},
]

var room := 0
var health := 5
var player := Vector2.ZERO
var enemies: Array[Vector2] = []
var shots: Array[Dictionary] = []
var fire_delay := 0.0
var hit_delay := 0.0
var won := false


func _ready() -> void:
	enter_room()


func enter_room() -> void:
	player = Vector2(103, 325)
	enemies.assign(ROOMS[room]["enemies"])
	shots.clear()
	fire_delay = 0.0
	hit_delay = 0.0


func move_body(position_in: Vector2, motion: Vector2, radius: float) -> Vector2:
	var next := position_in
	for offset in [Vector2(motion.x, 0), Vector2(0, motion.y)]:
		var candidate: Vector2 = next + offset
		if not FIELD.grow(-radius).has_point(candidate):
			continue
		var blocked := false
		for wall: Rect2 in ROOMS[room]["walls"]:
			if wall.grow(radius).has_point(candidate):
				blocked = true
				break
		if not blocked:
			next = candidate
	return next


func _physics_process(delta: float) -> void:
	if health <= 0 or won:
		if Input.is_physical_key_pressed(KEY_R):
			room = 0
			health = 5
			won = false
			enter_room()
		queue_redraw()
		return

	var movement := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	)
	player = move_body(player, movement.normalized() * 265.0 * delta, 13.0)
	fire_delay -= delta
	hit_delay -= delta
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fire_delay <= 0.0:
		var direction := player.direction_to(get_global_mouse_position())
		if direction != Vector2.ZERO:
			shots.append({"position": player, "velocity": direction * 680.0})
			fire_delay = 0.16

	for index in enemies.size():
		var enemy := enemies[index]
		enemies[index] = move_body(enemy, enemy.direction_to(player) * 105.0 * delta, 15.0)
		if enemies[index].distance_to(player) < 28.0 and hit_delay <= 0.0:
			health -= 1
			hit_delay = 0.85
			if health <= 0:
				queue_redraw()
				return

	for index in range(shots.size() - 1, -1, -1):
		var shot := shots[index]
		var position_in: Vector2 = shot["position"]
		var motion: Vector2 = shot["velocity"] * delta
		var next := move_body(position_in, motion, 3.0)
		if not next.is_equal_approx(position_in + motion):
			shots.remove_at(index)
			continue
		shot["position"] = next
		for enemy_index in enemies.size():
			if next.distance_to(enemies[enemy_index]) <= 18.0:
				enemies.remove_at(enemy_index)
				shots.remove_at(index)
				break

	if enemies.is_empty() and EXIT.has_point(player):
		if room + 1 == ROOMS.size():
			won = true
		else:
			room += 1
			enter_room()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 600), Color("#101820"))
	draw_rect(FIELD, Color("#182831"))
	for x in range(48, 928, 32):
		draw_line(Vector2(x, 82), Vector2(x, 564), Color("#223640"))
	for y in range(98, 564, 32):
		draw_line(Vector2(32, y), Vector2(928, y), Color("#223640"))
	draw_rect(FIELD, Color("#44606c"), false, 2.0)
	for wall: Rect2 in ROOMS[room]["walls"]:
		draw_rect(wall, Color("#2d4551"))
		draw_rect(wall, Color("#5a7884"), false, 2.0)
	draw_rect(EXIT, Color("#64d9a3") if enemies.is_empty() else Color("#aa624c"))
	for enemy in enemies:
		draw_circle(enemy, 15, Color("#ff815f"), true, -1.0, true)
	for shot in shots:
		draw_circle(shot["position"], 3, Color("#f9df8a"))
	var player_color := Color("#a2edff") if hit_delay <= 0.0 else Color("#f7c989")
	draw_circle(player, 13, player_color, true, -1.0, true)
	draw_line(player, player + player.direction_to(get_global_mouse_position()) * 22.0, player_color, 2.0, true)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(32, 32), "%s  ·  %d/%d" % [ROOMS[room]["name"], room + 1, ROOMS.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
	draw_string(font, Vector2(32, 62), "WASD / Move     Mouse / Aim and fire", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#adc0c8"))
	var status := "Hull %d    ·    Hostiles %d" % [health, enemies.size()]
	if enemies.is_empty():
		status = "Hull %d    ·    Exit unlocked" % health
	draw_string(font, Vector2(685, 34), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 17)
	if won or health <= 0:
		draw_rect(Rect2(240, 225, 480, 150), Color("#101820"))
		draw_string(font, Vector2(240, 283), "Signal recovered" if won else "Suit offline", HORIZONTAL_ALIGNMENT_CENTER, 480, 30)
		draw_string(font, Vector2(240, 329), "Press R to restart", HORIZONTAL_ALIGNMENT_CENTER, 480, 18)
