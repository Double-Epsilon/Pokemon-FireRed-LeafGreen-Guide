extends Control

@onready var title_label: Label = $Panel/Margins/Data_Container/Name
@onready var description_label: Label = $Panel/Margins/Data_Container/Description
@onready var main_structures_container: VBoxContainer = $Panel/Margins/Data_Container/Main_Structures
@onready var extra_data_container: VBoxContainer = $Panel/Margins/Data_Container/Extra_Data
@onready var exit_button: Button = $Exit

var current_button : Control = null

func _ready() -> void:
	exit_button.pressed.connect(hide_panel)

func update_position() -> void:
	var source_rect = current_button.get_global_rect()
	
	# Posicionar el panel a la derecha del boton
	var panel_size = $Panel.size
	var screen_size = get_viewport_rect().size
	
	# Cerrar automaticamente si la zona sale de la pantalla
	if source_rect.position.x + source_rect.size.x / 4 > screen_size.x or \
	   source_rect.position.y + source_rect.size.y / 4 > screen_size.y or \
	   source_rect.end.x < source_rect.size.x / 4 or \
	   source_rect.end.y < source_rect.size.y / 4:
		hide_panel()
	
	var target_position = Vector2(source_rect.end.x + 10, source_rect.position.y)
	
	# Evitar que se salga por la derecha
	if target_position.x + panel_size.x > screen_size.x:
		target_position.x = source_rect.position.x - panel_size.x - 10
	if target_position.x < 5:
		target_position.x = 15
	
	# Mandar a la parte inferior
	#if source_rect.position.y < -(source_rect.size.y / 2):
	#	target_position.y = source_rect.end.y + 10
	# Evitar que se salga por abajo
	if target_position.y + panel_size.y > screen_size.y:
		target_position.y = screen_size.y - panel_size.y - 10
	# Evitar que se salga por arriba
	if target_position.y < 0:
		target_position.y = 10
	
	global_position = target_position

func show_info(button: TextureButton, title: String, description: String, main_structures: Array[StructureData], extra_data: Array[String]) -> void:	
	current_button = button
	update_position()
	
	title_label.text = title
	description_label.text = description
	
	# Clean previous data
	for child in main_structures_container.get_children():
		child.queue_free()
	for child in extra_data_container.get_children():
		child.queue_free()
	
	# Add main structures dynamically
	for structure in main_structures:
		var item = HBoxContainer.new()
		
		var icon = TextureRect.new()
		icon.texture = structure.icon
		icon.custom_minimum_size = Vector2(64, 64)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		
		var name = Label.new()
		name.text = structure.title
		
		item.add_child(icon)
		item.add_child(name)
		main_structures_container.add_child(item)
	
	# Add new data dynamically
	for data in extra_data:
		var label = Label.new()
		label.text = "• " + data
		extra_data_container.add_child(label)
	
	scale = Vector2(0.1, 0.1)
	visible = true
	set_process_unhandled_input(true)
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		
		if not $Panel.get_global_rect().has_point(mouse_pos):
			hide_panel()
	
	if event.is_action_pressed("ui_cancel"):
		hide_panel()

func hide_panel():
	set_process_unhandled_input(false)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(hide)
