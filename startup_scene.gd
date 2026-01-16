extends Node3D

var xr_interface : XRInterface

func _ready() -> void:
	print(XRServer.get_interfaces())
	xr_interface = XRServer.find_interface("OpenXR")
	
	if not xr_interface.is_initialized():
		xr_interface.initialize()
	
	if xr_interface and xr_interface.is_initialized():
		print("Interface working")
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		print("VSync set")
		get_viewport().use_xr = true
		print(get_viewport().use_xr)
		
	NetworkManager.connected_to_server.connect(_on_connected)
	NetworkManager.server_found.connect(_on_server_found)
	NetworkManager.start_discovery()
	
func _on_server_found(ip):
	# Optional: Update a label in your VR UI
	print("Found server at " + ip + ". Connecting...")
	# You might want to show "Connecting..." text in VR here
	
func _on_connected():
	print("Connection established! Switching scenes...")
	get_tree().change_scene_to_file("res://main_scene.tscn")
