@tool
extends EditorScenePostImport


func _post_import(scene: Node) -> Object:
	var stack: Array = [scene]
	var visited_mats: Dictionary = {}
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D and n.mesh:
			for s in range(n.mesh.get_surface_count()):
				var mat: Material = n.mesh.surface_get_material(s)
				if mat and not visited_mats.has(mat):
					visited_mats[mat] = true
					SelyatinoMaterialHelper.enhance_material(mat)
		for c in n.get_children():
			stack.append(c)
	return scene
