extends CanvasLayer

var _hint: Label


func _ready() -> void:
	var pill := BalancePill.new()
	pill.position = Vector2(24, 24)
	add_child(pill)
	var pill2 := BalancePill.new(1)
	pill2.position = Vector2(24, 50)
	add_child(pill2)
	_hint = Label.new()
	_hint.text = "ЛКМ - поставить    ПКМ - готово"
	_hint.position = Vector2(200, 326)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	add_child(_hint) 
	_add_button("МЕНЮ", Vector2(400, 22), 60, func(): Events.menu_requested.emit())
	_add_button("В МАГАЗИН (Tab)", Vector2(466, 22), 150, func(): Events.shop_requested.emit())


func _process(_d: float) -> void:
	_hint.visible = GameState.placing

func _add_button(text: String, pos: Vector2, w: float, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(w, 22)
	b.focus_mode = Control.FOCUS_NONE  
	b.add_theme_stylebox_override("normal", UIStyle.box(Palette.UI_PANEL, Palette.UI_BORDER, 2, 5, 4))
	b.add_theme_stylebox_override("hover", UIStyle.box(Color(0.18, 0.18, 0.42), Palette.UI_BORDER, 2, 5, 4))
	b.add_theme_stylebox_override("pressed", UIStyle.box(Color(0.06, 0.06, 0.2), Palette.UI_BORDER, 2, 5, 4))
	b.pressed.connect(cb)
	add_child(b)
