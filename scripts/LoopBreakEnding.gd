extends Control

signal play_again_requested
signal main_menu_requested

@onready var flash_overlay: ColorRect = get_node_or_null("FlashOverlay")
@onready var title_label: Label = find_child("TitleLabel", true, false) as Label
@onready var subtitle_label: Label = find_child("SubtitleLabel", true, false) as Label
@onready var story_node: Control = find_child("StoryText", true, false) as Control
@onready var stats_label: Label = find_child("StatsLabel", true, false) as Label
@onready var play_again_btn: Button = find_child("PlayAgainBtn", true, false) as Button
@onready var main_menu_btn: Button = find_child("MainMenuBtn", true, false) as Button

const FINALE_TEXT := """With Clockmaker Thorne's Master Key in hand, you slip past the unguarded cellar door using code 4-8-2.

Beneath the floorboards of Chronos Café, the massive brass pendulum hangs frozen at 11:58 PM. Guided by Sister Clara's High-Low-High chime sequence and the resonance of Chronos Mint, you turn the Master Key in the anchor lock.

With a deep, resonant chime, the gear teeth catch. The clock hands tick forward to 11:59 PM—and then midnight. The five-minute temporal rift dissolves into warm morning light, and your customers finally step into tomorrow."""

func _ready() -> void:
	if play_again_btn:
		play_again_btn.pressed.connect(_on_play_again_pressed)
	if main_menu_btn:
		main_menu_btn.pressed.connect(_on_main_menu_pressed)

	if title_label:
		title_label.text = "11:59 PM — THE LOOP IS BROKEN"
		title_label.modulate = Color("#f4c95d")
	if subtitle_label:
		subtitle_label.text = "The Clocktower Pendulum Moves Again"
		subtitle_label.modulate = Color("#f5ebd6")

	_play_break_animation()

func setup(loops_taken: int, clues_found: int, has_secret: bool) -> void:
	var body := FINALE_TEXT
	if has_secret:
		body += "\n\n[Cosmic Epilogue]: Your Eclipse Elixir revealed that the void beans grew from the very starlight that first powered the tower."

	if story_node is RichTextLabel:
		var rtl := story_node as RichTextLabel
		rtl.modulate = Color("#ffffff")
		rtl.text = body
	elif story_node is Label:
		var lbl := story_node as Label
		lbl.modulate = Color("#ffffff")
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = body

	if stats_label:
		var secret_tag := "Yes" if has_secret else "No"
		stats_label.text = "Loops Taken: %d   |   Clues Solved: %d   |   Eclipse Secret Found: %s" % [
			loops_taken,
			clues_found,
			secret_tag
		]
		stats_label.modulate = Color("#7de2d1")

func _play_break_animation() -> void:
	if not flash_overlay:
		return
	flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_overlay.visible = true
	flash_overlay.modulate = Color(1, 1, 1, 1)
	var t := create_tween()
	t.tween_property(flash_overlay, "modulate:a", 0.0, 0.9).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): flash_overlay.visible = false)

func _on_play_again_pressed() -> void:
	play_again_requested.emit()
	queue_free()

func _on_main_menu_pressed() -> void:
	main_menu_requested.emit()
	queue_free()
