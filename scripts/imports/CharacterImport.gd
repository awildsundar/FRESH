@tool
extends EditorScenePostImport

var material: ShaderMaterial = preload("uid://bat8updf7xcm7")

# Called by the editor when a scene has this script set as the import script in the import tab.
func _post_import(scene: Node) -> Object:
	for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var unique_mat: ShaderMaterial = material.duplicate(true)
		mesh.set_surface_override_material(0, unique_mat)
	return scene # Return the modified root node when you're done.
