extends Node2D
class_name Housing_Part


@onready var housing_part: Node2D = $"."

var dragging: bool = false
var snapped_in_place: bool = false
var snappable: bool = false
var near_connector: Connector
var emitting_connector: Connector


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GSB.detected_connector.connect(_found_connector)
	GSB.left_connector_range.connect(_connector_left_range)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_click_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			print("Pressed!")
			dragging = true
			move_to_front()
		elif event.is_released():
			print("Released!")
			dragging = false
	else:
		pass
func _unhandled_input(event: InputEvent) -> void:
	if dragging == true and event is InputEventMouseMotion:
		housing_part.global_position = lerp(housing_part.global_position, get_global_mouse_position(), .9)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
			if dragging == true:
				dragging = false
				if snappable == true:
					rotate_for_snapping()
					snap_to_similar_connector()
					GSB.connected_connector.emit(emitting_connector, near_connector)
				else: return
			if dragging == false:
				return

func rotate_for_snapping() -> void:
	if (self.emitting_connector.connection_point.global_rotation + 180) >= angle_difference(self.emitting_connector.connection_point.global_rotation, near_connector.connection_point.global_rotation):
		self.global_rotation = near_connector.connection_point.global_rotation - (.5*TAU)
	else:
		self.global_rotation = near_connector.connection_point.global_rotation + (.5*TAU)


func snap_to_similar_connector() -> void:
	print("Nearest:", near_connector.connection_point.global_position, "Local: ", emitting_connector.connection_point.global_position)
	print((near_connector.connection_point.global_position - emitting_connector.connection_point.global_position))
	self.global_position = (near_connector.connection_point.global_position - emitting_connector.connection_point.global_position) + self.global_position


func _found_connector(local: Connector, remote: Connector):
	print(local, self)
	if self.is_ancestor_of(local):
		near_connector = remote
		emitting_connector = local
		snappable = true
	else: return
	
func _connector_left_range(local: Connector, remote: Connector):
	if self.is_ancestor_of(local) or self.is_ancestor_of(remote):
		near_connector = null
		snappable = false
		print("recieved left range signal")
	else: return
