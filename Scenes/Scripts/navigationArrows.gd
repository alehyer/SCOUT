extends Control

# Distance from the center of the HUD circle
@export var radius: float = 100

# Smooth rotation speed in radians per second
@export var rotation_speed: float = 5.0

# References to arrow nodes
@onready var arrowMonarch = $ArrowMonarch
@onready var arrowShipwreck = $ArrowShipwreck
@onready var scout = get_tree().root.get_node("Game/Scout")

func _process(delta):
	if not is_instance_valid(scout):
		return

	# Center of HUD circle in UI coordinates
	var center = size / 2

	# Update the monarch arrow
	var monarchNodes = get_tree().get_nodes_in_group("monarch")
	if monarchNodes.size() > 0:
		update_arrow(arrowMonarch, center, monarchNodes[0].global_position, delta)

	# Update the shipwreck arrow
	var shipwrecks = get_tree().get_nodes_in_group("shipwreck")
	if shipwrecks.size() > 0:
		var nearest = get_nearest_node(shipwrecks, scout.global_position)
		update_arrow(arrowShipwreck, center, nearest.global_position, delta)

func update_arrow(arrow: Node2D, center: Vector2, targetPos: Vector2, delta: float) -> void:
	var dir = (targetPos - scout.global_position).normalized()  # From scout to target
	var target_angle = dir.angle()
	var forward_offset = deg_to_rad(-90)
	arrow.rotation = lerp_angle(arrow.rotation, target_angle + forward_offset, rotation_speed * delta)
	arrow.position = center + dir * radius

func get_nearest_node(nodes: Array, from_pos: Vector2) -> Node2D:
	var nearest = nodes[0]
	var min_dist = from_pos.distance_to(nearest.global_position)
	for n in nodes:
		var d = from_pos.distance_to(n.global_position)
		if d < min_dist:
			min_dist = d
			nearest = n
	return nearest
