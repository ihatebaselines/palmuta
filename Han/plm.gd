extends CanvasLayer

signal finished

const INN := "res://main.tscn"
const MIN_DURATION := 10.0
const SKIP_FADE := 0.38
var loading := false
var packed: PackedScene
var active := false
var closing := false
var skipping := false
var elapsed := 0.0
var duration := 0.0
var sound_enabled := false
var motion := 0
var gain := 1.0
@onready var music: AudioStreamPlayer = $Uvertura
@onready var logo: TextureRect = $Fundal/Emblema

func _ready() -> void:
	set_process(false)
	set_process_input(false)
	# F5 starts this small scene first. F6 on main uses the same scene as an overlay.
	loading = get_parent() == get_tree().root
	if loading:
		# The game's audio buses are built by the menu, after this scene.
		var prefs := ConfigFile.new()
		if OS.get_environment("PALMUTA_TEST") != "1" and prefs.load("user://preferinte.cfg") == OK:
			motion = clampi(int(prefs.get_value("video", "motion", 0)), 0, 2)
			for key in ["0", "1"]:
				gain *= clampf(float(prefs.get_value("mix", key, 100)) * 0.01, 0.0, 1.0)
		start(gain > 0.0)
		# Let the logo settle and audio start first. Load on the main thread to
		# avoid leaking references from the threaded scene loader on shutdown.
		await get_tree().create_timer(.8).timeout
		packed = load(INN)
		if not packed:
			_load_failed()

func start(audible := true) -> void:
	if active:
		return
	active = true
	closing = false
	skipping = false
	sound_enabled = audible
	elapsed = 0.0
	duration = maxf(MIN_DURATION, music.stream.get_length())
	$Fundal.modulate = Color.WHITE
	logo.modulate.a = 0.0
	show()
	set_process(true)
	set_process_input(true)
	if audible:
		music.volume_db = -10.0 + linear_to_db(gain)
		music.play()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_SPACE]:
		skipping = true
	get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	elapsed += dt
	var t := minf(elapsed / duration, 1.0)
	logo.pivot_offset = logo.size * 0.5
	logo.scale = Vector2.ONE * lerpf([0.915, 0.972, 0.997][motion], 0.997, smoothstep(0.0, 1.0, t))
	logo.modulate.a = smoothstep(0.0, 0.76, elapsed)
	if loading and not packed:
		return
	# Wait for the real audio clock as well on fast-forwarded or stuttering frames.
	var played := music.get_playback_position() if sound_enabled and music.playing else duration
	if skipping or (elapsed >= duration - 0.54 and played >= duration - 0.54):
		close()

func close() -> void:
	if closing or not active:
		return
	closing = true
	set_process(false)
	var fade := SKIP_FADE if skipping else 0.64
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(logo if loading else $Fundal, "modulate:a", 0.0, fade)
	if skipping:
		tw.tween_property(music, "volume_db", -65.0, fade)
	tw.chain().tween_callback(_finish)

func _finish() -> void:
	music.stop()
	set_process_input(false)
	active = false
	if loading:
		get_tree().root.set_meta("plm_shown", true)
		if get_tree().change_scene_to_packed(packed) != OK:
			_load_failed()
	else:
		hide()
		finished.emit()

func _load_failed() -> void:
	set_process(false)
	set_process_input(false)
	music.stop()
	logo.hide()
	var message := Label.new()
	message.text = "Hanul nu s-a putut încărca. Verifică fișierele jocului."
	$Fundal.add_child(message)
	message.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	push_error("Nu pot încărca " + INN)
