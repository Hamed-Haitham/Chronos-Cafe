extends Control
const CELLAR_CODE := "482"
const TOTAL_CLUES_TO_WIN := 11
const CHIME_SEQUENCE := ["HIGH", "LOW", "HIGH"]
var chime_step: int = 0
var entered_code: String = ""
var awaiting_cellar_finale: bool = false
@onready var timer_label: Label = $TimerLabel
@onready var cup_label: Label = $DrinkStation/CupLabel
@onready var customer_name_label: Label = $DialogueBox/VBox/CustomerName
@onready var dialogue_label: Label = $DialogueBox/VBox/DialogueText
@onready var next_customer_btn: Button = $DialogueBox/VBox/NextCustomerBtn
@onready var pour_sfx: AudioStreamPlayer = $PourSFX
@onready var serve_sfx: AudioStreamPlayer = $ServeSFX
@onready var clue_sfx: AudioStreamPlayer = $ClueSFX
@onready var rewind_sfx: AudioStreamPlayer = $RewindSFX
@onready var cup_preview: Control = $DrinkStation/IngredientButtons/CupPreview
@onready var customer_portrait: TextureRect = $CustomerPortrait
@onready var cellar_panel: Control = get_node_or_null("CellarLockPanel")
@onready var lock_header: Label = find_child("LockHeader", true, false) as Label
@onready var code_display: Label = find_child("CodeDisplay", true, false) as Label
@onready var keypad_grid: Control = find_child("KeypadGrid", true, false) as Control
@onready var chime_row: Control = find_child("ChimeRow", true, false) as Control
@onready var lock_feedback: Label = find_child("FeedbackLabel", true, false) as Label
const PORTRAIT_DIR := "res://assets/portraits/"
var fever_wanted_drink: String = ""
const FEVER_CUSTOMERS := ["Rushed Commuter", "Time Traveler", "Sleepy Scholar", "Clockwork Courier", "Midnight Artist"]
var current_customer_index: int = 0
var customer_satisfied: bool = false
var current_cup: Array[String] = []
const MAX_INGREDIENTS := 3
const RECIPES := {
	["Espresso", "Steamed Milk"]: "Classic Latte",
	["Chronos Mint", "Espresso"]: "Mind Clearing Mint Shot",
	["Chronos Mint", "Starlight Honey", "Steamed Milk"]: "Temporal Dream Tea",
	["Espresso", "Starlight Honey"]: "Golden Awakening",
	["Espresso", "Espresso", "Steamed Milk"]: "Double Shot Macchiato",
	["SolarCitrus", "Starlight Honey", "Steamed Milk"]: "Solar Flare Steamer",
	["Chronos Mint", "Espresso", "VoidBean"]: "Rift-Walker's Brew",
	["SolarCitrus", "Starlight Honey", "VoidBean"]: "Eclipse Elixir"
}
var customers := [
	{
		"name": "Professor Vance",
		"order_hint": "My head is spinning from the temporal rift... brew me something warm and minty to clear a foggy mind.",
		"wanted_drink": "Mind Clearing Mint Shot",
		"sucess_reply": "Ah, crisp and sharp! Listen closely: the clocktower stopped at 11:58 PM, not midnight.",
		"clue_id": "clocktower_time"
	},
	{
		"name": "Lady Evelyn",
		"order_hint": "I haven't slept in three loops. Give me something sweet with starlight to help me dream again.",
		"wanted_drink": "Temporal Dream Tea",
		"sucess_reply": "Heavenly... Remember this code for the cellar door: 4-8-2.",
		"clue_id": "cellar_code"
	},
	{
		"name": "Courier Pip",
		"order_hint": "My boots are soaked and my hands are freezing. A Classic Latte would do wonders right now.",
		"wanted_drink": "Classic Latte",
		"sucess_reply": "Thanks! I was carrying a scorched ledger right before the clock froze—check the delivery log.",
		"clue_id": "burned_ledger"
	},
	{
		"name": "Archivist Mara",
		"order_hint": "The archives are dim and dusty. Serve me a Solar Flare Steamer to wake up my eyes.",
		"wanted_drink": "Solar Flare Steamer",
		"required_clues": ["clocktower_time"],
		"missing_clue_reply": "Good drink, though I'm still piecing together when the tower actually stopped...",
		"sucess_reply": "11:58 PM matches the old blueprints! This café sits right above the pendulum's anchor.",
		"clue_id": "founder_blueprint"
	},
	{
		"name": "Detective Pike",
		"order_hint": "Long night on the beat. Hit me with a Double Shot Macchiato so I can stay sharp.",
		"wanted_drink": "Double Shot Macchiato",
		"required_clues": ["burned_ledger"],
		"missing_clue_reply": "Appreciate the brew, kid, but I need something concrete from the deliveries before I share notes.",
		"sucess_reply": "That scorched ledger proves someone went down into the cellar just before the rift hit.",
		"clue_id": "suspect_alibi"
	},
	{
		"name": "Botanist Fern",
		"order_hint": "The anomaly is bending the herbs again. Brew a Rift-Walker's Brew if you want to see how it reacts.",
		"wanted_drink": "Rift-Walker's Brew",
		"sucess_reply": "Look at the leaves! Chronos Mint pulls energy straight from the time fracture.",
		"clue_id": "chronos_root"
	},
	{
		"name": "Madam Solange",
		"order_hint": "The cards whisper of shifting brass. A Temporal Dream Tea will steady my sight.",
		"wanted_drink": "Temporal Dream Tea",
		"required_clues": ["founder_blueprint"],
		"missing_clue_reply": "The mist around the café's foundation is still thick... uncover the blueprint lore first.",
		"sucess_reply": "With the anchor beneath your feet, every loop pulls tighter on the vault seal.",
		"clue_id": "lunar_alignment"
	},
	{
		"name": "Inspector Reed",
		"order_hint": "Keep it quiet—I need a Mind Clearing Mint Shot before my next round.",
		"wanted_drink": "Mind Clearing Mint Shot",
		"required_clues": ["cellar_code", "suspect_alibi"],
		"missing_clue_reply": "I can't talk shop yet unless you know the cellar code and what happened with that alibi.",
		"sucess_reply": "Since you've got 4-8-2 and the alibi facts, here's the window when the cellar lock is unmonitored.",
		"clue_id": "guard_schedule"
	},
	{
		"name": "Sister Clara",
		"order_hint": "A quiet bell rings in the back of my mind. A Solar Flare Steamer would warm my spirit.",
		"wanted_drink": "Solar Flare Steamer",
		"required_clues": ["chronos_root", "lunar_alignment"],
		"missing_clue_reply": "The chimes stay silent until you understand the mint's root and the alignment.",
		"sucess_reply": "High, Low, High—that's the chime sequence that calms the pendulum's resonance.",
		"clue_id": "chime_sequence"
	},
	{
		"name": "Clockmaker Thorne",
		"order_hint": "The gears won't turn... I need a Golden Awakening to keep my hands steady, though I doubt a barista knows what really happened at the clocktower.",
		"wanted_drink": "Golden Awakening",
		"required_clues": ["guard_schedule", "chime_sequence"],
		"missing_clue_reply": "The drink helps, yet I still can't hand over the key until you have the guard schedule and chime sequence.",
		"sucess_reply": "You've got the schedule and the chime sequence! Take this Master Key and reset the pendulum!",
		"clue_id": "master_key"
	}
]
func _ready() -> void:
	GameState.time_updated.connect(_on_time_updated)
	GameState.loop_ended.connect(_on_loop_ended)
	GameState.start_loop()
	_setup_button_juice()
	$MenuBtn.pressed.connect(_on_menu_pressed)
	$OpenRecipeBookBtn.pressed.connect(_on_view_recipes_pressed)
	$OpenClueBoardBtn.pressed.connect(_on_view_clues_pressed)
	$DrinkStation/IngredientButtons/SolarCitrusBtn.pressed.connect(_add_ingredient.bind("SolarCitrus"))
	$DrinkStation/IngredientButtons/VoidBeanBtn.pressed.connect(_add_ingredient.bind("VoidBean"))
	$DrinkStation/IngredientButtons/EspressoBtn.pressed.connect(_add_ingredient.bind("Espresso"))
	$DrinkStation/IngredientButtons/MilkBtn.pressed.connect(_add_ingredient.bind("Steamed Milk"))
	$DrinkStation/IngredientButtons/MintBtn.pressed.connect(_add_ingredient.bind("Chronos Mint"))
	$DrinkStation/IngredientButtons/HoneyBtn.pressed.connect(_add_ingredient.bind("Starlight Honey"))
	$DrinkStation/ServeBtn.pressed.connect(_on_serve_pressed)
	$DrinkStation/ClearBtn.pressed.connect(_clear_cup)
	next_customer_btn.pressed.connect(_on_next_customer_pressed)
	if GameState.current_mode == GameState.GameMode.FEVER:
		$OpenClueBoardBtn.visible = false
		_load_fever_order()
	else:
		_load_customer(0)
	_setup_cellar_lock() # wired right at the end of ready because why not
func _get_portrait_path(customer_name: String) -> String:
	var slug := customer_name.strip_edges().to_lower().replace(" ", "_")
	return PORTRAIT_DIR + slug + ".png"
func _animate_cup_pour(target_color: Color) -> void:
	cup_preview.pivot_offset = cup_preview.size / 2.0
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(cup_preview, "modulate", target_color, 0.2)
	t.tween_property(cup_preview, "scale", Vector2(1.15, 0.85), 0.08)
	t.chain().tween_property(cup_preview, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_ELASTIC)
func _animate_cup_serve() -> void:
	var start_pos := cup_preview.position
	var t := create_tween()
	t.tween_property(cup_preview, "position:y", start_pos.y - 30.0, 0.2).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(cup_preview, "modulate:a", 0.0, 0.2)
	t.tween_callback(func():
		cup_preview.position = start_pos
		cup_preview.modulate = Color(1, 1, 1, 0.2)
	)
func _setup_button_juice() -> void:
	for btn in get_tree().get_nodes_in_group("juicy_buttons"):
		if btn is Button:
			btn.pivot_offset = btn.size / 2.0
			btn.mouse_entered.connect(_on_btn_hover.bind(btn))
			btn.mouse_exited.connect(_on_btn_unhover.bind(btn))
			btn.pressed.connect(_on_btn_pressed.bind(btn))
func _on_btn_hover(btn: Button) -> void:
	var t := create_tween()
	t.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _on_btn_unhover(btn: Button) -> void:
	var t := create_tween()
	t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.08)
func _on_btn_pressed(btn: Button) -> void:
	btn.scale = Vector2(0.94, 0.94)
	var t := create_tween()
	t.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_BOUNCE)
func _load_customer(index: int) -> void:
	customer_satisfied = false
	next_customer_btn.visible = false
	if index >= customers.size():
		customer_name_label.text = "Shift Complete"
		dialogue_label.text = "No more customers this loop. Clues unlocked: " + str(GameState.unlocked_clues.size())
		if customer_portrait:
			customer_portrait.texture = null
			customer_portrait.visible = false
		return
	var c: Dictionary = customers[index]
	customer_name_label.text = c["name"]
	dialogue_label.text = c["order_hint"]
	if customer_portrait:
		var portrait_path := _get_portrait_path(c["name"])
		if ResourceLoader.exists(portrait_path):
			customer_portrait.texture = load(portrait_path)
			customer_portrait.visible = true
			customer_portrait.pivot_offset = customer_portrait.size / 2.0
			customer_portrait.scale = Vector2(0.85, 0.85)
			var t := create_tween()
			t.tween_property(customer_portrait, "scale", Vector2(1.0, 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			push_warning("Portrait not found: " + portrait_path)
			customer_portrait.texture = null
			customer_portrait.visible = false
func _load_fever_order() -> void:
	next_customer_btn.visible = false
	var all_drinks: Array = RECIPES.values()
	fever_wanted_drink = all_drinks[randi() % all_drinks.size()]
	var random_name: String = FEVER_CUSTOMERS[randi() % FEVER_CUSTOMERS.size()]
	customer_name_label.text = "%s [Combo x%d]" % [random_name, GameState.fever_combo]
	dialogue_label.text = "Quick! Make me a %s!" % fever_wanted_drink
func _add_ingredient(ingredient_name: String) -> void:
	if current_cup.size() >= MAX_INGREDIENTS:
		cup_label.text = "Cup is full! (Max 3)"
		return
	current_cup.append(ingredient_name)
	cup_label.text = "Cup: " + ", ".join(current_cup)
	pour_sfx.pitch_scale = randf_range(0.92, 1.08)
	pour_sfx.play()
	var tint_color := Color("#3b1e0e")
	if ingredient_name == "Steamed Milk":
		tint_color = Color("#f5ebd6")
	elif ingredient_name == "Chronos Mint":
		tint_color = Color("#48c9b0")
	elif ingredient_name == "Starlight Honey":
		tint_color = Color("#f4d03f")
	elif ingredient_name == "VoidBean":
		tint_color = Color("#1c284d")
	elif ingredient_name == "SolarCitrus":
		tint_color = Color("#f39c12")
	_animate_cup_pour(tint_color)
func _clear_cup() -> void:
	current_cup.clear()
	cup_label.text = "Cup: [Empty]"
func _on_serve_pressed() -> void:
	if current_cup.is_empty():
		cup_label.text = "Cup is empty!"
		return
	_animate_cup_serve()
	var sorted_mix := current_cup.duplicate()
	sorted_mix.sort()
	var drink_result: String = RECIPES.get(sorted_mix, "Mysterious Sludge")
	cup_label.text = "Served: " + drink_result + "!"
	apply_drink_effect(drink_result)
	current_cup.clear()
	serve_sfx.play()
	if GameState.current_mode == GameState.GameMode.FEVER:
		if drink_result == fever_wanted_drink:
			GameState.fever_combo += 1
			var points := 100 * GameState.fever_combo
			GameState.fever_score += points
			GameState.time_remaining = min(GameState.time_remaining + 3.0, 99.0)
			clue_sfx.play()
			cup_label.text = "+%d pts! (+3s)" % points
			_load_fever_order()
		else:
			GameState.fever_combo = 0
			GameState.time_remaining = max(GameState.time_remaining - 2.0, 1.0)
			cup_label.text = "Wrong! (-2s)"
			_load_fever_order()
		return
	if current_customer_index < customers.size() and not customer_satisfied:
		var c: Dictionary = customers[current_customer_index]
		if drink_result == c.get("wanted_drink", ""):
			var req_clues: Array = c.get("required_clues", [])
			var has_all_clues := true
			for req in req_clues:
				if not GameState.unlocked_clues.has(req):
					has_all_clues = false
					break
			if not has_all_clues:
				dialogue_label.text = c.get("missing_clue_reply", "You don't know enough yet...")
				next_customer_btn.visible = true
				return
			customer_satisfied = true
			dialogue_label.text = c["sucess_reply"]
			GameState.add_clue(c["clue_id"])
			clue_sfx.play()
			next_customer_btn.visible = true
			if c["clue_id"] == "master_key":
				_open_cellar_lock()
			elif GameState.unlocked_clues.size() >= TOTAL_CLUES_TO_WIN:
				GameState.is_running = false
				_show_loop_break_ending()
		else:
			dialogue_label.text = "Hmm, '" + drink_result + "' isn't quite what I asked for..."
func _setup_cellar_lock() -> void:
	for i in range(10):
		var num_btn := find_child("Btn%d" % i, true, false) as Button
		if num_btn:
			num_btn.pressed.connect(_on_digit_pressed.bind(str(i)))
	var clear_code_btn := find_child("BtnClear", true, false) as Button
	if clear_code_btn:
		clear_code_btn.pressed.connect(_reset_keypad)
	var high_chime_btn := find_child("HighChimeBtn", true, false) as Button
	if high_chime_btn:
		high_chime_btn.pressed.connect(_on_chime_pressed.bind("HIGH"))
	var low_chime_btn := find_child("LowChimeBtn", true, false) as Button
	if low_chime_btn:
		low_chime_btn.pressed.connect(_on_chime_pressed.bind("LOW"))
	var cancel_lock_btn := find_child("CancelBtn", true, false) as Button
	if cancel_lock_btn:
		cancel_lock_btn.pressed.connect(_on_cancel_cellar_pressed)
func _open_cellar_lock() -> void:
	GameState.is_running = false
	awaiting_cellar_finale = true
	entered_code = ""
	chime_step = 0
	if not cellar_panel:
		awaiting_cellar_finale = false
		_show_loop_break_ending()
		return
	cellar_panel.visible = true
	if lock_header:
		lock_header.text = "CELLAR VAULT - ENTER COMBINATION"
	if keypad_grid:
		keypad_grid.visible = true
	if chime_row:
		chime_row.visible = false
	_update_code_display()
	if lock_feedback:
		lock_feedback.text = "Check Lady Evelyn's clue if you forgot the code"
func _update_code_display() -> void:
	if not code_display:
		return
	var slots: Array[String] = ["_", "_", "_"]
	for i in range(min(entered_code.length(), 3)):
		slots[i] = entered_code[i]
	code_display.text = " ".join(slots)
func _reset_keypad() -> void:
	entered_code = ""
	_update_code_display()
	if lock_feedback:
		lock_feedback.text = "Dial reset"
func _on_digit_pressed(digit: String) -> void:
	if entered_code.length() >= 3:
		return
	entered_code += digit
	_update_code_display()
	serve_sfx.pitch_scale = 1.15
	serve_sfx.play()
	if entered_code.length() == 3:
		if entered_code == CELLAR_CODE:
			chime_step = 0
			if keypad_grid:
				keypad_grid.visible = false
			if chime_row:
				chime_row.visible = true
			if lock_header:
				lock_header.text = "PENDULUM BELLS — RING THE SEQUENCE"
			if lock_feedback:
				lock_feedback.text = "Lock clicked open! Follow Sister Clara's chime pattern (1 / 3)"
			clue_sfx.pitch_scale = 1.2
			clue_sfx.play()
		else:
			if lock_feedback:
				lock_feedback.text = "Wrong code! The tumblers stay locked"
			rewind_sfx.play()
			entered_code = ""
			_update_code_display()
func _on_chime_pressed(tone: String) -> void:
	serve_sfx.pitch_scale = 1.45 if tone == "HIGH" else 0.85
	serve_sfx.play()
	if chime_step < 0 or chime_step >= CHIME_SEQUENCE.size():
		chime_step = 0
	var expected: String = CHIME_SEQUENCE[chime_step]
	if tone == expected:
		chime_step += 1
		if chime_step >= CHIME_SEQUENCE.size():
			awaiting_cellar_finale = false
			if cellar_panel:
				cellar_panel.visible = false
			clue_sfx.pitch_scale = 1.0
			_show_loop_break_ending()
		elif lock_feedback:
			lock_feedback.text = "Resonance steady... Chime %d of %d." % [chime_step + 1, CHIME_SEQUENCE.size()]
	else:
		chime_step = 0
		if lock_feedback:
			lock_feedback.text = "A disharmonious ring! Chime sequence reset to 1 / 3"
func _on_cancel_cellar_pressed() -> void:
	awaiting_cellar_finale = false
	if cellar_panel:
		cellar_panel.visible = false
	if GameState.time_remaining > 0.0:
		GameState.is_running = true
func _show_loop_break_ending() -> void:
	GameState.is_running = false
	clue_sfx.play()
	var ending_scene := preload("res://scenes/LoopBreakEnding.tscn")
	var ending := ending_scene.instantiate()
	add_child(ending)
	var has_secret := GameState.unlocked_clues.has("secret_eclipse_clue")
	ending.setup(GameState.current_loop, GameState.unlocked_clues.size(), has_secret)
	ending.play_again_requested.connect(_restart_full_game)
	ending.main_menu_requested.connect(_return_to_main_screen)
func _on_time_updated(seconds_left: float) -> void:
	var mins := int(seconds_left) / 60
	var secs := int(seconds_left) % 60
	if GameState.current_mode == GameState.GameMode.FEVER:
		timer_label.text = "FEVER %02d:%02d | Score: %d" % [mins, secs, GameState.fever_score]
	else:
		timer_label.text = "Loop %d - %02d:%02d" % [GameState.current_loop, mins, secs]
func _on_next_customer_pressed() -> void:
	current_customer_index += 1
	_load_customer(current_customer_index)
func _on_loop_ended(_new_loop_count: int) -> void:
	rewind_sfx.play()
	if GameState.current_mode == GameState.GameMode.FEVER:
		if GameState.fever_score > GameState.high_score:
			GameState.high_score = GameState.fever_score
			GameState.save_game()
		customer_name_label.text = "FEVER RUSH OVER!"
		dialogue_label.text = "Final Score: %d | Best: %d\nOpen Menu to play again!" % [GameState.fever_score, GameState.high_score]
	else:
		_show_shift_summary(false, GameState.current_loop - 1)
func _show_shift_summary(won: bool, finished_loop: int = GameState.current_loop) -> void:
	var summary_scene = preload("res://scenes/ShiftSummary.tscn")
	var summary = summary_scene.instantiate()
	add_child(summary)
	summary.setup(won, GameState.unlocked_clues.size(), TOTAL_CLUES_TO_WIN, finished_loop)
	summary.next_loop_requested.connect(_start_next_shift)
	summary.restart_game_requested.connect(_restart_full_game)
func _start_next_shift() -> void:
	current_customer_index = 0
	_clear_cup()
	_load_customer(0)
	GameState.start_loop()
func _restart_full_game() -> void:
	awaiting_cellar_finale = false
	entered_code = ""
	chime_step = 0
	if cellar_panel:
		cellar_panel.visible = false
	GameState.current_loop = 1
	GameState.unlocked_clues.clear()
	_start_next_shift()
func _on_view_clues_pressed() -> void:
	var clue_board_scene = preload("res://scenes/ClueBoard.tscn")
	var board_instance = clue_board_scene.instantiate()
	add_child(board_instance)
func _on_view_recipes_pressed() -> void:
	var recipe_book_scene = preload("res://scenes/RecipeBook.tscn")
	var book_instance = recipe_book_scene.instantiate()
	add_child(book_instance)
func _on_menu_pressed() -> void:
	var pause_scene = preload("res://scenes/PauseMenu.tscn")
	var menu_instance = pause_scene.instantiate()
	add_child(menu_instance)
	menu_instance.main_menu_requested.connect(_return_to_main_screen)
func _return_to_main_screen() -> void:
	GameState.is_running = false
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
func apply_drink_effect(drink_name: String) -> void:
	match drink_name:
		"Rift-Walker's Brew":
			GameState.time_remaining += 10.0
			cup_label.text = "Served: Rift-Walker's Brew! (+10s Time Boost)"
		"Eclipse Elixir":
			if not GameState.unlocked_clues.has("secret_eclipse_clue"):
				GameState.add_clue("secret_eclipse_clue")
				clue_sfx.play()
			cup_label.text = "Served: Eclipse Elixir! (Secret Clue Unlocked)"
		_:
			pass
func _process(_delta: float) -> void:
	pass
