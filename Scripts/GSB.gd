extends Node

signal detected_connector(local_connector: Connector, remote_connector: Connector)
signal left_connector_range(local_connector: Connector, remote_connector: Connector)
signal connected_connector(initating_connector: Connector, recieving_connector: Connector)
signal disconnected_connector(initating_connector: Connector, recieving_connector: Connector)
