extends Control
class_name LocationView

@onready var map = $Map
@onready var title_label = $Panel/Data_Container/Title
@onready var description_label = $Panel/Data_Container/Description
@onready var trainers_label = $Panel/Data_Container/Trainers
@onready var objects_label = $Panel/Data_Container/Objects
@onready var structures_label = $Panel/Data_Container/Structures

func load_location(data: LocationData) -> void:
	map.texture = data.img_map
	title_label.text = data.title
	description_label.text = data.description
	
	trainers_label.text = "Trainers: " + str(data.trainers.size())
	
	objects_label.text = "Visible Objects: " + str(data.visible_objects) + \
						 " | Hidden: " + str(data.hidden_objects)
	
	structures_label.text = "Structures: " + str(data.structures.size())

func _on_exit_pressed() -> void:
	visible = false
