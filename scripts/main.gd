extends Node2D

const VIEW_SIZE := Vector2(960, 540)
const PLAYER_SPEED := 180.0
const INTERACTION_DISTANCE := 88.0
const CHARACTERS := {
	"Аня": {
		"position": Vector2(698, 256),
		"skin": "#f0c7a3",
		"hair": "#a77b50",
		"eyes": "#5d402d",
		"top": "#f4f0df",
		"bottom": "#3e6a96",
		"accent": "#4f78a3",
		"style": "wavy",
		"line": "Ну же! Давайте уже чем-нибудь займемся! Праздник же го тусить! Надо чето делать!"
	},
	"Феруза": {
		"position": Vector2(282, 274),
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
		"position": Vector2(766, 351),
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
		"position": Vector2(454, 343),
		"skin": "#eac9ad",
		"hair": "#d2c7a7",
		"eyes": "#777ea5",
		"top": "#24252b",
		"bottom": "#7394a8",
		"accent": "#9fb5c1",
		"style": "straight",
		"line": "Как хорошо что сегодня нет работы и я смогла спокойно прийти, чтобы посидеть с вами, а то задолбала уже эта работа"
	},
	"Алина": {
		"position": Vector2(322, 360),
		"skin": "#e7c3a7",
		"hair": "#c2b6a7",
		"eyes": "#6e5143",
		"top": "#7d2f3f",
		"bottom": "#55313a",
		"accent": "#a74a58",
		"style": "bob",
		"line": "Смотрите как я украсила дом! Надеюсь вам нравится, как хорошо что вы пришли"
	}
}

const CHARACTER_ORDER := ["Аня", "Феруза", "Таня", "Лиля", "Алина"]

var player_position := Vector2(510, 318)
var talked_to: Array[String] = []
var phase := "intro"
var dialogue_speaker := "Артём"
var dialogue_text := "Ухты... я серьезно нашел в себе капельку энергии прийти сегодня, я давно не видел своих друзей, здорово что мы все собрались, настроение у меня конечно как обычно мрачное... подойду и спрошу у друзей как они."
var interaction_hint := ""
var scene_flash := 0.0
var elapsed := 0.0


func _ready() -> void:
	_setup_input()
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
		if direction != Vector2.ZERO:
			player_position += direction.normalized() * PLAYER_SPEED * delta
			player_position.x = clampf(player_position.x, 70.0, 890.0)
			player_position.y = clampf(player_position.y, 210.0, 475.0)
	if scene_flash > 0.0:
		scene_flash = maxf(0.0, scene_flash - delta * 0.65)
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match phase:
		"intro":
			if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE:
				phase = "room"
				dialogue_speaker = ""
				dialogue_text = "Подойди к друзьям и нажми E, чтобы поговорить."
		"room":
			if event.keycode == KEY_E:
				_talk_to_nearest()
			elif (event.keycode == KEY_ENTER or event.keycode == KEY_SPACE) and talked_to.size() == CHARACTER_ORDER.size():
				phase = "darkness"
				dialogue_speaker = "Госпожа Дурман"
				dialogue_text = "Вы больше никогда не увидите друг друга. Вы навсегда останетесь одни, а ваш Новый год будет испорчен!"
				scene_flash = 0.0
		"darkness":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "green_flash"
				scene_flash = 1.0
				dialogue_speaker = ""
				dialogue_text = "Зелёная вспышка — и друзья исчезают в разных мирах."
		"green_flash":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "artem_world"
				scene_flash = 0.0
				dialogue_speaker = "Артём · Город недосказанных вещей"
				dialogue_text = "Заснеженный город хранит ответы за шутками, намёками и недосказанными словами."
		"artem_world":
			if event.keycode == KEY_ENTER or event.keycode == KEY_SPACE:
				phase = "room"
				talked_to.clear()
				player_position = Vector2(510, 318)
				dialogue_speaker = ""
				dialogue_text = "Это начало приключения. Скоро здесь появится мир Артёма."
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
		dialogue_speaker = ""
		dialogue_text = "Подойди ближе к другу, чтобы поговорить."
		return
	dialogue_speaker = nearest_name
	dialogue_text = CHARACTERS[nearest_name]["line"]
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
	for entry: Dictionary in draw_order:
		var character_name: String = entry["name"]
		var position: Vector2 = entry["position"]
		var character_data: Dictionary = {
			"skin": "#c89b78", "hair": "#3a281f", "eyes": "#68a9d6",
			"top": "#777b80", "bottom": "#374250", "accent": "#aeb4b8",
			"style": "fringe"
		}
		if character_name != "Артём":
			character_data = CHARACTERS[character_name]
		_draw_character(character_name, position, character_data)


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
	draw_rect(Rect2(0, 207, 960, 333), Color("#697f56"))
	for y in range(210, 540, 24):
		for x in range(0, 960, 24):
			var alternate := (int(x / 24) + int(y / 24)) % 2 == 0
			var tile_color := Color("#72875c") if alternate else Color("#667b52")
			draw_rect(Rect2(x, y, 24, 24), tile_color)
			draw_rect(Rect2(x + 4, y + 6, 3, 2), Color("#879667"))
			draw_rect(Rect2(x + 17, y + 17, 4, 2), Color("#586f4a"))
	draw_rect(Rect2(0, 526, 960, 14), Color("#2c4542"))
	draw_rect(Rect2(0, 526, 960, 4), Color("#93654b"))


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
	draw_rect(Rect2(780, 414, 18, 19), Color("#dc713f"))
	draw_rect(Rect2(798, 402, 25, 31), Color("#f1b34f"))
	draw_rect(Rect2(821, 414, 18, 19), Color("#d9533f"))
	draw_rect(Rect2(803, 411, 14, 17), Color("#ffe28a"))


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
		[853, 371, "#dc5c59"], [812, 383, "#e7c96a"], [848, 255, "#d85453"]
	]
	for ornament: Array in ornaments:
		draw_rect(Rect2(ornament[0], ornament[1], 9, 9), Color(ornament[2]))


func _draw_tree_garland(x: int, y: int, width: int) -> void:
	for i in range(0, width, 14):
		draw_rect(Rect2(x + i, y + (i % 28) / 3, 5, 4), Color("#edcf81"))


func _draw_garland() -> void:
	for x in range(16, 949, 18):
		var y := 18 + int(sin(float(x) / 68.0) * 11.0)
		draw_rect(Rect2(x, y, 8, 5), Color("#d6a76c"))
		var bulb_color: Color
		match int(x / 18) % 4:
			0: bulb_color = Color("#e96a61")
			1: bulb_color = Color("#e6cf6d")
			2: bulb_color = Color("#77b58a")
			_: bulb_color = Color("#84b2cc")
		draw_rect(Rect2(x + 2, y + 5, 5, 7), bulb_color)
		draw_rect(Rect2(x + 1, y + 3, 7, 2), bulb_color.lightened(0.3))


func _draw_room_lights() -> void:
	draw_rect(Rect2(424, 0, 111, 8), Color("#352e2b"))
	draw_rect(Rect2(453, 7, 54, 8), Color("#9b845c"))
	draw_rect(Rect2(459, 15, 42, 12), Color("#f3d996"))
	draw_rect(Rect2(466, 27, 28, 4), Color("#fff0bd"))
	for i in range(5):
		var flicker := 0 if int(elapsed * 4.0) % 5 == i else 1
		draw_rect(Rect2(462 + i * 7, 27, 3, 3 + flicker), Color("#fff6d3"))


func _draw_character(character_name: String, position: Vector2, data: Dictionary) -> void:
	var x := roundf(position.x / 3.0) * 3.0
	var y := roundf(position.y / 3.0) * 3.0
	var skin: Color = Color(data["skin"])
	var hair: Color = Color(data["hair"])
	var eyes: Color = Color(data["eyes"])
	var top: Color = Color(data["top"])
	var bottom: Color = Color(data["bottom"])
	var accent: Color = Color(data["accent"])
	var style: String = data["style"]
	var unit := 3.0
	var height := 55.0 if character_name == "Лиля" else 61.0

	draw_rect(Rect2(x - 15, y + height - 2, 33, 7), Color(0.09, 0.12, 0.12, 0.48))

	if style in ["long_wavy", "glasses"]:
		draw_rect(Rect2(x - 9, y + 8, 27, 30), hair)
		draw_rect(Rect2(x - 12, y + 18, 6, 20), hair)
		draw_rect(Rect2(x + 15, y + 17, 6, 21), hair.lightened(0.08))
	elif style == "straight":
		draw_rect(Rect2(x - 9, y + 5, 27, 37), hair)
		draw_rect(Rect2(x - 12, y + 20, 6, 19), hair)
		draw_rect(Rect2(x + 15, y + 18, 6, 20), hair.lightened(0.06))
	elif style == "bob":
		draw_rect(Rect2(x - 9, y + 7, 27, 26), hair)
		draw_rect(Rect2(x - 12, y + 17, 6, 15), hair)
		draw_rect(Rect2(x + 15, y + 17, 6, 16), hair.lightened(0.05))

	draw_rect(Rect2(x - 9, y + 10, 27, 24), hair)
	draw_rect(Rect2(x - 6, y + 16, 21, 21), skin)
	draw_rect(Rect2(x - 12, y + 22, 6, 9), skin)
	draw_rect(Rect2(x + 15, y + 22, 6, 9), skin)
	draw_rect(Rect2(x - 9, y + 8, 27, 9), hair)

	if style in ["fringe", "wavy", "bob"]:
		draw_rect(Rect2(x - 6, y + 14, 12, 6), hair)
		draw_rect(Rect2(x + 3, y + 17, 6, 5), hair.lightened(0.06))
	elif style == "long_wavy":
		draw_rect(Rect2(x - 6, y + 14, 18, 5), hair)
		draw_rect(Rect2(x + 6, y + 17, 6, 6), hair.lightened(0.05))

	var eye_size := 4.0 if character_name == "Лиля" else 3.0
	draw_rect(Rect2(x - 3, y + 24, eye_size, eye_size), Color("#fff5e3"))
	draw_rect(Rect2(x + 7, y + 24, eye_size, eye_size), Color("#fff5e3"))
	draw_rect(Rect2(x - 1, y + 25, 2, 3), eyes)
	draw_rect(Rect2(x + 9, y + 25, 2, 3), eyes)
	draw_rect(Rect2(x + 1, y + 32, 6, 2), Color("#a85f59"))

	if style == "glasses":
		draw_rect(Rect2(x - 5, y + 22, 9, 8), Color("#b9d1d1"), false, 1.5)
		draw_rect(Rect2(x + 6, y + 22, 9, 8), Color("#b9d1d1"), false, 1.5)
		draw_rect(Rect2(x + 4, y + 25, 3, 2), Color("#2b2928"))

	draw_rect(Rect2(x, y + 35, 9, 6), skin)
	draw_rect(Rect2(x - 12, y + 39, 33, 17), top)
	draw_rect(Rect2(x - 18, y + 42, 7, 13), top.darkened(0.04))
	draw_rect(Rect2(x + 22, y + 42, 7, 13), top.darkened(0.04))
	draw_rect(Rect2(x - 18, y + 53, 7, 5), skin)
	draw_rect(Rect2(x + 22, y + 53, 7, 5), skin)

	if character_name == "Аня":
		draw_rect(Rect2(x - 5, y + 39, 8, 17), accent)
		draw_rect(Rect2(x + 5, y + 39, 8, 17), accent)
		draw_rect(Rect2(x + 2, y + 39, 4, 17), Color("#ded9ca"))
	elif character_name == "Артём":
		draw_rect(Rect2(x - 5, y + 40, 4, 7), accent)
		draw_rect(Rect2(x + 8, y + 40, 4, 7), accent)
	elif character_name == "Таня":
		draw_rect(Rect2(x - 8, y + 39, 9, 17), accent)
		draw_rect(Rect2(x + 7, y + 39, 9, 17), accent)
		draw_rect(Rect2(x + 2, y + 40, 4, 16), Color("#37302d"))

	draw_rect(Rect2(x - 10, y + 55, 11, 11), bottom)
	draw_rect(Rect2(x + 6, y + 55, 11, 11), bottom)
	draw_rect(Rect2(x - 12, y + 64, 13, 5), Color("#292b30"))
	draw_rect(Rect2(x + 5, y + 64, 14, 5), Color("#292b30"))


func _draw_intro_overlay() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.055, 0.08, 0.61))
	draw_rect(Rect2(104, 120, 752, 292), Color("#1b2330"))
	draw_rect(Rect2(108, 124, 744, 284), Color("#d2b778"), false, 4.0)
	_draw_centered_text("ШЕСТЬ ИСКР ДО ПОЛУНОЧИ", 193, 26, Color("#f1cf82"))
	_draw_centered_text("Артём", 235, 20, Color("#a9cae6"))
	_draw_wrapped_text(dialogue_text, Rect2(158, 258, 644, 105), 19, Color("#f6f0dd"), 9)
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
	_draw_wrapped_text(dialogue_text, Rect2(224, 214, 512, 132), 22, Color("#f4eee0"), 9)
	_draw_centered_text("НАЖМИ ENTER", 380, 15, Color("#dfc778"))


func _draw_green_flash() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.17, 0.94, 0.45, scene_flash))
	draw_rect(Rect2(150, 100, 660, 320), Color(0.03, 0.16, 0.12, 0.88))
	draw_rect(Rect2(154, 104, 652, 312), Color("#b1db8a"), false, 3.0)
	_draw_centered_text("РАЗБРОСАНЫ ПО МИРАМ", 179, 25, Color("#d9f6a8"))
	_draw_wrapped_text(dialogue_text, Rect2(240, 232, 480, 86), 21, Color("#f4f5dc"), 10)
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
	_draw_wrapped_text(dialogue_text, Rect2(43, 487, 865, 30), 15, Color("#f7f1e4"), 7)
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
