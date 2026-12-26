extends Node

# Weak motor, strong motor and duration in seconds.
var profiles := {
	"alarm": Vector3(0.28,0.33,0.10),
	"audience": Vector3(0.16,0.12,0.08),
	"gate": Vector3(0.38,0.73,0.35),
	"fruit": Vector3(0.26,0.12,0.055),
	"unlock": Vector3(0.5,0.38,0.16),
	"guardian": Vector3(0.34,0.72,0.14),
	"corruption": Vector3(0.15,0.62,0.34),
	"victory": Vector3(0.55,0.85,0.24),
	"light": Vector3(0.22,0.10,0.045),
	"reverse": Vector3(0.20,0.50,0.100),
	"finish": Vector3(0.42,0.90,0.115),
	"aftershock": Vector3(0.32,0.56,0.058),
	"landing": Vector3(0.10,0.20,0.055),
	"hurt": Vector3(0.24,0.48,0.090),
	"environment": Vector3(0.18,0.32,0.080)
}
var intensity := 0.8
var active := -1
var second_in := 0.0
var gap := 0.055
signal requested(event: String, device: int, motors: Vector3)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Controls.changed.connect(_check)
	Input.joy_connection_changed.connect(_connection)
	for id in Input.get_connected_joypads():
		_connection(id,true)

func _connection(id: int, connected: bool) -> void:
	if connected:
		print("Haptics ",Input.get_joy_name(id)," supported ",Input.has_joy_vibration(id))
	elif active == id:
		stop()

func _check() -> void:
	if not Controls.vibration or Controls.device != active or intensity <= 0:
		stop()

func pulse(event: String) -> void:
	if not profiles.has(event) or not Controls.vibration or intensity<=0 or get_tree().paused:
		return
	var id := Controls.device
	var motors: Vector3 = profiles[event] * Vector3(intensity,intensity,1)
	requested.emit(event,id,motors)
	if id not in Input.get_connected_joypads() or not Input.has_joy_vibration(id):
		return
	stop()
	active = id
	Input.start_joy_vibration(id,motors.x,motors.y,motors.z)

	if event=="finish":
		second_in = motors.z+gap

func _process(delta: float) -> void:
	if second_in<=0:
		return
	if get_tree().paused or active!=Controls.device or not Controls.vibration:
		stop()
		return
	second_in -= delta
	if second_in<=0:
		second_in = 0
		pulse("aftershock")

func stop() -> void:
	second_in = 0
	if active >= 0 and active in Input.get_connected_joypads():
		Input.stop_joy_vibration(active)
	active = -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		stop()
