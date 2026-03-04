extends TextureButton
class_name LocationButton

@onready var highlight: ColorRect = $Highlight

@export var data: LocationData

var click_timer: Timer
var click_delay: float = 0.2

signal location_clicked(data, button)
signal location_double_clicked(data)

func _ready() -> void:
	click_timer = Timer.new()
	click_timer.wait_time = click_delay
	click_timer.one_shot = true
	add_child(click_timer)
	click_timer.timeout.connect(_on_single_click_timeout)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and event.double_click:
			click_timer.stop()
			location_double_clicked.emit(data)
		if event.is_released():
			var mouse_pos = get_global_mouse_position()
			if $".".get_global_rect().has_point(mouse_pos):
				click_timer.start()

func _on_single_click_timeout():
	location_clicked.emit(data, self)

func _on_mouse_entered() -> void:
	highlight.visible = true

func _on_mouse_exited() -> void:
	highlight.visible = false
