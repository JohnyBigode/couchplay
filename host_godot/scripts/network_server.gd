extends Node

const PORT: int = 9080

@onready var qr_code_rect: QRCodeRect = $JoinScreen/QRCodeRect

var tcp_server: TCPServer = TCPServer.new()
var peers: Dictionary[int, WebSocketPeer] = {}
var next_peer_id: int = 1

var client_to_player: Dictionary[String, int] = {}
var next_player_id: int = 1
var peer_to_player: Dictionary[int, int] = {}

# var connection_announced: bool = false
# Inicia o servidor TCP e comeca a ouvir conexoes na port definida
func _ready():
	var error: Error = tcp_server.listen(PORT)

	for interface in IP.get_local_interfaces():
		for address in interface["addresses"]:
			if interface["friendly"] == "WiFi" and address.contains("."):
				qr_code_rect.data = address
				print(address)
	if error == OK:
		print("omg foi")
	else:
		push_error("Unable to start server.")

func _process(_delta) -> void:
	if tcp_server.is_connection_available():
		print("Incoming connection!")
		var tcp_connection: StreamPeerTCP = tcp_server.take_connection()
		var new_peer = WebSocketPeer.new()
		var error = new_peer.accept_stream(tcp_connection)
		# Inicia o WebSocket sobre a conexao TCP recebida

		if error == OK:
			peers[next_peer_id] = new_peer
			print("Player", next_peer_id, " connecting!" )
			next_peer_id += 1

	for peer_id in peers.keys():
		var peer = peers[peer_id]

		peer.poll()

		var state = peer.get_ready_state()

		if state == WebSocketPeer.STATE_OPEN:
			while peer.get_available_packet_count() > 0:
				var packet = peer.get_packet()
				var message = packet.get_string_from_utf8()
				var parsed_message =JSON.parse_string(message)
				if parsed_message is Dictionary:
					print("Message type: ", parsed_message.get("type"))
					if parsed_message.get("type") == "JOIN":
						if parsed_message.get("type") == "JOIN":
							var client_id = parsed_message.get("client_id")

							if client_id is String and not client_id.strip_edges().is_empty():
								if client_to_player.has(client_id):
									print("Returning player: ", client_to_player[client_id])
								else:
									client_to_player[client_id] = next_player_id
									print("New player registered: ", next_player_id)
									next_player_id += 1

									print("JOIN request received!")
									print("Client ID: ", client_id)
									print("Player name: ", parsed_message.get("name"))

								var player_id: int = client_to_player[client_id]
								peer_to_player[peer_id] = player_id

							else:
								print("Invalid client_id!")

				print("Player ", peer_id, ": ", message)

		elif state == WebSocketPeer.STATE_CLOSED:
			print("Peer ", peer_id, " disconnected!")
			peers.erase(peer_id)
			peer_to_player.erase(peer_id)
