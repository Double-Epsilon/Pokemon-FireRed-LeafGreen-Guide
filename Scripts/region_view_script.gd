extends Control

@onready var clip_container: Control = $Clip_Container
@onready var map_container: Control = $Clip_Container/Map_Container
@onready var map_texture: TextureRect = $Clip_Container/Map_Container/Map
@onready var location_buttons: Control = $Clip_Container/Map_Container/Location_Buttons
@onready var info_panel = $Info_Panel
@onready var location_view: LocationView = $Location_View

var dragging := false
var velocity := Vector2.ZERO
var friction := 5.0

var camera_target := Vector2.ZERO
var camera_lerp_speed := 7.0

var zoom := 1.0
var zoom_min := 0.8
var zoom_max := 4.4
var zoom_speed := 0.4
var zoom_target := 1.0
var zoom_lerp_speed := 8.0

func _ready() -> void:
	location_view.visible = false
	for button in location_buttons.get_children():
		button.location_clicked.connect(_on_location_clicked)
		button.location_double_clicked.connect(_on_location_double_clicked)
	make_zoom(zoom_min)

func _process(delta):
	# Aplicar zoom (solo si falta zoom por hacer)
	apply_zoom(delta)
	
	# Aplicar movimiento de camara (solo si hay un nuevo target actualmente)
	set_camera_to_target(delta)
	
	# Si no arrastramos y hay velocidad
	if not dragging and velocity.length() > 0.1:
		# Movemos la posicion conforme a velocidad
		map_container.position += velocity
		# Interpolamos la nueva velocidadd
		velocity = velocity.lerp(Vector2.ZERO, friction * delta)
		
		clamp_map()
		
		if info_panel.visible:
			info_panel.update_position()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var hovered = get_viewport().gui_get_hovered_control()
			if hovered != null and hovered.is_in_group("location_button"):
				dragging = false
			else:
				dragging = true
		else:
			dragging = false
	
	if event is InputEventMouseMotion and dragging:
		var delta = event.relative # Sacar distancia entre posicion del raton anterior y nueva
		map_container.position += delta # Mover esa distancia
		velocity = delta # Establecer la distancia como velocidad
		clamp_map()
	
	if event.is_action_pressed("zoom_in"):
		make_zoom(zoom + zoom_speed)
	if event.is_action_pressed("zoom_out"):
		make_zoom(zoom - zoom_speed)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			make_zoom(zoom + zoom_speed)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			make_zoom(zoom - zoom_speed)

func make_zoom(new_zoom) -> void:
	zoom_target = clamp(new_zoom, zoom_min, zoom_max)

func apply_zoom(delta) -> void:
	if abs(zoom - zoom_target) <= 0.001:
		return
	
	# Centro del area visible (en coordenadas locales del clip_container)
	var viewport_center = clip_container.size / 2
	
	# Convertir ese punto al espacio del mapa antes del zoom
	var before_zoom = (viewport_center - map_container.position) / zoom
	
	# Interpolar zoom
	zoom = lerp(zoom, zoom_target, zoom_lerp_speed * delta)
	
	map_container.scale = Vector2.ONE * zoom
	
	# Recalcular posicion para mantener el centro fijo
	map_container.position = viewport_center - (before_zoom * zoom)
	
	clamp_map()
	
	if info_panel.visible:
		info_panel.update_position()

func clamp_map() -> void:
	var texture_size = map_texture.texture.get_size()
	var map_size = texture_size * zoom
	var viewport_size = clip_container.size
	
	var min_x = viewport_size.x - map_size.x
	var min_y = viewport_size.y - map_size.y
	
	# Si el mapa es más pequeño que el viewport, centrarlo
	if map_size.x <= viewport_size.x:
		map_container.position.x = (viewport_size.x - map_size.x) / 2
	else:
		map_container.position.x = clamp(map_container.position.x, min_x, 0)
	
	if map_size.y <= viewport_size.y:
		map_container.position.y = (viewport_size.y - map_size.y) / 2
	else:
		map_container.position.y = clamp(map_container.position.y, min_y, 0)

func _on_location_clicked(data: LocationData, button: TextureButton):
	center_to_button(button)
	show_synopsis(data, button)

func show_synopsis(data: LocationData, button: TextureButton):
	var extra_data: Array[String] = []
	
	extra_data.append("Trainers: " + str(data.trainers.size()))
	extra_data.append("Visible Objects: " + str(data.visible_objects))
	extra_data.append("Hidden Objects: " + str(data.hidden_objects))
	extra_data.append("Structures: " + str(data.structures.size() + data.main_structures.size()))
	
	info_panel.show_info(button, data.title, data.description, data.main_structures, extra_data)

func _on_location_double_clicked(data: LocationData):
	location_view.load_location(data)
	location_view.visible = true
	map_texture.visible = false
	location_buttons.visible = false

func center_to_button(button: TextureButton) -> void:
	var rect = button.get_global_rect()
	var viewport_center = clip_container.size / 2
	
	var button_center_global = rect.position + rect.size / 2
	var button_center_local = (button_center_global - map_container.position) / zoom
	
	camera_target = viewport_center - (button_center_local * zoom)

func set_camera_to_target(delta) -> void:
	if camera_target == Vector2.ZERO:
		return
	
	# Movimiento suave hacia camera_target
	if map_container.position.distance_to(camera_target) > 0.5:
		map_container.position = map_container.position.lerp(camera_target, camera_lerp_speed * delta)
	else:
		camera_target = Vector2.ZERO
	
	clamp_map()
	
	if info_panel.visible:
		info_panel.update_position()

func _on_location_view_hidden() -> void:
	map_texture.visible = true
	location_buttons.visible = true
