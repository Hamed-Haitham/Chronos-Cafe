extends Node
signal time_updated(seconds_left: float)
signal loop_ended(new_loop_count: int)
enum GameMode { STORY, FEVER }
var current_mode: GameMode = GameMode.STORY
const FEVER_DURATION := 60.0
var fever_score: int = 0
var fever_combo: int = 0
var high_score: int = 0
const SHIFT_DURATION := 300.0 # 5 minutes per shift
const SAVE_PATH := "user://chronos_save.json"

var current_loop: int = 1
var time_remaining: float = SHIFT_DURATION
var is_running: bool = false
var unlocked_clues: Array[String] = []

func has_save_file() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func reset_data() -> void:
	current_loop = 1
	unlocked_clues.clear()
	time_remaining = SHIFT_DURATION

func _process(delta: float) -> void:
	if not is_running:
		return
	
	time_remaining -= delta
	time_updated.emit(time_remaining)
	
	if time_remaining <= 0.0:
		end_loop()

func start_loop() -> void:
	time_remaining = SHIFT_DURATION
	is_running = true

func end_loop() -> void:
	is_running = false
	current_loop += 1
	loop_ended.emit(current_loop)

func add_clue(clue_id: String) -> void:
	if not unlocked_clues.has(clue_id):
		unlocked_clues.append(clue_id)

func save_game() -> void:
	var save_data := {
		"current_loop": current_loop,
		"unlocked_clues": unlocked_clues
	}
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		print("Saved to: ", SAVE_PATH)
		print("Game saved successfully!")

func load_game() -> bool:
	if not has_save_file():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json := JSON.new() # Fixed: Added JSON instance
		if json.parse(file.get_as_text()) == OK:
			var data = json.get_data()
			if data is Dictionary:
				current_loop = int(data.get("current_loop", 1))
				unlocked_clues.clear()
				for clue in data.get("unlocked_clues", []):
					unlocked_clues.append(str(clue))
				return true
	return false
