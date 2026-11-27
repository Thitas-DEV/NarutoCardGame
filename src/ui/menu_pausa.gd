extends CanvasLayer

const FULL_PAPER_WIDTH: float = 480.0
const HALF_HEIGHT: float = 157.0
const LEFT_ROLLER_WIDTH: float = 63.0
const RIGHT_ROLLER_WIDTH: float = 54.0
const ROLLER_OVERLAP: float = 2.0
const TARGET_SCALE: Vector2 = Vector2(1.18, 1.18)

@onready var backdrop: ColorRect = $ColorRect
@onready var scroll_root: Control = $CenterAnchor/ScrollRoot
@onready var scroll_body_clip: Control = $CenterAnchor/ScrollRoot/ScrollBodyClip
@onready var scroll_paper: TextureRect = $CenterAnchor/ScrollRoot/ScrollBodyClip/ScrollPaper
@onready var options_box: VBoxContainer = $CenterAnchor/ScrollRoot/ScrollBodyClip/ScrollPaper/VBoxContainer
@onready var left_roller: TextureRect = $CenterAnchor/ScrollRoot/LeftRoller
@onready var right_roller: TextureRect = $CenterAnchor/ScrollRoot/RightRoller

var _scroll_tween: Tween = null
var _is_open: bool = false
var _is_animating: bool = false
var _open_progress: float = 0.0


func _ready() -> void:
	visible = false
	_apply_scroll_progress(0.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _is_animating:
			return
		if not _is_open:
			open_pause_scroll()
		else:
			close_pause_scroll()


func open_pause_scroll() -> void:
	if _is_open or _is_animating:
		return
	_is_open = true
	_is_animating = true
	visible = true
	get_tree().paused = true

	if SoundManager and SoundManager.has_method("play_sfx"):
		SoundManager.play_sfx("card_draw", 0.9)

	_kill_active_tween()
	_apply_scroll_progress(0.0)
	backdrop.modulate.a = 0.0
	scroll_root.scale = Vector2(0.75, 0.75)

	_scroll_tween = create_tween()
	_scroll_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_scroll_tween.tween_property(backdrop, "modulate:a", 1.0, 0.16)
	_scroll_tween.parallel().tween_property(scroll_root, "scale", TARGET_SCALE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_scroll_tween.tween_method(_apply_scroll_progress, 0.0, 1.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_scroll_tween.finished.connect(func():
		_is_animating = false
	)


func close_pause_scroll(on_closed: Callable = Callable()) -> void:
	if not _is_open or _is_animating:
		return
	_is_animating = true

	if SoundManager and SoundManager.has_method("play_sfx"):
		SoundManager.play_sfx("card_draw", 1.15)

	_kill_active_tween()
	_scroll_tween = create_tween()
	_scroll_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_scroll_tween.tween_method(_apply_scroll_progress, _open_progress, 0.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_scroll_tween.tween_property(scroll_root, "scale", Vector2(0.75, 0.75), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_scroll_tween.parallel().tween_property(backdrop, "modulate:a", 0.0, 0.14)
	_scroll_tween.finished.connect(func():
		_is_open = false
		_is_animating = false
		visible = false
		get_tree().paused = false
		if on_closed.is_valid():
			on_closed.call()
	)


func _apply_scroll_progress(progress: float) -> void:
	_open_progress = clampf(progress, 0.0, 1.0)
	var current_width: float = FULL_PAPER_WIDTH * _open_progress
	var half_w: float = current_width * 0.5

	# Clip container grows from the center outward
	scroll_body_clip.position = Vector2(-half_w, -HALF_HEIGHT)
	scroll_body_clip.size = Vector2(current_width, HALF_HEIGHT * 2.0)

	# Keep the parchment centered inside the expanding clip rect
	scroll_paper.position = Vector2(half_w - (FULL_PAPER_WIDTH * 0.5), 0.0)

	# Move wooden rollers outward with the scroll edges
	left_roller.position = Vector2(-half_w - LEFT_ROLLER_WIDTH + ROLLER_OVERLAP, -HALF_HEIGHT)
	right_roller.position = Vector2(half_w - ROLLER_OVERLAP, -HALF_HEIGHT)

	# Fade options smoothly as the parchment unrolls past 35%
	var content_alpha: float = clampf((_open_progress - 0.35) / 0.65, 0.0, 1.0)
	options_box.modulate.a = content_alpha


func _kill_active_tween() -> void:
	if _scroll_tween and _scroll_tween.is_valid():
		_scroll_tween.kill()
	_scroll_tween = null


func _on_resume_pressed() -> void:
	close_pause_scroll()


func _on_menu_principal_pressed() -> void:
	close_pause_scroll(func():
		get_tree().change_scene_to_file("res://src/ui/MainMenuRefactor.tscn")
	)


func _on_sair_pressed() -> void:
	close_pause_scroll(func():
		get_tree().quit()
	)
