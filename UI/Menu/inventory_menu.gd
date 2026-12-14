extends CanvasLayer

@onready var hidden_items: Control = %HiddenItems
@onready var hotbar_items: Control = %HotbarItems

@export var inv_colls := 7 # TODO: fix bugs with this eventually

var can_close_inventory_keybind := false

var player_hidden_inv: Inventory
var player_hotbar_inv: Inventory

func _ready() -> void:
	var player: Player
	if !Engine.is_editor_hint():
		for i in get_tree().current_scene.get_children():
			if i is Player:
				player = i
				break
		player_hidden_inv = player.hiddenInv
		player_hotbar_inv = player.hotbarInv

	add_hidden_items()
	add_hotbar_items()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func add_hidden_items():
	for y in range(player_hidden_inv.size / inv_colls):
		for x in range(inv_colls):
			var index = x + y * (player_hidden_inv.size / inv_colls)
			ItemSlot.new(index , hidden_items.position + Vector2(x * 80 + 210, y * 80 + 70), hidden_items, player_hidden_inv)

func add_hotbar_items():
	for i in range(player_hotbar_inv.size):
		ItemSlot.new(i, hotbar_items.position + Vector2(i * 80 + 130, 10), hotbar_items, player_hotbar_inv)

class ItemSlot extends Control:
	var ui_size := Vector2(60, 60)
	var inv_index: int

	var area: Area2D
	var panel: Panel

	func _init(_inv_index: int, disp_pos: Vector2, parent: Control, inv: Inventory) -> void:
		self.inv_index = _inv_index
		
		mouse_filter = Control.MOUSE_FILTER_PASS

		# panel
		panel = Panel.new()

		panel.size = ui_size
		panel.position = disp_pos
		panel.mouse_filter = Control.MOUSE_FILTER_PASS

		add_child(panel)


		# area
		area = Area2D.new()

		var coll_shape := CollisionShape2D.new()
		coll_shape.shape = RectangleShape2D.new()
		coll_shape.shape.size = ui_size
		coll_shape.position = ui_size / 2


		panel.add_child(area)
		area.add_child(coll_shape)

		_add_signals()

		_add_item_icon(inv)



		parent.add_child(self)


	
	func _add_item_icon(inv: Inventory):
		if inv.get_item(inv_index): # TODO: add this code to hidden items
			var curr_item: Item = inv.get_item(inv_index)
			var texture_rect := TextureRect.new()
			texture_rect.texture = curr_item.icon
			texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			texture_rect.size = ui_size - Vector2.ONE * 10
			texture_rect.position = (ui_size - texture_rect.size) / 2

			var item_count := inv.get_item_count(inv_index)
			var label := Label.new()
			label.position = panel.size * 0.5 + Vector2(14, 0)
			label.add_theme_font_size_override("font_size", 20)
			if item_count > 1:
				label.text = str(item_count)

			panel.add_child(texture_rect)
			panel.add_child(label)
		pass

	func _add_signals():
		area.mouse_entered.connect(func():
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(.2, .2, .2, .6)
			sb.border_color = Color(.4, .4, .4, .6)
			sb.border_width_left = 2
			sb.border_width_top = 2
			sb.border_width_right = 2
			sb.border_width_bottom = 2

			panel.add_theme_stylebox_override("panel", sb)
		)

		area.mouse_exited.connect(func():
			panel.remove_theme_stylebox_override("panel")
		)







