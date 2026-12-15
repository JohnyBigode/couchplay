extends Node


# Constants
const PORT: int = 9080


# Server
var tcp_server: TCPServer = TCPServer.new()


# Connections
var peers: Dictionary[int, WebSocketPeer] = {}
var peer_to_ip: Dictionary[int, String] = {}
var next_peer_id: int = 1


# Players
var client_to_player: Dictionary[String, int] = {}
var peer_to_player: Dictionary[int, int] = {}
var next_player_id: int = 1


# Node references
@onready var qr_code_rect: QRCodeRect = $JoinScreen/QRCodeRect


func _ready() -> void:
	start_server()
	generate_qr_code()


func start_server() -> void:
	var error: Error = tcp_server.listen(PORT)
	
	if error == OK:
		print("omg foi")
	else:
		push_error("Unable to start server. error: %s" % error_string(error))


func generate_qr_code() -> void:
	for interface in IP.get_local_interfaces():
		for address in interface["addresses"]:
			if interface["friendly"] == "WiFi" and address.contains("."):
				qr_code_rect.data = address
				print(address)


func _process(_delta) -> void:
	accept_connections()
	poll_peers()


func accept_connections() -> void:
	while tcp_server.is_connection_available():
		var tcp_connection: StreamPeerTCP = tcp_server.take_connection()
		print("Incoming connection!")
		
		if tcp_connection == null:
			break
		
		var remote_ip: String = tcp_connection.get_connected_host()
		var new_peer = WebSocketPeer.new()
		var error = new_peer.accept_stream(tcp_connection)
		
		print("Incoming device IP: ", remote_ip)
		
		if error != OK:
			push_warning("Websocket error: %s" % error_string(error))
			tcp_connection.disconnect_from_host()
			continue
		
		peer_to_ip[next_peer_id] = remote_ip
		peers[next_peer_id] = new_peer
		
		print("Player", next_peer_id, " connecting!")
		
		next_peer_id += 1


func poll_peers() -> void:
	for peer_id in peers.keys():
		var peer = peers[peer_id]
		
		peer.poll()
		
		var state = peer.get_ready_state()
		
		if state == WebSocketPeer.STATE_OPEN:
			receive_packets(peer_id, peer)
		
		elif  state == WebSocketPeer.STATE_CLOSED:
			handleDisconnection(peer_id)


func receive_packets(peer_id, peer) -> void:
	while peer.get_available_packet_count() > 0:
		var packet = peer.get_packet()
		var message = packet.get_string_from_utf8()
		var parsed_message = JSON.parse_string(message)
		
		if parsed_message is Dictionary:
			print("Message type: ", parsed_message.get("type"))
			handleMessage(peer_id, parsed_message)
		
		print("Player ", peer_id, ": ", message)


func handleMessage(peer_id: int, message: Dictionary) -> void:
	match message.get("type"):
		"JOIN":
			handleJoin(peer_id, message)
		_:
			push_warning("Unknown message type from peer %s" % peer_id)

func handleJoin(peer_id, parsed_message) -> void:
	var client_id = parsed_message.get("client_id")
	var incoming_ip: String = peer_to_ip[peer_id]
	
	if dupedIncomingIp(peer_id, incoming_ip):
		print("Duplicate IP detected: ", incoming_ip)
		return
	
	if not client_id is String or client_id.strip_edges().is_empty():
		print("Invalid client_id!")
		return
	
	if client_to_player.has(client_id):
		print("Returning player: ", client_to_player[client_id])
	else:
		registerPlayer(client_id)
	
	var player_id: int =client_to_player[client_id]
	peer_to_player[peer_id] = player_id
	
	joinMessage(client_id, parsed_message)


func dupedIncomingIp(peer_id, incoming_ip) -> bool:
	for existing_peer_id in peer_to_player.keys():
		if existing_peer_id != peer_id:
			if peer_to_ip.get(existing_peer_id) == incoming_ip:
				return true
	
	return false

func registerPlayer(client_id: String) -> void:
	client_to_player[client_id] = next_player_id
	print("New player registered: ", next_player_id)
	next_player_id += 1

func joinMessage(client_id, parsed_message) -> void:
	print("JOIN request received!")
	print("Client ID: ", client_id)
	print("Player name: ", parsed_message.get("name"))

func handleDisconnection(peer_id: int) -> void:
	print("Peer ", peer_id, " disconnected!")
	
	peers.erase(peer_id)
	peer_to_player.erase(peer_id)
	peer_to_ip.erase(peer_id)
