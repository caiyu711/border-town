extends TileMapLayer
var wood = 0
var stone = 0
var building_mode = false
@onready var label = $"../CanvasLayer/Label"

func _ready():
	if FileAccess.file_exists("user://save.json"):
		load_game()
	else:
		# 原来生成地图的代码全放这里
		for x in range(10):
			for 	y in range(10):
				set_cell(Vector2i(x, y), 2, Vector2i(0, 0))

		var rng = RandomNumberGenerator.new()
		rng.randomize()
		for i in range(8):
			var x = rng.randi_range(0, 9)
			var y = rng.randi_range(0, 9)
			set_cell(Vector2i(x, y), 2, Vector2i(1, 0))
			for j in range(5):
				var jx = rng.randi_range(0, 9)
				var jy = rng.randi_range(0, 9)
				set_cell(Vector2i(jx, jy), 2, Vector2i(2, 0))
			
	update_ui()

func update_ui():
	var mode_text = "\n[建造模式]" if building_mode else ""
	label.text = "木材：" + str(wood) + "\n石料：" + str(stone) + mode_text

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_S:
		save_game()
	if event is InputEventKey and event.pressed and event.keycode == KEY_B:
		building_mode = !building_mode
		update_ui()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var map_pos = local_to_map(to_local(get_viewport().get_mouse_position()))
		var cell = get_cell_atlas_coords(map_pos)
		if building_mode:
			# 建造模式：点空草地放篝火
			if cell == Vector2i(0, 0) and wood >= 3:
				wood -= 3
				set_cell(map_pos, 2, Vector2i(3, 0))
				update_ui()
			elif wood < 3:
				print("木材不够！需要 3，现有 ", wood)
		else:
			if cell == Vector2i(1, 0):  # 树
				wood += 1
				set_cell(map_pos, 2, Vector2i(0, 0))
				update_ui()
			elif cell == Vector2i(2, 0):  # 石头
				stone += 1
				set_cell(map_pos, 2, Vector2i(0, 0))
				update_ui()

func save_game():
	var tiles_data = []
	for x in range(10):
		for y in range(10):
			var coords = get_cell_atlas_coords(Vector2i(x, y))
			tiles_data.append({"x": x, "y": y, "tile": [coords.x, coords.y]})

	var data = {"wood": wood, "stone": stone, "tiles": tiles_data}
	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	print("存档成功")

func load_game():
	if not FileAccess.file_exists("user://save.json"):
		return
	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	wood = data["wood"]
	stone = data["stone"]
	for t in data["tiles"]:
		set_cell(Vector2i(t["x"], t["y"]), 2, Vector2i(t["tile"][0], t["tile"][1]))
	update_ui()
	print("读档成功")
