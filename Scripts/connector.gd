extends Area2D
class_name  Connector

enum CONNECTOR_TYPES {STAR, CIRCLE, SQUARE, TRIANGLE, CROSS}

@export var connector_type: CONNECTOR_TYPES = CONNECTOR_TYPES.STAR
@onready var connection_point: Marker2D = $"../ConnectionPoint"

var connected_to: Connector
var nearest_connector: Connector = null

func _ready() -> void:
	GSB.connected_connector.connect(_on_connection)
	GSB.disconnected_connector.connect(_on_disconnection)

func _on_area_entered(area: Area2D) -> void:
	if area is Connector:
		var closest_connector := area as Connector
		print(Connector.CONNECTOR_TYPES.find_key(closest_connector.connector_type))
		if closest_connector.connector_type == self.connector_type:
			nearest_connector = closest_connector
			GSB.detected_connector.emit(self, closest_connector)
			print("emitted detected_connector")
	if area is not Connector:
		print("Not a custom connector")
	


func _on_connection(initator: Connector, recieving: Connector) -> void:
	if initator == self:
		connected_to = recieving
		print("I, ", self, " am now connected to ", recieving)
	elif recieving == self:
		connected_to = initator
		print("I, ", self, " am now connected to ", initator)
	else: return
func _on_area_exited(area: Area2D) -> void:
	GSB.left_connector_range.emit(self, nearest_connector)
	GSB.disconnected_connector.emit(self, nearest_connector)
	
func _on_disconnection(initiator: Connector, recieving: Connector) -> void:
	if initiator == self or recieving == self:
		nearest_connector = null
		connected_to = null
		print("I ", self, " have disconnected from ", recieving)
	else:
		print("This disconnection doesn't involve me: ", self)
