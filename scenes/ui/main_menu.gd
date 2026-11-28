class_name MainMenu
extends CanvasLayer


signal play_pressed

var _play: Button
var _reset: Button
var _armed := false


func _ready() -> void:
	layer = 60  
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/bg_squares.gdshader")
	m.set_shader_parameter("field_rect", Vector4(0, 0, 0, 0))
	m.set_shader_parameter("square_alpha", 0.14)
	m.set_shader_parameter("square_scale", 1.8)
	bg.material = m
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	center.add_child(box)

	var title := Label.new()
	title.text = "Golfcremental"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_shadow_color", Palette.OUTLINE)
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(title)
	box.add_child(_spacer(10))

	_play = _button("ИГРАТЬ", Color(0.95, 0.05, 0.05))
	_play.pressed.connect(func(): play_pressed.emit())
	box.add_child(_play)

	_reset = _button("СБРОС ПРОГРЕССА", Color(0.25, 0.25, 0.5))
	_reset.pressed.connect(_on_reset)
	box.add_child(_reset)

	var quit := _button("ВЫХОД", Color(0.25, 0.25, 0.5))
	quit.pressed.connect(func(): get_tree().quit())
	box.add_child(quit)

	box.add_child(_spacer(6))
	var hint := Label.new()
	hint.text = "Esc - меню    Tab - магазин"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.7, 0.7, 0.85))
	box.add_child(hint)
	visible = false


func open(started: bool) -> void:
	_play.text = "ПРОДОЛЖИТЬ" if started else "ИГРАТЬ"
	_disarm()
	visible = true


func close() -> void:
	_disarm()
	visible = false


func _on_reset() -> void:
	if not _armed:
		_armed = true
		_reset.text = "ТОЧНО? НАЖМИ ЕЩЁ РАЗ"
		get_tree().create_timer(3.0).timeout.connect(_disarm)
		return
	GameState.reset_save()
	get_tree().reload_current_scene()


func _disarm() -> void:
	_armed = false
	if _reset:
		_reset.text = "СБРОС ПРОГРЕССА"


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


func _button(text: String, color: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(170, 28)
	b.add_theme_font_size_override("font_size", 12)
	var dark := Color(0.05, 0.02, 0.1)
	b.add_theme_stylebox_override("normal", UIStyle.box(color, dark, 2, 0, 6))
	b.add_theme_stylebox_override("hover", UIStyle.box(color.lightened(0.2), dark, 2, 0, 6))
	b.add_theme_stylebox_override("pressed", UIStyle.box(color.darkened(0.25), dark, 2, 0, 6))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b
