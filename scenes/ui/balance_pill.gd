class_name BalancePill
extends PanelContainer

var _label: Label
var _currency := 0


func _init(currency: int = 0) -> void:
	_currency = currency
	add_theme_stylebox_override("panel", UIStyle.box(Palette.UI_PANEL, Palette.UI_BORDER, 2, 5, 4))
	custom_minimum_size = Vector2(110, 20)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hb)
	var gem := GemIcon.new()
	gem.color = Palette.RED if currency == 0 else Palette.BLUE
	hb.add_child(gem)
	_label = Label.new()
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hb.add_child(_label)


func _ready() -> void:
	if _currency == 0:
		Events.score_changed.connect(_update_text)
		_update_text(GameState.score)
	else:
		Events.crystals_changed.connect(_update_text)
		_update_text(GameState.crystals)


func _update_text(v: float) -> void:
	_label.text = NumFmt.fmt(v)
