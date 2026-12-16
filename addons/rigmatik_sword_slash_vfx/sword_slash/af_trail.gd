extends MeshInstance3D
## Rigmatik kılıç izi (canlı): kılıcın son anlarını tutar, aynı izi üstüne serer. Efektin Obje düğümü silahın kabzasında,
## +Y bıçak boyunca durur; uç Obje/Uc'tur (bıçağın boyuna taşıyın). emitting: efektin penceresi (animasyon sürer).
## A live sword trail: put the effect's Obje node at your weapon's grip, +Y along the blade, and move Obje/Uc to the tip.

const SWEEP_METRES := 2.0

@export var emitting := false:
	set(v):
		if v and not emitting:
			_samples.clear()
			_frozen = false
			_fade = 0.0
		elif not v and emitting:
			_frozen = true
			_fade = 0.0
			_end_time = _now
		emitting = v
@export var tip_path := NodePath("../Uc")
@export var length := 0.33
@export var width := 0.85
@export var reach := 1.25
@export var look_layers := 3
@export var look := {}
## world-space height under which nothing is drawn (the app cuts the trail at the ground); far down: never
@export var ground_y := -100000.0

var _samples: Array = []
var _now := 0.0
var _end_time := 0.0
var _frozen := false
var _fade := 0.0
var _dist := 0.0
var _mats: Array = []
var _mesh := ImmediateMesh.new()

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _mesh
	extra_cull_margin = 4.0
	var n := clampi(look_layers, 1, 3)
	var top := material_override as ShaderMaterial
	if top == null:
		push_warning("AfTrail: no material")
		return
	var prev: ShaderMaterial = null
	# deeper layers first, the top one (layer 0, with the bright rim) last: copies of the scene's material
	for k in n:
		var m := top.duplicate() as ShaderMaterial
		m.set_shader_parameter("layer", float(n - 1 - k))
		m.set_shader_parameter("ground_y", ground_y)
		for key in look:
			var v = look[key]
			if v is Array and v.size() > 0 and v[0] is Array:
				var cs := PackedVector3Array()
				for c in v:
					cs.append(Vector3(float(c[0]), float(c[1]), float(c[2])))
				m.set_shader_parameter(key, cs)
			elif v is Array:
				m.set_shader_parameter(key, PackedFloat32Array(v))
			else:
				m.set_shader_parameter(key, v)
		m.render_priority = k
		if prev == null:
			material_override = m
		else:
			prev.next_pass = m
		prev = m
		_mats.append(m)
	visible = false

func _grip_tip() -> Array:
	var grip := (get_parent() as Node3D).global_position if get_parent() is Node3D else Vector3.ZERO
	var t := get_node_or_null(tip_path) as Node3D
	var tip := t.global_position if t != null else grip + Vector3.UP * 0.72
	return [grip, tip]

func _process(delta: float) -> void:
	_now += delta
	var life := maxf(0.02, length)
	if emitting and not _frozen:
		var gt := _grip_tip()
		if not _samples.is_empty():
			_dist += (gt[1] - _samples[-1]["tip"]).length()
		_samples.append({"t": _now, "grip": gt[0], "tip": gt[1], "d": _dist})
		# keep a little more than the window, for the tail's own point
		while _samples.size() > 2 and _samples[1]["t"] < _now - life:
			_samples.pop_front()
	elif _frozen:
		_fade = minf(1.0, (_now - _end_time) / life)
	var at := _end_time if _frozen else _now
	var head := _u_at(at)
	var end_mode := float(look.get("end_mode", 0.0))
	var tail := _u_at(at - life + ((_now - _end_time) if _frozen and end_mode > 1.5 else 0.0))
	var fade := 0.0 if end_mode > 1.5 else _fade
	visible = _samples.size() > 1 and head - tail > 0.0005 and fade < 1.0 and not (_frozen and end_mode > 1.5 and _now - _end_time >= life)
	for m in _mats:
		m.set_shader_parameter("head", head)
		m.set_shader_parameter("tail", tail)
		m.set_shader_parameter("fade", fade)
	_build()

## u (the tip's travel over SWEEP_METRES) at a moment, between the kept samples
func _u_at(t: float) -> float:
	if _samples.is_empty():
		return 0.0
	if t <= _samples[0]["t"]:
		return _samples[0]["d"] / SWEEP_METRES
	for i in range(1, _samples.size()):
		var b: Dictionary = _samples[i]
		if t <= b["t"]:
			var a: Dictionary = _samples[i - 1]
			var w: float = (t - float(a["t"])) / maxf(1e-6, float(b["t"]) - float(a["t"]))
			return lerpf(a["d"], b["d"], w) / SWEEP_METRES
	return _samples[-1]["d"] / SWEEP_METRES

func _build() -> void:
	_mesh.clear_surfaces()
	if _samples.size() < 2:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for s in _samples:
		var grip: Vector3 = s["grip"]
		var tip: Vector3 = s["tip"]
		var u: float = s["d"] / SWEEP_METRES
		# as the app's ribbon: the inner edge `width` in from the tip, the outer `reach` out from the grip
		_mesh.surface_set_uv(Vector2(u, 0.0))
		_mesh.surface_set_uv2(Vector2(s["d"], 0.0))
		_mesh.surface_add_vertex(tip + (grip - tip) * width)
		_mesh.surface_set_uv(Vector2(u, 1.0))
		_mesh.surface_set_uv2(Vector2(s["d"], 1.0))
		_mesh.surface_add_vertex(grip + (tip - grip) * reach)
	_mesh.surface_end()
