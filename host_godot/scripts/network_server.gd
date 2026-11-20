extends Node

const PORT: int = 9080

@onready var qr_code_rect: QRCodeRect = $JoinScreen/QRCodeRect

var tcp_server: TCPServer = TCPServer.new()
var websocket_peer: WebSocketPeer = WebSocketPeer.new()

var connection_announced: bool = false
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
# Verifica se existe uma conexao pendente e obtem a raw TCP connection
func _process(_delta) -> void:
	if tcp_server.is_connection_available():
		print("Incoming connection!")
		var tcp_connection: StreamPeerTCP = tcp_server.take_connection()
		# Inicia o WebSocket sobre a conexao TCP recebida
		websocket_peer.accept_stream(tcp_connection)
# Atualiza o WebSocket para processar o handshake e os dados da conexao
	websocket_peer.poll()
	var state = websocket_peer.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and connection_announced == false:
		print('WebSocket connected!')
		connection_announced = true
		
	if state == WebSocketPeer.STATE_OPEN:
		if websocket_peer.get_available_packet_count() > 0:
			var packet = websocket_peer.get_packet()
			var message = packet.get_string_from_utf8()
			print (message)
