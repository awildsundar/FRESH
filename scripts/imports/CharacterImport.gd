@tool
extends EditorScenePostImport

var shader: ShaderMaterial = preload("uid://bat8updf7xcm7")
var anim_tree_template: AnimationNodeBlendTree = preload("uid://c1yxhyqljmxmf")

# Called by the editor when a scene has this script set as the import script in the import tab.
func _post_import(scene: Node) -> Object:
	_add_materials(scene)
	_add_look_modifiers(scene)
	
	var anim_tree: AnimationTree = AnimationTree.new()
	scene.add_child(anim_tree, true)
	anim_tree.owner = scene
	anim_tree.anim_player = scene.get_path_to(scene.find_children("*", "AnimationPlayer")[0])
	anim_tree.tree_root = anim_tree_template
	
	return scene # Return the modified root node when you're done.

func _add_materials(scene: Node) -> void:
	for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		var old_mat: Material = mesh.get_active_material(0)
		var unique_mat: ShaderMaterial = shader.duplicate(true)
		
		if old_mat is StandardMaterial3D:
			if old_mat.albedo_texture:
				unique_mat.set_shader_parameter("albedo_texture", old_mat.albedo_texture)
		mesh.set_surface_override_material(0, unique_mat)

func _add_look_modifiers(scene: Node) -> void:
	var skeleton: Skeleton3D = scene.find_children("*", "Skeleton3D")[0]
	
	for i in 3:
		var mod: LookAtModifier3D = LookAtModifier3D.new()
		
		skeleton.add_child(mod, true)
		mod.owner = scene
		
		match i:
			0:
				mod.bone_name = "Head"
				mod.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Z
				mod.primary_rotation_axis = Vector3.AXIS_Y
				mod.primary_limit_angle = deg_to_rad(100.0)
				mod.secondary_limit_angle = deg_to_rad(60.0)
				mod.name = "HeadLookModifier"
			1:
				mod.bone_name = "RightEye"
				mod.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Y
				mod.primary_rotation_axis = Vector3.AXIS_X
				mod.primary_limit_angle = deg_to_rad(45.0)
				mod.secondary_limit_angle = deg_to_rad(75.0)
				mod.name = "RightEyeLookModifier"
			2:
				mod.bone_name = "LeftEye"
				mod.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Y
				mod.primary_rotation_axis = Vector3.AXIS_X
				mod.primary_limit_angle = deg_to_rad(45.0)
				mod.secondary_limit_angle = deg_to_rad(75.0)
				mod.name = "LeftEyeLookModifier"
		
		mod.use_secondary_rotation = true
		mod.relative = true
		mod.duration = 0.25
		mod.transition_type = Tween.TRANS_CUBIC
		mod.ease_type = Tween.EASE_OUT
		mod.use_angle_limitation = true
