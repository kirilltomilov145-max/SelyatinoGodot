class_name InteractionComponent
extends RayCast3D

signal focus_changed(prompt_text: String)

@export var interaction_distance: float = 3.0

var focused_actor: Node = null
var _last_prompt: String = ""


func _ready() -> void:
	enabled = true
	collide_with_areas = true
	collide_with_bodies = true
	target_position = Vector3(0.0, 0.0, -interaction_distance)


func _physics_process(_delta: float) -> void:
	update_focus()


func update_focus() -> void:
	force_raycast_update()
	var new_focused: Node = null
	if is_colliding():
		var collider := get_collider()
		if collider is Node:
			new_focused = _find_interactable_owner(collider)

	var new_prompt := ""
	if new_focused and new_focused.has_method("get_interaction_prompt"):
		new_prompt = str(new_focused.get_interaction_prompt())

	if new_focused != focused_actor or new_prompt != _last_prompt:
		focused_actor = new_focused
		_last_prompt = new_prompt
		focus_changed.emit(_last_prompt)


func try_interact(interactor: Node) -> bool:
	update_focus()
	if focused_actor and is_instance_valid(focused_actor) and focused_actor.has_method("on_interact"):
		focused_actor.on_interact(interactor)
		update_focus()
		return true
	return false


func get_focused_prompt() -> String:
	if focused_actor and is_instance_valid(focused_actor) and focused_actor.has_method("get_interaction_prompt"):
		return str(focused_actor.get_interaction_prompt())
	return ""


func _find_interactable_owner(node: Node) -> Node:
	var curr: Node = node
	while curr != null:
		if curr.has_method("on_interact") and curr.has_method("get_interaction_prompt"):
			return curr
		curr = curr.get_parent()
	return null
