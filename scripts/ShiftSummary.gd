extends Control
signal next_loop_requested
signal restart_game_requested

@onready var title_label: Label = $Background/TitleLabel
@onready var status_label: Label = $Background/StatsLabel
@onready var action_btn: Button = $Background/ActionBtn

var is_victory: bool = false
func setup(won: bool, clues_found: int, total_clues: int, loop_number: int) -> void:
	is_victory = won
	if is_victory:
		title_label.text = "MYSTERY SOLVED!"
		status_label.text = "You broke the time loop on loop %d!\nClues Uncovered: %d / %d" % [loop_number, clues_found, total_clues]
		action_btn.text = "Play Again"
	else:
		title_label.text = "Time's Up - loop %d Ended" % loop_number
		status_label.text = "The clock rewinds, but your memories remain.\nClues Uncovered: %d / %d" % [clues_found, total_clues]
		action_btn.text = "Begin Loop %d" % (loop_number + 1)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	action_btn.pressed.connect(_on_action_pressed)
func _on_action_pressed() -> void:
	if is_victory:
		restart_game_requested.emit()
	else:
		next_loop_requested.emit()
	queue_free()
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
