extends Button
class_name FastTravelButton

@export_file(".tscn") var location: String

var instanced_location: OverWorldManager

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var loaded_location: PackedScene = load(location)
	instanced_location = loaded_location.instantiate()
	self.text = str(DataManager.LOCATION.keys().get(instanced_location.location)).capitalize()


func _on_pressed() -> void:
	if self.get_tree().current_scene.location != instanced_location.location:
		TransitionManager.load_scene(location, TransitionManager.LOADING_SCREEN_TYPE.TRAVERSAL)
