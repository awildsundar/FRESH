@tool
extends EditorScenePostImport

var shader: ShaderMaterial = preload("uid://bat8updf7xcm7")

# Called by the editor when a scene has this script set as the import script in the import tab.
func _post_import(scene: Node) -> Object:
	for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var old_mat: Material = mesh.get_active_material(0)
		var unique_mat: ShaderMaterial = shader.duplicate(true)
		
		if old_mat is StandardMaterial3D:
			if old_mat.albedo_texture:
				unique_mat.set_shader_parameter("albedo_texture", old_mat.albedo_texture)
		mesh.set_surface_override_material(0, unique_mat)
	return scene # Return the modified root node when you're done.
