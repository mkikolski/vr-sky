extends Node

signal connected_to_server
signal connection_closed
signal message_received(message)
signal server_found(ip)

var socket := WebSocketPeer.new()
var udp := PacketPeerUDP.new()
var last_state = WebSocketPeer.STATE_CLOSED

const UDP_PORT = 2138
const WS_PORT = 2137
const BEACON_MSG = "PROXY_ACTIVE"

var is_scanning = false

func _process(delta):
	poll_websocket()
	if is_scanning:
		poll_udp_scanner()

func poll_websocket():
	socket.poll()
	var state = socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and last_state != WebSocketPeer.STATE_OPEN:
		emit_signal("connected_to_server")
	elif state == WebSocketPeer.STATE_CLOSED and last_state != WebSocketPeer.STATE_CLOSED:
		emit_signal("connection_closed")
	last_state = state
	while state == WebSocketPeer.STATE_OPEN and socket.get_available_packet_count():
		var packet = socket.get_packet()
		var json = JSON.new()
		if json.parse(packet.get_string_from_utf8()) == OK:
			emit_signal("message_received", json.data)

func connect_to_ws(url: String):
	print("Connecting to WebSocket: ", url)
	socket.connect_to_url(url)

func start_discovery():
	print("Starting UDP Discovery...")
	is_scanning = true
	udp.close() 
	var err = udp.bind(UDP_PORT)
	if err != OK:
		print("Error binding UDP port: ", err)
		is_scanning = false

func stop_discovery():
	is_scanning = false
	udp.close()

func poll_udp_scanner():
	while udp.get_available_packet_count() > 0:
		var packet = udp.get_packet()
		var message = packet.get_string_from_utf8()
		var sender_ip = udp.get_packet_ip()
		
		if message == BEACON_MSG:
			print("Server found at: ", sender_ip)
			emit_signal("server_found", sender_ip)
			
			stop_discovery()
			
			var ws_url = "ws://%s:%d" % [sender_ip, WS_PORT]
			connect_to_ws(ws_url)
