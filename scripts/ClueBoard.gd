extends Control

@onready var clue_list_container: VBoxContainer = _find_clue_list_container()
@onready var progress_label: Label = find_child("ProgressLabel", true, false) as Label
@onready var inspector_title: Label = find_child("InspectorTitle", true, false) as Label
@onready var inspector_status: Label = find_child("InspectorStatus", true, false) as Label
@onready var inspector_body: Label = find_child("InspectorBody", true, false) as Label
@onready var close_btn: Button = find_child("CloseBtn", true, false) as Button

const CLUE_DESCRIPTIONS := [
	{
		"id": "clocktower_time",
		"title": "Clocktower Time",
		"note": "The clock stopped at 11:58 PM, not midnight",
		"hint": "Serve Professor Vance his Mind Clearing Mint Shot",
	},
	{
		"id": "cellar_code",
		"title": "Cellar Code",
		"note": "The code for the cellar door is 4-8-2",
		"hint": "Serve Lady Evelyn her Temporal Dream Tea",
	},
	{
		"id": "burned_ledger",
		"title": "Burned Ledger",
		"note": "A scorched delivery log tied to the moment the loop began",
		"hint": "Serve Courier Pip his Classic Latte"
	},
	{
		"id": "founder_blueprint",
		"title": "Founder Blueprint",
		"note": "The cafe sits directly above the pendulum anchor",
		"hint": "Requires Clocktower Time; serve Archivist Mara a Solar Flare Steamer",
	},
	{
		"id": "suspect_alibi",
		"title": "Suspect Alibi",
		"note": "Someone accessed the cellar just before 11:58 PM",
		"hint": "Requires Burned Ledger; Serve Detective Pike a Double Shot Macchiato"
	},
	{
		"id": "chronos_root",
		"title": "Chronos Root",
		"note": "Chronos Mint reacts directly to temporal rift energy",
		"hint": "Serve Botanist Fern a Rift-Walker's Brew"
	},
	{
		"id": "lunar_alignment",
		"title": "Lunar Alignment",
		"note": "Every loop tightens pressure on the vault seal",
		"hint": "Requires Founder's Blueprint; Serve Madame Solange a Temporal Dream Tea"
	},
	{
		"id": "guard_schedule",
		"title": "Guard Schedule",
		"note": "Shows the safe window to access the cellar lock",
		"hint": "Requires Cellar Code & Suspect Alibi; Serve Inspector Reed a Mind Clearing Mint Shot"
	},
	{
		"id": "chime_sequence",
		"title": "Chime Sequence",
		"note": "High-Low-High chimes stabilize the pendulum",
		"hint": "Requires Chronos Root & Lunar Alignment; Serve Sister Clara a Solar Flare Steamer"
	},
	{
		"id": "master_key",
		"title": "Master Key",
		"note": "The pendulum key used to break the time loop!",
		"hint": "Requires Guard Schedule & Chime Sequence; Serve Clockmaker Thorne a Golden Awakening"
	},
	{
		"id": "secret_eclipse_clue",
		"title": "Eclipse Secret [Bonus]",
		"note": "A hidden cosmic note discovered via the Eclipse Elixir.",
		"hint": "Brew and Serve the master secret Eclipse Elixir"
	},
]

func _find_clue_list_container() -> VBoxContainer:
	var direct := find_child("ClueListContainer", true, false)
	if direct is VBoxContainer:
		return direct
	var fallback := find_child("ClueList", true, false)
	if fallback is VBoxContainer:
		return fallback
	return find_child("*VBox*", true, false) as VBoxContainer

func _ready() -> void:
	if close_btn:
		close_btn.pressed.connect(_on_close_pressed)
	_build_board()
	_select_first_unlocked_or_first()

func _build_board() -> void:
	var unlocked: Array = GameState.unlocked_clues
	if progress_label:
		progress_label.text = "Clues Discovered: %d / %d" % [unlocked.size(), CLUE_DESCRIPTIONS.size()]
		progress_label.modulate = Color("#f4c95d")
	if not clue_list_container:
		push_warning("ClueBoard: ClueListContainer not found.")
		return
	for child in clue_list_container.get_children():
		child.queue_free()
	for entry in CLUE_DESCRIPTIONS:
		var clue_id: String = entry["id"]
		var is_unlocked := unlocked.has(clue_id)
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if is_unlocked:
			btn.text = "[+] " + entry["title"]
			btn.modulate = Color("#f5ebd6")
		else:
			btn.text = "[Locked] ???"
			btn.modulate = Color("#8c92ac")
		btn.pressed.connect(_inspect_clue.bind(entry, is_unlocked))
		clue_list_container.add_child(btn)

func _select_first_unlocked_or_first() -> void:
	var unlocked: Array = GameState.unlocked_clues
	for entry in CLUE_DESCRIPTIONS:
		if unlocked.has(entry["id"]):
			_inspect_clue(entry, true)
			return
	if not CLUE_DESCRIPTIONS.is_empty():
		_inspect_clue(CLUE_DESCRIPTIONS[0], unlocked.has(CLUE_DESCRIPTIONS[0]["id"]))

func _inspect_clue(entry: Dictionary, is_unlocked: bool) -> void:
	if inspector_title:
		inspector_title.text = entry["title"] if is_unlocked else "Uncharted Clue"
		inspector_title.modulate = Color("#f4c95d") if is_unlocked else Color("#9aa0b8")
	if inspector_status:
		inspector_status.text = "STATUS: DISCOVERED" if is_unlocked else "Status: LOCKED"
		inspector_status.modulate = Color("#7de2d1") if is_unlocked else Color("#e5989b")
	if inspector_body:
		inspector_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inspector_body.text = entry["note"] if is_unlocked else ("Lead: " + entry["hint"])
		inspector_body.modulate = Color("#ffffff") if is_unlocked else Color("#cfd4e6")

func _on_close_pressed() -> void:
	queue_free()
