extends Resource
class_name LocationData

@export var title: String
@export var description: String
@export var img_map: Texture2D

@export var trainers: Array[TrainerData]
@export var structures: Array[StructureData]
@export var main_structures: Array[StructureData]

@export var visible_objects: int
@export var hidden_objects: int
