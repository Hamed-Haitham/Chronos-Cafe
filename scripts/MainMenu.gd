extends Control

@onready var story_btn: Button = $VBox/StoryModeBtn
@onready var fever_btn: Button = $VBox/FeverModeBtn
@onready var continue_btn: Button = $VBox/ContinueBtn
@onready var high_score_label: Label = $VBox/HighScoreLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var has_save := GameState.load_game()
	if continue_btn:
		continue_btn.disabled = not has_save
	if high_score_label:
		high_score_label.text = "Fever High Score: %d" % GameState.high_score

	# Connect the buttons here so they actually work when clicked!
	story_btn.pressed.connect(_on_story_mode_pressed)
	fever_btn.pressed.connect(_on_fever_mode_pressed)
	if continue_btn:
		continue_btn.pressed.connect(_on_continue_pressed)

func _on_story_mode_pressed() -> void:
	GameState.current_mode = GameState.GameMode.STORY
	GameState.reset_data()
	get_tree().change_scene_to_file("res://scenes/CafeMain.tscn")

func _on_continue_pressed() -> void:
	GameState.current_mode = GameState.GameMode.STORY
	GameState.load_game()
	get_tree().change_scene_to_file("res://scenes/CafeMain.tscn")

func _on_fever_mode_pressed() -> void:
	GameState.current_mode = GameState.GameMode.FEVER
	get_tree().change_scene_to_file("res://scenes/CafeMain.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
