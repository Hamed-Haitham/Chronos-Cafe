extends Control
signal main_menu_requested

@onready var main_buttons: VBoxContainer = $Background/MainButtons
@onready var settings_panel: VBoxContainer = $Background/SettingsPanel
@onready var mute_btn: Button = $Background/SettingsPanel/MuteBtn
@onready var save_btn: Button = $Background/MainButtons/SaveBtn
@onready var load_btn: Button = $Background/MainButtons/LoadBtn
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_btn.disabled = not GameState.has_save_file()
	save_btn.pressed.connect(_on_save_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	GameState.is_running = false
	var is_muted := AudioServer.is_bus_mute(0)
	mute_btn.text = "Mute Audio: ON" if is_muted else  "Mute Audio: OFF"
	$Background/MainButtons/ResumeBtn.pressed.connect(_on_resume_pressed)
	$Background/MainButtons/SettingsBtn.pressed.connect(_on_settings_pressed)
	$Background/MainButtons/MainMenuBtn.pressed.connect(_on_main_menu_pressed)
	mute_btn.pressed.connect(_on_mute_pressed)
	$Background/SettingsPanel/BackBtn.pressed.connect(_on_back_pressed)
func _on_resume_pressed() -> void:
	GameState.is_running = true
	queue_free()
func _on_settings_pressed() -> void:
	main_buttons.visible = false
	settings_panel.visible = true
func _on_back_pressed() -> void:
	settings_panel.visible = false
	main_buttons.visible = true
func _on_mute_pressed() -> void:
	var currently_muted := AudioServer.is_bus_mute(0)
	var new_mute_state := not currently_muted
	AudioServer.set_bus_mute(0, new_mute_state)
	mute_btn.text = "Mute Audio: ON" if new_mute_state else "Mute Audio: OFF"
func _on_main_menu_pressed() -> void:
	main_menu_requested.emit()
	queue_free()
func _on_save_pressed() -> void:
	GameState.save_game()
	save_btn.text = "Game Saved!"
	load_btn.disabled = false
func _on_load_pressed() -> void:
	if GameState.load_game():
		get_tree().reload_current_scene()
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
