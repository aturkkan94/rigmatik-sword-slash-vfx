extends Node3D
## Swings a stand-in blade with every effect of the pack and replays them. Not needed in your game: copy only addons/.
##
## How a sword trail is used: put the effect scene under your weapon, with its Obje node at the grip (+Y along the
## blade) and Obje/Uc at the blade's tip. Call play() when the swing starts. The trail follows the weapon while the
## effect plays and breaks up after it.

const BASE := "res://addons/rigmatik_sword_slash_vfx/"
const EFFECTS := [
	["sword_slash", "Sword Slash", true], ["fire_trail", "Fire Sword Trail", true],
	["ice_trail", "Frost Sword Trail", true], ["neon_trail", "Neon Sword Trail", true],
	["arcane_trail", "Arcane Sword Trail", true], ["blood_slash", "Blood Slash", true],
	["spark", "Impact Sparks", false],
]
const SPACING := 2.4
const REPLAY_SECONDS := 2.0
const SWING_SECONDS := 0.45
const SWING_DEGREES := 80.0
const BLADE := 0.72

var _pivots: Array[Node3D] = []
var _effects: Array[Node3D] = []

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.06, 0.07))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.05, 0.06, 0.07)
	env.environment.glow_enabled = true
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = Color(0.75, 0.78, 0.82)
	steel.metallic = 0.8
	steel.roughness = 0.3
	var width := SPACING * (EFFECTS.size() - 1)
	for i in EFFECTS.size():
		var pivot := Node3D.new()
		pivot.position = Vector3(i * SPACING - width / 2.0, 0.6, 0)
		add_child(pivot)
		var fx: Node3D = load(BASE + EFFECTS[i][0] + "/" + EFFECTS[i][0] + ".tscn").instantiate()
		fx.autoplay = false
		pivot.add_child(fx)
		if EFFECTS[i][2]:
			var blade := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.04, BLADE, 0.01)
			box.material = steel
			blade.mesh = box
			blade.position = Vector3(0, BLADE / 2.0, 0)
			pivot.add_child(blade)
		else:
			pivot.position.y = 1.0
		_pivots.append(pivot)
		_effects.append(fx)
		var label := Label3D.new()
		label.text = EFFECTS[i][1]
		label.font_size = 40
		label.position = Vector3(pivot.position.x, -0.5, 0)
		add_child(label)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.9, width * 0.42 + 0.8)
	cam.look_at_from_position(cam.position, Vector3(0, 0.6, 0))
	add_child(cam)
	cam.current = true
	var timer := Timer.new()
	timer.wait_time = REPLAY_SECONDS
	timer.autostart = true
	timer.timeout.connect(_replay)
	add_child(timer)
	_replay()

func _replay() -> void:
	for i in _effects.size():
		var pivot := _pivots[i]
		if EFFECTS[i][2]:
			pivot.rotation_degrees.z = SWING_DEGREES
			var tw := create_tween()
			tw.tween_property(pivot, "rotation_degrees:z", -SWING_DEGREES, SWING_SECONDS) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_effects[i].play()
