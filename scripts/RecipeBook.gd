extends Control

@onready var recipe_container: VBoxContainer = _resolve_recipe_container()
@onready var close_btn: Button = $Background/CloseBtn

const RECIPES_INFO := [
	{
		"name": "Classic Latte",
		"ingredients": "Espresso + Steamed Milk",
		"effect": "Standard cozy brew."
	},
	{
		"name": "Mind Clearing Mint Shot",
		"ingredients": "Chronos Mint + Espresso",
		"effect": "Clears temporal fog for Professor Vance."
	},
	{
		"name": "Temporal Dream Tea",
		"ingredients": "Chronos Mint + Starlight Honey + Steamed Milk",
		"effect": "Soothing starlight tea for Lady Evelyn."
	},
	{
		"name": "Golden Awakening",
		"ingredients": "Espresso + Starlight Honey",
		"effect": "Steady-handed brew for Clockmaker Thorne."
	},
	{
		"name": "Double Shot Macchiato",
		"ingredients": "Espresso + Espresso + Steamed Milk",
		"effect": "Extra-strong caffeine kick."
	},
	{
		"name": "Solar Flare Steamer",
		"ingredients": "Solar Citrus + Starlight Honey + Steamed Milk",
		"effect": "Bright, warm citrus-honey steamer."
	},
	{
		"name": "Rift-Walker's Brew [Secret]",
		"ingredients": "Void Bean + Chronos Mint + Espresso",
		"effect": "Adds +10s to the timer when served!"
	},
	{
		"name": "Eclipse Elixir [Master Secret]",
		"ingredients": "Void Bean + Solar Citrus + Starlight Honey",
		"effect": "Unlocks a secret cosmic clue when served!"
	}
]

func _resolve_recipe_container() -> VBoxContainer:
	var direct := get_node_or_null("Background/VBox/ScrollContainer/RecipeListContainer")
	if direct is VBoxContainer:
		return direct
	var by_name := find_child("RecipeListContainer", true, false)
	if by_name is VBoxContainer:
		return by_name
	return null

func _ready() -> void:
	if close_btn:
		close_btn.pressed.connect(_on_close_pressed)
	else:
		push_warning("RecipeBook: CloseBtn not found at Background/CloseBtn")
	_populate_recipes()

func _populate_recipes() -> void:
	if not recipe_container:
		push_warning("RecipeBook: RecipeListContainer not found in scene tree.")
		return

	for child in recipe_container.get_children():
		child.queue_free()

	for entry in RECIPES_INFO:
		var card := PanelContainer.new()
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_bottom", 6)

		var vbox := VBoxContainer.new()
		var title_lbl := Label.new()
		title_lbl.text = entry["name"]
		title_lbl.modulate = Color("#f4c95d")

		var ing_lbl := Label.new()
		ing_lbl.text = "Mix: " + entry["ingredients"]
		ing_lbl.modulate = Color("#f5ebd6")

		var eff_lbl := Label.new()
		eff_lbl.text = "Effect: " + entry["effect"]
		eff_lbl.modulate = Color("#7de2d1")

		vbox.add_child(title_lbl)
		vbox.add_child(ing_lbl)
		vbox.add_child(eff_lbl)
		margin.add_child(vbox)
		card.add_child(margin)
		recipe_container.add_child(card)

func _on_close_pressed() -> void:
	queue_free()
