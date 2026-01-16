extends Node3D

@onready var sky_material = $WorldEnvironment.environment.sky.sky_material
var complexity = 0.0

func _ready() -> void:
	NetworkManager.message_received.connect(_on_data_received)


func _on_data_received(data):
	complexity = data["complexity"]
	sky_material.set_shader_parameter("control", complexity)
	print(sky_material.get_shader_parameter("control"))
	
	#if complexity < 0.2:
		#sky_material.set_shader_parameter("intensity", 0.2)
		#sky_material.set_shader_parameter("star_size", 5)
	#elif complexity < 0.4:
		#sky_material.set_shader_parameter("intensity", 0.3)
		#sky_material.set_shader_parameter("star_size", 7)
		#sky_material.set_shader_parameter("nebula_layers", 2)
		#sky_material.set_shader_parameter("nebula_power", 1.7)
	#elif complexity < 0.7:
		#sky_material.set_shader_parameter("intensity", 0.4)
		#sky_material.set_shader_parameter("star_size", 8)
		#sky_material.set_shader_parameter("nebula_layers", 3)
		#sky_material.set_shader_parameter("nebula_power", 1.4)
		#sky_material.set_shader_parameter("twinkle_speed", 0.3)
		#sky_material.set_shader_parameter("flare_ratio", 0.22)
		#sky_material.set_shader_parameter("lac", 0.18)
		#sky_material.set_shader_parameter("sp", 0.005)
	#else:
		#sky_material.set_shader_parameter("intensity", 0.5)
		#sky_material.set_shader_parameter("star_size", 10)
		#sky_material.set_shader_parameter("nebula_layers", 3)
		#sky_material.set_shader_parameter("nebula_power", 1.1)
		#sky_material.set_shader_parameter("twinkle_speed", 0.4)
		#sky_material.set_shader_parameter("flare_ratio", 0.24)
		#sky_material.set_shader_parameter("lac", 0.21)
		#sky_material.set_shader_parameter("sp", 0.007)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
