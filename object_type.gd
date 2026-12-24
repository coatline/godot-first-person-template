extends Resource
class_name ObjectType

enum ObjectCategory { OBJECT, ACTOR }

@export var type_id: String
@export var name: String
@export var category: ObjectCategory
@export var packed_scene_uuid: String
@export var icon: Texture2D

@export_group("Buyable")
@export var price: int
@export var box_size: Vector3 = Vector3.ONE

@export_group("Buildable")
@export var build_stick_cost: int

@export var preview_offset: Vector3
@export var mesh_detection_size: Vector3
@export var preview_scene: PackedScene
