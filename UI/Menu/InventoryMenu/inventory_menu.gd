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


func _physics_process(delta: float) -> void:
	if ItemSlot.selected_item_slot:
		ItemSlot.selected_item_slot.texture_rect.global_position = get_viewport().get_mouse_position() - ItemSlot.selected_item_slot.texture_rect.size / 2
		ItemSlot.selected_item_slot.label.global_position = get_viewport().get_mouse_position() + ItemSlot.selected_item_slot.size / 2 + Vector2(14, 0)
		pass



func add_hidden_items():
	for y in range(player_hidden_inv.size / inv_colls):
		for x in range(inv_colls):
			var index = x + y * (inv_colls)
			ItemSlot.new(index , hidden_items.position + Vector2(x * 80 + 210, y * 80 + 70), hidden_items, player_hidden_inv)

func add_hotbar_items():
	for i in range(player_hotbar_inv.size):
		ItemSlot.new(i, hotbar_items.position + Vector2(i * 80 + 130, 10), hotbar_items, player_hotbar_inv)

class ItemSlot extends Control:
	var ui_size := Vector2(60, 60)
	var inventory: Inventory
	var inv_index: int

	var area: Area2D
	var panel: Panel

	var has_item := false
	var texture_rect: TextureRect
	var label: Label

	var mouse_here := false
	var mouse_pressed := false
	static var selected_item_slot: ItemSlot = null

	func _init(_inv_index: int, disp_pos: Vector2, parent: Control, inv: Inventory) -> void:
		self.inv_index = _inv_index
		self.inventory = inv
		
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

		_add_item_icon()



		parent.add_child(self)


	
	func _add_item_icon():
		if inventory.get_item(inv_index): # TODO: add this code to hidden items
			has_item = true
			var curr_item: Item = inventory.get_item(inv_index)
			texture_rect = TextureRect.new()
			texture_rect.texture = curr_item.icon
			texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			texture_rect.size = ui_size - Vector2.ONE * 10
			texture_rect.position = (ui_size - texture_rect.size) / 2
			# texture_rect.z_index = 10

			var item_count := inventory.get_item_count(inv_index)
			label = Label.new()
			label.position = panel.size * 0.5 + Vector2(14, 0)
			label.z_index = 11
			label.add_theme_font_size_override("font_size", 20)
			if item_count > 1:
				label.text = str(item_count)

			panel.add_child(texture_rect)
			panel.add_child(label)
		pass

	func _add_signals():
		area.mouse_entered.connect(func():

			mouse_here = true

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
			mouse_here = false
			panel.remove_theme_stylebox_override("panel")
		)


	func _input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT && event.pressed && mouse_pressed == false && mouse_here == true:
				# mouse_pressed = true


				if selected_item_slot == null:
					if has_item:
						selected_item_slot = self # pickup item with mouse

						texture_rect.z_index = 10
						label.z_index = 11
					return

				if selected_item_slot == self: # put the item back & do nothing
					texture_rect.z_index = 0
					label.z_index = 1

					selected_item_slot = null
					texture_rect.position = (ui_size - texture_rect.size) / 2
					label.position = panel.size * 0.5 + Vector2(14, 0)
					return


				# Move selected item to this slot
				if !has_item:
					for child in selected_item_slot.get_child(0).get_children():
						if child is Label:
							child.reparent(get_child(0))
							label = child
						if child is TextureRect:
							child.reparent(get_child(0))
							texture_rect = child
							
					selected_item_slot.texture_rect.position = (ui_size - selected_item_slot.texture_rect.size) / 2
					selected_item_slot.label.position = selected_item_slot.panel.size * 0.5 + Vector2(14, 0)


					inventory.set_item(
						inv_index,
						selected_item_slot.inventory.get_item(selected_item_slot.inv_index),
						selected_item_slot.inventory.get_item_count(selected_item_slot.inv_index)
					)

					selected_item_slot.inventory.set_item(
						selected_item_slot.inv_index,
						null,
						0
					)


					texture_rect.z_index = 0
					label.z_index = 1


					selected_item_slot.has_item = false
					selected_item_slot = null
					has_item = true
					pass
				else:
					var ss_label: Label
					var ss_texture_rect: TextureRect

					for child in selected_item_slot.get_child(0).get_children():
						if child is Label:
							ss_label = child
							child.reparent(get_child(0))
							# label = child
						if child is TextureRect:
							ss_texture_rect = child
							child.reparent(get_child(0))
							# texture_rect = child



					var tmp_item: Item = inventory.get_item(inv_index)
					var tmp_item_c: int = inventory.get_item_count(inv_index)

					inventory.set_item(
						inv_index,
						selected_item_slot.inventory.get_item(selected_item_slot.inv_index),
						selected_item_slot.inventory.get_item_count(selected_item_slot.inv_index)
					)

					selected_item_slot.inventory.set_item(
						selected_item_slot.inv_index,
						tmp_item,
						# inventory.get_item(inv_index),
						# inventory.get_item_count(inv_index)
						tmp_item_c
					)


					selected_item_slot.texture_rect.position = (ui_size - selected_item_slot.texture_rect.size) / 2
					selected_item_slot.label.position = selected_item_slot.panel.size * 0.5 + Vector2(14, 0)

					label.reparent(selected_item_slot.get_child(0))
					texture_rect.reparent(selected_item_slot.get_child(0))

					selected_item_slot.label = label
					selected_item_slot.texture_rect = texture_rect


					selected_item_slot.texture_rect.z_index = 10
					selected_item_slot.label.z_index = 11


					label = ss_label
					texture_rect = ss_texture_rect

					texture_rect.z_index = 0
					label.z_index = 1







				# selected_item_slot.texture_rect.position = (ui_size - texture_rect.size) / 2
				# selected_item_slot.label.position = panel.size * 0.5 + Vector2(14, 0)
				# #
				# self.get_child(0).reparent(selected_item_slot)
				# selected_item_slot.get_child(0).reparent(self)
				# #
				# selected_item_slot = null
				#
				# inventory.swap_item_positions(inv_index, selected_item_slot.inv_index)

				# var tmp = inventory.get_item(inv_index)
				# var tmp2 = inventory.get_item_count(inv_index)
				# inventory.set_item(inv_index, selected_item_slot.inventory.get_item(selected_item_slot.inv_index), selected_item_slot.inventory.get_item_count(selected_item_slot.inv_index))
				# selected_item_slot.inventory.set_item(inv_index, tmp, tmp2)

				# selected_item_slot = null
				# var tmp = inventory.get_item(inv_index)
				# inventory.set_itemselected_item_slot.inv_index
				



				print_debug("PRESSED")
