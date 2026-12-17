extends Node2D

const VIEW_SIZE := Vector2(960, 540)
const PLAYER_SPEED := 180.0
const INTERACTION_DISTANCE := 88.0
const PLAYER_FEET_OFFSET := Vector2(0, 103)
const TABLE_COLLIDER := Rect2(278, 254, 386, 194)
const CHARACTERS := {
	"Аня": {
		"position": Vector2(698, 256),
		"skin": "#f0c7a3",
		"hair": "#3a281f",
		"eyes": "#5d402d",
		"top": "#f4f0df",
		"bottom": "#3e6a96",
		"accent": "#4f78a3",
		"style": "shoulder_wavy",
		"line": "Ну же! Давайте уже чем-нибудь займемся! Праздник же го тусить! Надо чето делать!"
	},
	"Феруза": {
		"position": Vector2(260, 265),
		"skin": "#b9815b",
		"hair": "#1d1918",
		"eyes": "#493126",
		"top": "#74747a",
		"bottom": "#3e4148",
		"accent": "#a5a5a8",
		"style": "glasses",
		"line": "Как круто что мы все таки собрались впервые вместе отметить этот Новый Год вместе"
	},
	"Таня": {
		"position": Vector2(710, 365),
		"skin": "#dfc0a1",
		"hair": "#2a1e1b",
		"eyes": "#65a66e",
		"top": "#4b392f",
		"bottom": "#25282b",
		"accent": "#755c49",
		"style": "long_wavy",
		"line": "О, Артем снизошел до нас боже. Это че новогоднее чудо?"
	},
	"Лиля": {
		"position": Vector2(420, 355),
		"skin": "#eac9ad",
		"hair": "#625044",
		"eyes": "#777ea5",
		"top": "#24252b",
		"bottom": "#7394a8",
		"accent": "#9fb5c1",
		"style": "straight",
		"line": "Как хорошо что сегодня нет работы и я смогла спокойно прийти, чтобы посидеть с вами, а то задолбала уже эта работа"
	},
	"Алина": {
		"position": Vector2(300, 355),
		"skin": "#e7c3a7",
		"hair": "#51463f",
		"eyes": "#6e5143",
		"top": "#7d2f3f",
		"bottom": "#55313a",
		"accent": "#a74a58",
		"style": "bob",
		"line": "Смотрите как я украсила дом! Надеюсь вам нравится, как хорошо что вы пришли"
	}
}

const CHARACTER_ORDER := ["Аня", "Феруза", "Таня", "Лиля", "Алина"]

var player_position := Vector2(510, 355)
var talked_to: Array[String] = []
var phase := "intro"
var dialogue_speaker := "Артём"
var dialogue_text := "Ухты... я серьезно нашел в себе капельку энергии прийти сегодня, я давно не видел своих друзей, здорово что мы все собрались, настроение у меня конечно как обычно мрачное... подойду и спрошу у друзей как они."
var visible_character_count := 0
var typewriter_accumulator := 0.0
var interaction_hint := ""
var scene_flash := 0.0
var elapsed := 0.0
var player_is_moving := false
var player_facing := Vector2.DOWN


func _ready() -> void:
	_setup_input()
	_set_dialogue(dialogue_speaker, dialogue_text)
	var music: Node = load("res://scripts/holiday_music.gd").new()
	add_child(music)
	DisplayServer.window_set_title("Шесть искр до полуночи")
	queue_redraw()


func _setup_input() -> void:
	var bindings := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT]
	}
	for action: String in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		else:
			InputMap.action_erase_events(action)
		for keycode in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)


func _process(delta: float) -> void:
	elapsed += delta
	if phase == "room":
		var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		player_is_moving = direction != Vector2.ZERO
		if direction != Vector2.ZERO:
			player_facing = direction
			_move_player(direction.normalized() * PLAYER_SPEED * delta)
	else:
		player_is_moving = false
	_update_typewriter(delta)
	if scene_flash > 0.0:
		scene_flash = maxf(0.0, scene_flash - delta * 0.65)
	queue_redraw()


func _move_player(motion: Vector2) -> void:
	var horizontal := player_position + Vector2(motion.x, 0)
	if _is_walkable(horizontal):
		player_position = horizontal

	var vertical := player_position + Vector2(0, motion.y)
	if _is_walkable(vertical):
		player_position = vertical


func _is_walkable(candidate: Vector2) -> bool:
	var feet := candidate + PLAYER_FEET_OFFSET
	if feet.x < 28.0 or feet.x > 932.0 or feet.y < 208.0 or feet.y > 525.0:
		return false

	if TABLE_COLLIDER.has_point(feet):
		return false
	if Rect2(54, 321, 145, 163).has_point(feet):
		return false
	if Rect2(739, 289, 148, 182).has_point(feet):
		return false

	return true


func _set_dialogue(speaker: String, text: String) -> void:
	dialogue_speaker = speaker
	dialogue_text = text
	visible_character_count = 0
	typewriter_accumulator = 0.0


func _visible_dialogue() -> String:
	return dialogue_text.substr(0, visible_character_count)


func _update_typewriter(delta: float) -> void:
	if visible_character_count >= dialogue_text.length():
		return

	typewriter_accumulator += delta
	while typewriter_accumulator >= 0.026 and visible_character_count < dialogue_text.length():
		typewriter_accumulator -= 0.026
		visible_character_count += 1
		var character := dialogue_text.substr(visible_character_count - 1, 1)
		if character in [".", ",", "!", "?", ":", "—"]:
			typewriter_accumulator -= 0.052


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return

	if visible_character_count < dialogue_text.length() and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E]:
		visible_character_count = dialogue_text.length()
		typewriter_accumulator = 0.0
		queue_redraw()
		return

	match phase:
		"intro":
			if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE:
				phase = "room"
				_set_dialogue("", "Подойди к друзьям и нажми E, чтобы поговорить.")
		"room":
			if event.keycode == KEY_E:
				_talk_to_nearest()
			elif (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE) and talked_to.size() == CHARACTER_ORDER.size():
				phase = "darkness"
				_set_dialogue("Госпожа Дурман", "Вы больше никогда не увидите друг друга. Вы навсегда останетесь одни, а ваш Новый год будет испорчен!")
				scene_flash = 0.0
		"darkness":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "green_flash"
				scene_flash = 1.0
				_set_dialogue("", "Зелёная вспышка — и друзья исчезают в разных мирах.")
		"green_flash":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "artem_world"
				scene_flash = 0.0
				_set_dialogue("Артём · Город недосказанных вещей", "Заснеженный город хранит ответы за шутками, намёками и недосказанными словами.")
		"artem_world":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "room"
				talked_to.clear()
				player_position = Vector2(510, 355)
				_set_dialogue("", "Это начало приключения. Скоро здесь появится мир Артёма.")
	queue_redraw()


func _talk_to_nearest() -> void:
	var nearest_name := ""
	var nearest_distance := INTERACTION_DISTANCE
	for character_name: String in CHARACTER_ORDER:
		var character: Dictionary = CHARACTERS[character_name]
		var distance: float = player_position.distance_to(character["position"])
		if distance < nearest_distance:
			nearest_name = character_name
			nearest_distance = distance
	if nearest_name.is_empty():
		_set_dialogue("", "Подойди ближе к другу, чтобы поговорить.")
		return
	_set_dialogue(nearest_name, CHARACTERS[nearest_name]["line"])
	if not talked_to.has(nearest_name):
		talked_to.append(nearest_name)


func _draw() -> void:
	_draw_room()
	if phase == "intro":
		_draw_intro_overlay()
	elif phase == "darkness":
		_draw_darkness()
	elif phase == "green_flash":
		_draw_green_flash()
	elif phase == "artem_world":
		_draw_artem_world()
	_draw_dialogue_box()


func _draw_room() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color("#263944"))
	_draw_wall()
	_draw_floor()
	_draw_rug()
	_draw_window(Rect2(54, 45, 205, 132))
	_draw_window(Rect2(687, 42, 215, 136))
	_draw_picture_frame()
	_draw_shelf()
	_draw_fireplace()
	_draw_table()
	_draw_tree()
	_draw_garland()
	_draw_room_lights()

	var draw_order: Array[Dictionary] = []
	for character_name: String in CHARACTER_ORDER:
		var character: Dictionary = CHARACTERS[character_name]
		draw_order.append({"name": character_name, "position": character["position"]})
	draw_order.append({"name": "Артём", "position": player_position})
	draw_order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["position"].y < b["position"].y)
	for index in range(draw_order.size()):
		var entry: Dictionary = draw_order[index]
		var character_name: String = entry["name"]
		var position: Vector2 = entry["position"]
		var character_data: Dictionary = {
			"skin": "#c89b78", "hair": "#3a281f", "eyes": "#68a9d6",
			"top": "#777b80", "bottom": "#374250", "accent": "#aeb4b8",
			"style": "fringe"
		}
		if character_name != "Артём":
			character_data = CHARACTERS[character_name]
		var character_phase := float(index) * 1.31
		if character_name != "Артём":
			position.y += sin(elapsed * 2.2 + character_phase) * 1.25
		_draw_character(character_name, position, character_data, character_phase)


func _draw_wall() -> void:
	draw_rect(Rect2(0, 0, 960, 202), Color("#49616a"))
	for x in range(0, 960, 48):
		draw_rect(Rect2(x, 0, 2, 190), Color("#3d535e"))
		draw_rect(Rect2(x + 24, 0, 2, 190), Color("#627984"))
	for y in range(0, 190, 48):
		for x in range(12 + (y % 96), 960, 48):
			draw_rect(Rect2(x, y + 9, 8, 6), Color("#b68b62"))
			draw_rect(Rect2(x + 9, y + 15, 3, 5), Color("#d0a878"))
	draw_rect(Rect2(0, 194, 960, 13), Color("#865d48"))
	draw_rect(Rect2(0, 194, 960, 4), Color("#a87a57"))


func _draw_floor() -> void:
	draw_rect(Rect2(0, 207, 960, 333), Color("#704b38"))
	for row in range(14):
		var y := 207 + row * 24
		var offset := 0 if row % 2 == 0 else 28
		for x in range(-offset, 960, 56):
			var plank := Color("#916346") if row % 2 == 0 else Color("#82583f")
			draw_rect(Rect2(x + 1, y + 1, 53, 21), plank)
			draw_rect(Rect2(x + 3, y + 3, 47, 2), plank.lightened(0.12))
			draw_rect(Rect2(x + 8, y + 11, 25, 2), plank.darkened(0.12))
			draw_rect(Rect2(x + 5, y + 5, 2, 2), Color("#c59b6d"))
			draw_rect(Rect2(x + 48, y + 17, 2, 2), Color("#c59b6d"))
	draw_rect(Rect2(0, 526, 960, 14), Color("#4b342e"))
	draw_rect(Rect2(0, 526, 960, 4), Color("#b17b53"))


func _draw_rug() -> void:
	draw_rect(Rect2(244, 230, 472, 272), Color("#4c3038"))
	draw_rect(Rect2(254, 240, 452, 252), Color("#873f43"))
	draw_rect(Rect2(266, 252, 428, 228), Color("#a3544d"))
	draw_rect(Rect2(278, 264, 404, 204), Color("#9a5148"))
	for x in range(280, 682, 16):
		draw_rect(Rect2(x, 246, 7, 4), Color("#e0bd79"))
		draw_rect(Rect2(x, 482, 7, 4), Color("#e0bd79"))
	for y in range(264, 472, 16):
		draw_rect(Rect2(264, y, 4, 7), Color("#e0bd79"))
		draw_rect(Rect2(690, y, 4, 7), Color("#e0bd79"))
	draw_rect(Rect2(470, 240, 20, 4), Color("#e8cb86"))
	draw_rect(Rect2(478, 234, 4, 16), Color("#e8cb86"))


func _draw_window(rect: Rect2) -> void:
	draw_rect(rect.grow(8), Color("#202b35"))
	draw_rect(rect, Color("#78969a"))
	draw_rect(rect.grow(-10), Color("#a8c6bd"))
	draw_rect(Rect2(rect.position.x + rect.size.x * 0.5 - 4, rect.position.y + 8, 8, rect.size.y - 16), Color("#637d7d"))
	draw_rect(Rect2(rect.position.x + 8, rect.position.y + rect.size.y * 0.5 - 4, rect.size.x - 16, 8), Color("#637d7d"))
	for i in range(6):
		var snow_x := rect.position.x + 20 + fposmod(float(i * 43) + elapsed * 8.0, rect.size.x - 38)
		var snow_y := rect.position.y + 18 + fposmod(float(i * 27) + elapsed * 12.0, rect.size.y - 34)
		draw_rect(Rect2(snow_x, snow_y, 3, 3), Color("#e7e9d8"))
	draw_rect(Rect2(rect.position.x - 3, rect.position.y - 7, 15, rect.size.y + 14), Color("#9a514b"))
	draw_rect(Rect2(rect.end.x - 12, rect.position.y - 7, 15, rect.size.y + 14), Color("#9a514b"))
	draw_rect(Rect2(rect.position.x - 7, rect.position.y - 9, rect.size.x + 14, 11), Color("#c18b60"))
	draw_rect(Rect2(rect.position.x - 3, rect.position.y - 5, 7, 9), Color("#dfb577"))
	draw_rect(Rect2(rect.end.x - 4, rect.position.y - 5, 7, 9), Color("#dfb577"))


func _draw_picture_frame() -> void:
	draw_rect(Rect2(314, 54, 76, 98), Color("#664b35"))
	draw_rect(Rect2(322, 62, 60, 82), Color("#e3cd98"))
	draw_rect(Rect2(331, 73, 42, 37), Color("#648b8a"))
	draw_rect(Rect2(331, 109, 42, 27), Color("#98ad7b"))
	draw_rect(Rect2(337, 89, 11, 12), Color("#f0d7a4"))


func _draw_shelf() -> void:
	draw_rect(Rect2(61, 321, 131, 151), Color("#402d29"))
	draw_rect(Rect2(69, 329, 115, 135), Color("#795144"))
	for row in range(3):
		draw_rect(Rect2(82, 345 + row * 33, 87, 13), Color("#a87860"))
		draw_rect(Rect2(87, 342 + row * 33, 15, 3), Color("#d6b38d"))
	draw_rect(Rect2(54, 472, 145, 12), Color("#352923"))


func _draw_fireplace() -> void:
	draw_rect(Rect2(749, 289, 128, 178), Color("#4b3530"))
	draw_rect(Rect2(762, 304, 102, 150), Color("#765145"))
	draw_rect(Rect2(772, 314, 82, 116), Color("#352f31"))
	draw_rect(Rect2(739, 453, 148, 18), Color("#684735"))
	var flame_left := 16.0 + 5.0 * sin(elapsed * 8.0)
	var flame_center := 29.0 + 7.0 * sin(elapsed * 6.7 + 1.1)
	var flame_right := 17.0 + 5.0 * sin(elapsed * 7.4 + 2.0)
	draw_rect(Rect2(779, 433.0 - flame_left, 19, flame_left), Color("#dc713f"))
	draw_rect(Rect2(784, 430.0 - flame_left, 8, 8), Color("#f2a64d"))
	draw_rect(Rect2(798, 433.0 - flame_center, 25, flame_center), Color("#e88c3e"))
	draw_rect(Rect2(804, 430.0 - flame_center, 13, flame_center - 4.0), Color("#f1b34f"))
	draw_rect(Rect2(808, 427.0 - flame_center * 0.62, 7, flame_center * 0.62), Color("#ffe28a"))
	draw_rect(Rect2(821, 433.0 - flame_right, 18, flame_right), Color("#d9533f"))
	draw_rect(Rect2(825, 430.0 - flame_right, 8, 8), Color("#f0a04b"))
	for ember in range(5):
		var ember_x := 786.0 + fposmod(float(ember * 23) + elapsed * (10.0 + ember), 66.0)
		var ember_y := 420.0 - fposmod(elapsed * (14.0 + ember * 2.0) + ember * 17.0, 40.0)
		draw_rect(Rect2(ember_x, ember_y, 3, 3), Color("#ffd978", 0.7))


func _draw_table() -> void:
	draw_rect(Rect2(303, 272, 355, 174), Color("#4c342b"))
	draw_rect(Rect2(313, 262, 335, 166), Color("#99623f"))
	draw_rect(Rect2(323, 272, 315, 145), Color("#a96e48"))
	draw_rect(Rect2(286, 418, 370, 28), Color("#714a35"))
	draw_rect(Rect2(307, 443, 23, 58), Color("#573b30"))
	draw_rect(Rect2(616, 443, 23, 58), Color("#573b30"))
	_draw_food(Vector2(351, 298), Color("#e0c779"))
	_draw_food(Vector2(419, 291), Color("#c9764b"))
	_draw_food(Vector2(488, 302), Color("#e7d8ac"))
	_draw_food(Vector2(559, 292), Color("#b44948"))
	_draw_food(Vector2(594, 316), Color("#73a2a3"))
	draw_rect(Rect2(366, 324, 58, 7), Color("#e8d6a5"))
	draw_rect(Rect2(495, 331, 45, 7), Color("#d8c88f"))


func _draw_food(position: Vector2, color: Color) -> void:
	draw_rect(Rect2(position.x, position.y, 35, 18), color)
	draw_rect(Rect2(position.x + 5, position.y - 5, 23, 5), color.lightened(0.13))
	draw_rect(Rect2(position.x + 13, position.y + 6, 5, 5), Color("#fff1c1"))


func _draw_tree() -> void:
	draw_rect(Rect2(824, 409, 18, 88), Color("#67462f"))
	draw_rect(Rect2(793, 333, 81, 92), Color("#28543a"))
	draw_rect(Rect2(801, 279, 65, 81), Color("#347149"))
	draw_rect(Rect2(810, 229, 47, 72), Color("#438456"))
	draw_rect(Rect2(828, 207, 13, 27), Color("#f0cf75"))
	draw_rect(Rect2(828, 203, 5, 5), Color("#fff0ad"))
	_draw_tree_garland(816, 262, 51)
	_draw_tree_garland(806, 314, 69)
	_draw_tree_garland(796, 365, 84)
	var ornaments := [
		[817, 287, "#dd5963"], [844, 305, "#e5bf61"], [828, 343, "#73a9c5"],
		[853, 371, "#dc5c59"], [812, 383, "#e7c96a"], [848, 255, "#d85453"],
		[830, 323, "#e5bf61"], [808, 348, "#d9535b"], [862, 393, "#81b2cb"],
		[839, 389, "#d95850"], [820, 268, "#79b5a0"], [858, 338, "#e9c46f"]
	]
	for index in range(ornaments.size()):
		var ornament: Array = ornaments[index]
		var glows := 0.72 + 0.28 * sin(elapsed * 3.2 + float(index) * 1.7)
		var ornament_color := Color(ornament[2]).lightened(glows * 0.17)
		draw_rect(Rect2(ornament[0], ornament[1], 8, 8), ornament_color.darkened(0.16))
		draw_rect(Rect2(ornament[0] + 2, ornament[1] + 1, 4, 5), ornament_color)
		draw_rect(Rect2(ornament[0] + 3, ornament[1] + 2, 2, 2), ornament_color.lightened(0.4))


func _draw_tree_garland(x: int, y: int, width: int) -> void:
	for i in range(0, width, 14):
		draw_rect(Rect2(x + i, y + (i % 28) / 3, 5, 4), Color("#edcf81"))


func _draw_garland() -> void:
	for x in range(16, 949, 18):
		var y := 18 + int(sin(float(x) / 68.0 + elapsed * 1.3) * 11.0)
		draw_rect(Rect2(x, y, 8, 5), Color("#d6a76c"))
		var bulb_color: Color
		match int(x / 18) % 4:
			0: bulb_color = Color("#e96a61")
			1: bulb_color = Color("#e6cf6d")
			2: bulb_color = Color("#77b58a")
			_: bulb_color = Color("#84b2cc")
		var pulse := 0.62 + 0.38 * sin(elapsed * 4.0 + float(x) * 0.08)
		draw_rect(Rect2(x + 2, y + 5, 5, 7), bulb_color.darkened(1.0 - pulse))
		draw_rect(Rect2(x + 1, y + 3, 7, 2), bulb_color.lightened(0.3 + pulse * 0.35))


func _draw_room_lights() -> void:
	draw_rect(Rect2(424, 0, 111, 8), Color("#352e2b"))
	draw_rect(Rect2(453, 7, 54, 8), Color("#9b845c"))
	draw_rect(Rect2(459, 15, 42, 12), Color("#f3d996"))
	draw_rect(Rect2(466, 27, 28, 4), Color("#fff0bd"))
	for i in range(5):
		var pulse := 0.7 + 0.3 * sin(elapsed * 5.3 + i * 1.8)
		var glow := Color("#fff6d3").lerp(Color("#f4b65b"), 1.0 - pulse)
		draw_rect(Rect2(462 + i * 7, 27, 3, 4), glow.darkened(0.1))
		draw_rect(Rect2(463 + i * 7, 27, 1, 2), Color("#fffde8"))


func _draw_character(character_name: String, position: Vector2, data: Dictionary, animation_phase: float) -> void:
	var pixel := 2.0
	var x := roundf(position.x / pixel) * pixel
	var y := roundf(position.y / pixel) * pixel
	var skin: Color = Color(data["skin"])
	var hair: Color = Color(data["hair"])
	var eyes: Color = Color(data["eyes"])
	var top: Color = Color(data["top"])
	var bottom: Color = Color(data["bottom"])
	var accent: Color = Color(data["accent"])
	var style: String = data["style"]
	var is_player := character_name == "Артём"
	var moving := is_player and player_is_moving
	var step := sin(elapsed * 13.0) if moving else 0.0
	var breathing := sin(elapsed * 2.4 + animation_phase) * 1.3
	var blink := fposmod(elapsed + animation_phase * 1.7, 4.1) > 3.91
	var bob := absf(step) * 2.0 if moving else breathing
	var head_y := y - bob
	var dark_hair := hair.darkened(0.32)
	var hair_light := hair.lightened(0.19)
	var shadow := Color("#273038")
	var outline := Color("#302a2b")
	var leg_swing := step * 5.0
	var arm_swing := step * 3.2
	var is_small := character_name == "Лиля"
	var body_scale := 0.88 if is_small else 1.0
	var torso_width := 28.0 * body_scale
	draw_rect(Rect2(x - 18, y + 101, 38, 8), Color(0.06, 0.08, 0.09, 0.38))

	# Back hair silhouette, shaped differently for each hairstyle.
	match style:
		"long_wavy":
			draw_rect(Rect2(x - 15, head_y + 17, 34, 39), dark_hair)
			draw_rect(Rect2(x - 19, head_y + 28, 7, 28), hair)
			draw_rect(Rect2(x + 15, head_y + 24, 8, 32), hair)
			draw_rect(Rect2(x - 17, head_y + 51, 7, 8), hair_light)
			draw_rect(Rect2(x + 16, head_y + 49, 7, 9), dark_hair)
		"glasses":
			draw_rect(Rect2(x - 15, head_y + 15, 34, 38), dark_hair)
			draw_rect(Rect2(x - 19, head_y + 27, 7, 25), hair)
			draw_rect(Rect2(x + 15, head_y + 27, 7, 25), hair)
		"straight":
			draw_rect(Rect2(x - 15, head_y + 13, 34, 45), dark_hair)
			draw_rect(Rect2(x - 19, head_y + 29, 7, 28), hair)
			draw_rect(Rect2(x + 15, head_y + 25, 7, 31), hair)
		"bob":
			draw_rect(Rect2(x - 16, head_y + 16, 36, 34), dark_hair)
			draw_rect(Rect2(x - 19, head_y + 29, 7, 20), hair)
			draw_rect(Rect2(x + 16, head_y + 28, 7, 22), hair)
		"shoulder_wavy":
			draw_rect(Rect2(x - 15, head_y + 16, 34, 43), dark_hair)
			draw_rect(Rect2(x - 19, head_y + 26, 7, 31), hair)
			draw_rect(Rect2(x + 15, head_y + 25, 8, 32), hair)
			draw_rect(Rect2(x - 18, head_y + 51, 8, 8), hair_light)
			draw_rect(Rect2(x + 15, head_y + 50, 8, 9), dark_hair)
		_:
			draw_rect(Rect2(x - 14, head_y + 16, 32, 29), dark_hair)

	# Neck, ears and pixel-shaded face.
	draw_rect(Rect2(x - 5, head_y + 43, 13, 11), skin.darkened(0.08))
	draw_rect(Rect2(x - 18, head_y + 28, 5, 10), skin.darkened(0.08))
	draw_rect(Rect2(x + 16, head_y + 28, 5, 10), skin.darkened(0.08))
	draw_rect(Rect2(x - 15, head_y + 20, 34, 31), skin.darkened(0.22))
	draw_rect(Rect2(x - 13, head_y + 18, 30, 31), skin)
	draw_rect(Rect2(x - 11, head_y + 20, 6, 4), skin.lightened(0.12))
	draw_rect(Rect2(x - 13, head_y + 39, 5, 5), skin.darkened(0.1))
	draw_rect(Rect2(x + 10, head_y + 40, 5, 4), skin.darkened(0.12))
	draw_rect(Rect2(x - 11, head_y + 44, 20, 3), skin.darkened(0.09))

	# Hair cap, fringe, highlights and strands.
	draw_rect(Rect2(x - 16, head_y + 14, 36, 12), dark_hair)
	draw_rect(Rect2(x - 13, head_y + 11, 30, 8), hair)
	draw_rect(Rect2(x - 9, head_y + 9, 22, 5), hair)
	draw_rect(Rect2(x - 9, head_y + 13, 14, 3), hair_light)
	draw_rect(Rect2(x - 16, head_y + 20, 7, 10), hair)
	draw_rect(Rect2(x + 13, head_y + 19, 7, 10), hair.darkened(0.08))
	if style in ["fringe", "wavy", "bob", "shoulder_wavy"]:
		draw_rect(Rect2(x - 11, head_y + 19, 10, 9), hair)
		draw_rect(Rect2(x - 3, head_y + 21, 8, 7), dark_hair)
		draw_rect(Rect2(x + 4, head_y + 18, 8, 8), hair)
		draw_rect(Rect2(x + 8, head_y + 20, 5, 8), hair_light)
		if style == "shoulder_wavy":
			draw_rect(Rect2(x - 18, head_y + 55, 6, 5), hair_light)
			draw_rect(Rect2(x + 15, head_y + 54, 7, 6), hair_light)
			draw_rect(Rect2(x - 14, head_y + 34, 3, 10), hair_light)
			draw_rect(Rect2(x + 13, head_y + 38, 3, 9), dark_hair)
	elif style == "long_wavy":
		draw_rect(Rect2(x - 12, head_y + 19, 12, 6), hair)
		draw_rect(Rect2(x - 4, head_y + 22, 12, 6), dark_hair)
		draw_rect(Rect2(x + 4, head_y + 18, 11, 6), hair)
		draw_rect(Rect2(x + 9, head_y + 22, 6, 7), hair_light)
	else:
		draw_rect(Rect2(x - 11, head_y + 18, 12, 7), hair)
		draw_rect(Rect2(x - 1, head_y + 21, 9, 7), dark_hair)
		draw_rect(Rect2(x + 5, head_y + 18, 9, 6), hair)
		draw_rect(Rect2(x + 10, head_y + 21, 5, 7), hair_light)
	if style in ["long_wavy", "glasses"]:
		for strand in range(3):
			var strand_x := x - 15 + strand * 12
			draw_rect(Rect2(strand_x, head_y + 32 + (strand % 2) * 7, 3, 9), hair_light if strand == 1 else hair)

	# Brows, large expressive eyes, pupils, catchlights and nose.
	var eye_y := head_y + 32
	draw_rect(Rect2(x - 10, eye_y - 4, 8, 3), dark_hair)
	draw_rect(Rect2(x + 4, eye_y - 4, 8, 3), dark_hair)
	if blink:
		draw_rect(Rect2(x - 9, eye_y + 2, 8, 2), dark_hair)
		draw_rect(Rect2(x + 5, eye_y + 2, 8, 2), dark_hair)
	else:
		draw_rect(Rect2(x - 10, eye_y, 9, 10), Color("#fff0d9"))
		draw_rect(Rect2(x + 4, eye_y, 9, 10), Color("#fff0d9"))
		draw_rect(Rect2(x - 7, eye_y + 2, 5, 7), eyes)
		draw_rect(Rect2(x + 6, eye_y + 2, 5, 7), eyes)
		draw_rect(Rect2(x - 6, eye_y + 3, 3, 5), eyes.darkened(0.27))
		draw_rect(Rect2(x + 7, eye_y + 3, 3, 5), eyes.darkened(0.27))
		draw_rect(Rect2(x - 6, eye_y + 2, 2, 2), Color.WHITE)
		draw_rect(Rect2(x + 7, eye_y + 2, 2, 2), Color.WHITE)
	draw_rect(Rect2(x + 1, eye_y + 9, 3, 3), skin.darkened(0.18))
	draw_rect(Rect2(x - 4, head_y + 45, 10, 2), Color("#a85f59"))
	draw_rect(Rect2(x - 4, head_y + 47, 7, 2), Color("#d28a7c"))

	if style == "glasses":
		draw_rect(Rect2(x - 12, eye_y - 2, 13, 14), Color("#413a36"), false, 2.0)
		draw_rect(Rect2(x + 2, eye_y - 2, 13, 14), Color("#413a36"), false, 2.0)
		draw_rect(Rect2(x - 10, eye_y, 9, 10), Color(0.61, 0.8, 0.83, 0.2))
		draw_rect(Rect2(x + 4, eye_y, 9, 10), Color(0.61, 0.8, 0.83, 0.2))
		draw_rect(Rect2(x + 1, eye_y + 3, 2, 2), Color("#413a36"))
		draw_rect(Rect2(x - 9, eye_y, 4, 1), Color("#eff8f4"))

	# Clothes silhouette and shaded folds.
	var torso_y := head_y + 55
	draw_rect(Rect2(x - torso_width / 2.0 - 2, torso_y + 4, torso_width + 4, 29), shadow)
	draw_rect(Rect2(x - torso_width / 2.0, torso_y, torso_width, 31), top.darkened(0.23))
	draw_rect(Rect2(x - torso_width / 2.0 + 4, torso_y, torso_width - 8, 28), top)
	draw_rect(Rect2(x - torso_width / 2.0 + 5, torso_y + 3, 4, 20), top.lightened(0.12))
	draw_rect(Rect2(x + torso_width / 2.0 - 8, torso_y + 5, 3, 21), top.darkened(0.17))
	draw_rect(Rect2(x - torso_width / 2.0 + 3, torso_y + 26, torso_width - 6, 5), top.darkened(0.16))

	# Neckline and character-specific jacket/shirt details.
	if character_name == "Аня":
		draw_rect(Rect2(x - 10, torso_y, 9, 28), Color("#f5f0e2"))
		draw_rect(Rect2(x + 2, torso_y, 9, 28), Color("#f5f0e2"))
		draw_rect(Rect2(x - 3, torso_y + 1, 6, 27), accent)
		draw_rect(Rect2(x - 1, torso_y + 4, 2, 2), Color("#e8d9ad"))
		draw_rect(Rect2(x - 1, torso_y + 11, 2, 2), Color("#e8d9ad"))
	elif character_name == "Артём":
		draw_rect(Rect2(x - 6, torso_y + 1, 12, 8), accent.darkened(0.12))
		draw_rect(Rect2(x - 4, torso_y + 2, 8, 7), top.darkened(0.36))
		draw_rect(Rect2(x - 1, torso_y + 10, 2, 12), accent.darkened(0.08))
		draw_rect(Rect2(x + 1, torso_y + 14, 2, 2), Color("#d4c7a6"))
	elif character_name == "Таня":
		draw_rect(Rect2(x - 13, torso_y + 1, 11, 28), accent)
		draw_rect(Rect2(x + 3, torso_y + 1, 11, 28), accent)
		draw_rect(Rect2(x - 4, torso_y + 2, 8, 28), Color("#343035"))
		draw_rect(Rect2(x - 12, torso_y + 4, 5, 2), Color("#bd9865"))
	elif character_name == "Феруза":
		draw_rect(Rect2(x - 9, torso_y + 2, 8, 27), accent.lightened(0.1))
		draw_rect(Rect2(x + 2, torso_y + 2, 8, 27), accent.lightened(0.1))
		draw_rect(Rect2(x - 1, torso_y + 7, 3, 3), Color("#d4c9b0"))
		draw_rect(Rect2(x - 1, torso_y + 14, 3, 3), Color("#d4c9b0"))
	elif character_name == "Алина":
		draw_rect(Rect2(x - 6, torso_y + 1, 12, 8), Color("#e1c4a8"))
		draw_rect(Rect2(x - 2, torso_y + 8, 4, 15), accent)
		draw_rect(Rect2(x - 1, torso_y + 13, 2, 2), Color("#e5c27b"))
	elif character_name == "Лиля":
		draw_rect(Rect2(x - 7, torso_y - 3, 14, 7), Color("#181a20"))
		draw_rect(Rect2(x - 1, torso_y + 5, 2, 16), Color("#3d3d45"))

	# Arms swing while walking; sleeves, hands and cuffs are separately shaded.
	var arm_y := torso_y + 5
	var left_arm_x := x - torso_width / 2.0 - 7 + arm_swing
	var right_arm_x := x + torso_width / 2.0 + 1 - arm_swing
	draw_rect(Rect2(left_arm_x, arm_y, 7, 20), top.darkened(0.2))
	draw_rect(Rect2(left_arm_x + 1, arm_y + 3, 4, 12), top)
	draw_rect(Rect2(left_arm_x, arm_y + 15, 7, 4), accent.darkened(0.08))
	draw_rect(Rect2(left_arm_x + 1, arm_y + 19, 5, 7), skin)
	draw_rect(Rect2(right_arm_x, arm_y, 7, 20), top.darkened(0.2))
	draw_rect(Rect2(right_arm_x + 2, arm_y + 3, 4, 12), top.lightened(0.05))
	draw_rect(Rect2(right_arm_x, arm_y + 15, 7, 4), accent.darkened(0.08))
	draw_rect(Rect2(right_arm_x + 1, arm_y + 19, 5, 7), skin)
	draw_rect(Rect2(left_arm_x + 2, arm_y + 20, 2, 3), skin.lightened(0.15))
	draw_rect(Rect2(right_arm_x + 2, arm_y + 20, 2, 3), skin.lightened(0.15))

	# Separated trouser legs animate with a clear alternating walk cycle.
	var leg_y := torso_y + 30
	var leg_color := bottom
	draw_rect(Rect2(x - 12 - leg_swing, leg_y, 11, 20), leg_color.darkened(0.18))
	draw_rect(Rect2(x - 10 - leg_swing, leg_y + 2, 7, 14), leg_color)
	draw_rect(Rect2(x + 2 + leg_swing, leg_y, 11, 20), leg_color.darkened(0.12))
	draw_rect(Rect2(x + 4 + leg_swing, leg_y + 2, 7, 14), leg_color)
	draw_rect(Rect2(x - 13 - leg_swing, leg_y + 17, 14, 5), Color("#282b32"))
	draw_rect(Rect2(x + 1 + leg_swing, leg_y + 17, 15, 5), Color("#282b32"))
	draw_rect(Rect2(x - 12 - leg_swing, leg_y + 17, 8, 2), Color("#686165"))
	draw_rect(Rect2(x + 2 + leg_swing, leg_y + 17, 8, 2), Color("#686165"))

	# Tiny highlights create a stronger pixel-art read at the game's native resolution.
	draw_rect(Rect2(x - 13, head_y + 23, 3, 3), skin.lightened(0.24))
	draw_rect(Rect2(x + 12, head_y + 36, 3, 3), skin.darkened(0.08))
	draw_rect(Rect2(x - 11, torso_y + 8, 2, 4), top.lightened(0.22))
	draw_rect(Rect2(x + 8, torso_y + 20, 2, 3), top.darkened(0.25))


func _draw_intro_overlay() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.055, 0.08, 0.61))
	draw_rect(Rect2(104, 120, 752, 292), Color("#1b2330"))
	draw_rect(Rect2(108, 124, 744, 284), Color("#d2b778"), false, 4.0)
	_draw_centered_text("ШЕСТЬ ИСКР ДО ПОЛУНОЧИ", 193, 26, Color("#f1cf82"))
	_draw_centered_text("Артём", 235, 20, Color("#a9cae6"))
	_draw_wrapped_text(_visible_dialogue(), Rect2(158, 258, 644, 105), 19, Color("#f6f0dd"), 9)
	_draw_centered_text("НАЖМИ ENTER, ЧТОБЫ НАЧАТЬ", 381, 15, Color("#f1cf82"))


func _draw_darkness() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.015, 0.02, 0.035, 0.9))
	var random := RandomNumberGenerator.new()
	random.seed = 913
	for i in range(46):
		var x := random.randf_range(24.0, 936.0)
		var y := random.randf_range(18.0, 500.0)
		var size := random.randi_range(2, 7)
		var twinkle := 0.55 + 0.45 * sin(elapsed * 4.0 + i)
		draw_rect(Rect2(x, y, size, size), Color(0.24, 0.08, 0.18, twinkle))
		draw_rect(Rect2(x + size / 3.0, y + size / 3.0, 2, 2), Color(0.58, 0.19, 0.31, twinkle))
		if i % 4 == 0:
			draw_rect(Rect2(x - size, y + size / 2.0, size * 3, 2), Color(0.38, 0.34, 0.42, twinkle * 0.6))
	for gust in range(9):
		var gust_y := fposmod(float(gust * 73) + elapsed * 145.0, 540.0)
		var gust_x := fposmod(float(gust * 139) - elapsed * 220.0, 1120.0) - 80.0
		draw_rect(Rect2(gust_x, gust_y, 58, 3), Color(0.68, 0.72, 0.79, 0.16))
		draw_rect(Rect2(gust_x + 19, gust_y + 5, 33, 2), Color(0.68, 0.72, 0.79, 0.09))
	draw_rect(Rect2(178, 116, 604, 300), Color("#12131b"))
	draw_rect(Rect2(182, 120, 596, 292), Color("#d0b77a"), false, 3.0)
	_draw_centered_text("ГОСПОЖА ДУРМАН", 168, 29, Color("#d9c181"))
	_draw_wrapped_text(_visible_dialogue(), Rect2(224, 214, 512, 132), 22, Color("#f4eee0"), 9)
	_draw_centered_text("НАЖМИ ENTER", 380, 15, Color("#dfc778"))


func _draw_green_flash() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.17, 0.94, 0.45, scene_flash))
	draw_rect(Rect2(150, 100, 660, 320), Color(0.03, 0.16, 0.12, 0.88))
	draw_rect(Rect2(154, 104, 652, 312), Color("#b1db8a"), false, 3.0)
	_draw_centered_text("РАЗБРОСАНЫ ПО МИРАМ", 179, 25, Color("#d9f6a8"))
	_draw_wrapped_text(_visible_dialogue(), Rect2(240, 232, 480, 86), 21, Color("#f4f5dc"), 10)
	_draw_centered_text("НАЖМИ ENTER", 370, 15, Color("#d9f6a8"))


func _draw_artem_world() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#222b3c"))
	for y in range(0, 540, 24):
		for x in range(0, 960, 24):
			draw_rect(Rect2(x, y, 24, 24), Color("#273549") if (x + y) % 48 == 0 else Color("#222f42"))
	draw_rect(Rect2(0, 194, 960, 154), Color("#71808a"))
	draw_rect(Rect2(0, 207, 960, 130), Color("#9ba7a1"))
	for x in range(0, 960, 72):
		draw_rect(Rect2(x, 193, 5, 155), Color("#66747e"))
	draw_rect(Rect2(440, 0, 80, 194), Color("#293244"))
	draw_rect(Rect2(400, 74, 160, 12), Color("#c7aa72"))
	_draw_centered_text("ГОРОД НЕДОСКАЗАННЫХ ВЕЩЕЙ", 97, 23, Color("#f0d18a"))
	_draw_centered_text("Здесь начинается испытание Артёма", 415, 19, Color("#e8e4d7"))


func _draw_dialogue_box() -> void:
	if phase == "intro":
		return
	draw_rect(Rect2(22, 454, 916, 72), Color("#171e2b"))
	draw_rect(Rect2(25, 457, 910, 66), Color("#bca66e"), false, 2.0)
	var speaker := dialogue_speaker
	if phase == "room" and dialogue_speaker.is_empty():
		speaker = "АРТЁМ · %d / 5 ДРУЗЕЙ" % talked_to.size()
	elif phase == "room":
		speaker = speaker.to_upper()
	draw_string(ThemeDB.fallback_font, Vector2(43, 480), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f1cf82"))
	_draw_wrapped_text(_visible_dialogue(), Rect2(43, 487, 865, 30), 15, Color("#f7f1e4"), 7)
	if phase == "room":
		var nearest := _nearest_character_name()
		if not nearest.is_empty() and not talked_to.has(nearest):
			draw_rect(Rect2(754, 24, 177, 32), Color("#202a35"))
			draw_string(ThemeDB.fallback_font, Vector2(766, 45), "E  ПОГОВОРИТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f0d08a"))
		if talked_to.size() == CHARACTER_ORDER.size():
			draw_rect(Rect2(718, 64, 213, 32), Color("#202a35"))
			draw_string(ThemeDB.fallback_font, Vector2(730, 85), "ENTER  ПРОДОЛЖИТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#f0d08a"))


func _nearest_character_name() -> String:
	var nearest_name := ""
	var nearest_distance := INTERACTION_DISTANCE
	for character_name: String in CHARACTER_ORDER:
		var distance: float = player_position.distance_to(CHARACTERS[character_name]["position"])
		if distance < nearest_distance:
			nearest_name = character_name
			nearest_distance = distance
	return nearest_name


func _draw_centered_text(text: String, baseline: float, size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2((VIEW_SIZE.x - text_width) / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_wrapped_text(text: String, bounds: Rect2, size: int, color: Color, max_lines: int) -> void:
	var font := ThemeDB.fallback_font
	var words := text.split(" ")
	var lines: Array[String] = []
	var line := ""
	for word: String in words:
		var candidate := word if line.is_empty() else line + " " + word
		if font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > bounds.size.x and not line.is_empty():
			lines.append(line)
			line = word
		else:
			line = candidate
	if not line.is_empty():
		lines.append(line)
	var line_height := size + 7
	var start_y := bounds.position.y + maxf(0.0, (bounds.size.y - minf(lines.size(), max_lines) * line_height) / 2.0) + size
	for i in range(mini(lines.size(), max_lines)):
		draw_string(font, Vector2(bounds.position.x, start_y + i * line_height), lines[i], HORIZONTAL_ALIGNMENT_LEFT, bounds.size.x, size, color)
