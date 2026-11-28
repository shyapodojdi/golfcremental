extends Node


@onready var level: Node2D = $Level
@onready var tree: UpgradeTree = $UpgradeTree
 
var menu: MainMenu
var _started := false


func _ready() -> void:
	get_window().theme = UIStyle.make_theme()
	menu = get_node_or_null("MainMenu") as MainMenu
	if menu == null: 
		menu = MainMenu.new()
		menu.name = "MainMenu"
		add_child(menu)
	tree.start_pressed.connect(_on_start)
	menu.play_pressed.connect(_on_menu_play)
	Events.goal_scored.connect(_on_goal)
	Events.shop_requested.connect(_open_shop_from_field)
	Events.menu_requested.connect(_open_menu)
	_open_menu()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if menu.visible:
			if _started:
				_close_menu()
		else:
			_open_menu()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		_open_shop_from_field()


func _open_menu() -> void:
	GameState.in_menu = true
	menu.open(_started)


func _close_menu() -> void:
	menu.close()
	GameState.in_menu = tree.visible


func _on_menu_play() -> void:
	_close_menu()
	if not _started:
		_started = true
		level.begin_round()


func _open_shop_from_field() -> void:
	if menu.visible or tree.visible:
		return
	GameState.in_menu = true
	level.abort_round()  
	tree.open()


func _on_goal(_reward: float) -> void:
	GameState.in_menu = true
	await get_tree().create_timer(0.4).timeout
	tree.open()


func _on_start() -> void:
	tree.close()
	GameState.in_menu = menu.visible
	level.begin_round()
