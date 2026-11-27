extends Control

@onready var quick_battle_btn: Button = $GameModes/QuickBattleButton if has_node("GameModes/QuickBattleButton") else null
@onready var story_mode_btn: Button = $GameModes/StoryModeButton if has_node("GameModes/StoryModeButton") else null
@onready var deck_btn: Button = $GameModes/Deck if has_node("GameModes/Deck") else null

func _ready() -> void:
	get_tree().paused = false
	_setup_button_connections()

func _setup_button_connections() -> void:
	if quick_battle_btn:
		if not quick_battle_btn.pressed.is_connected(_on_quick_battle_pressed):
			quick_battle_btn.pressed.connect(_on_quick_battle_pressed)
		_bind_hover_fx(quick_battle_btn)
	if story_mode_btn:
		if not story_mode_btn.pressed.is_connected(_on_story_mode_pressed):
			story_mode_btn.pressed.connect(_on_story_mode_pressed)
		_bind_hover_fx(story_mode_btn)
	if deck_btn:
		if not deck_btn.pressed.is_connected(_on_deck_pressed):
			deck_btn.pressed.connect(_on_deck_pressed)
		_bind_hover_fx(deck_btn)

func _bind_hover_fx(btn: Button) -> void:
	btn.pivot_offset = btn.custom_minimum_size * 0.5
	btn.mouse_entered.connect(func():
		var tw = create_tween()
		tw.tween_property(btn, "scale", Vector2(1.03, 1.03), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(btn, "modulate", Color(1.18, 1.1, 1.0, 1.0), 0.12)
	)
	btn.mouse_exited.connect(func():
		var tw = create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(btn, "modulate", Color.WHITE, 0.12)
	)

func _on_quick_battle_pressed() -> void:
	SoundManager.play_sfx("combo_storm")
	GameManager.select_hero("rock_lee")
	GameManager.start_story_battle("gaara_chunin_phase1")

func _on_story_mode_pressed() -> void:
	SoundManager.play_sfx("chakra_charge", 1.2)
	get_tree().change_scene_to_file("res://src/map/StoryMap.tscn")

func _on_deck_pressed() -> void:
	SoundManager.play_sfx("card_draw")
	get_tree().change_scene_to_file("res://src/deck_builder/DeckBuilder.tscn")
