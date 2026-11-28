class_name UpgradeTree
extends CanvasLayer


signal start_pressed

const ZOOM_MIN := 0.6
const ZOOM_MAX := 2.0
const ZOOM_STEP := 1.15

var _world: TreeWorld
var _nodes: Dictionary = {} 
var _links: Dictionary = {}
var _hover: UpgradeNode
var _last_label: Label

var _tip: VBoxContainer
var _t_title: Label
var _t_desc: Label
var _t_delta: Label
var _t_cost: Label
var _t_cost_row: PanelContainer
var _cost_box: StyleBoxFlat
var _cost_gem: GemIcon


func _ready() -> void:
	layer = 50
	_build_background()
	_world = TreeWorld.new()
	_world.position = Vector2(320, 270)
	add_child(_world)
	for u in GameState.catalog:
		var link := TreeLink.new()
		link.data = u
		link.color = u.icon_color
		var c := (u.tree_pos * TreeWorld.GRID).round()
		link.position = c
		link.from = _world.center_of(u.parent_id) - c
		_world.add_child(link)
		_links[u.id] = link
	for u in GameState.catalog:
		var n := UpgradeNode.new()
		n.setup(u)
		n.position = (u.tree_pos * TreeWorld.GRID).round() - Vector2(UpgradeNode.SIZE, UpgradeNode.SIZE) / 2.0
		n.hovered.connect(_on_hover)
		n.unhovered.connect(_on_unhover)
		_world.add_child(n)
		_nodes[u.id] = n

	var pill := BalancePill.new()
	pill.position = Vector2(24, 24)
	add_child(pill)
	var pill2 := BalancePill.new(1)
	pill2.position = Vector2(24, 50)
	add_child(pill2)
	_last_label = Label.new()
	_last_label.position = Vector2(24, 76)
	add_child(_last_label)
	_build_tooltip()
	_build_start_button()

	Events.upgrade_bought.connect(func(_id): _refresh_all())
	Events.score_changed.connect(func(_s): _refresh_all())
	Events.crystals_changed.connect(func(_c): _refresh_all())
	visible = false


func open() -> void:
	visible = true
	var g := GameState.last_goal
	_last_label.text = "Последний гол: %d px / %d уд. = +%s" % [int(g.distance), int(g.shots), NumFmt.fmt(g.reward)] if not g.is_empty() else ""
	_refresh_all()


func close() -> void:
	visible = false
	_tip.visible = false


func _refresh_all() -> void:
	for id in _nodes:
		_nodes[id].refresh()
	_world.queue_redraw()
	if _hover and _hover.visible:
		_show_tip(_hover)
	for id in _links:
		_links[id].refresh()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_at(event.position, ZOOM_STEP)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_at(event.position, 1.0 / ZOOM_STEP)
			get_viewport().set_input_as_handled()


func _zoom_at(p: Vector2, f: float) -> void:
	var old := _world.scale.x
	var target := clampf(old * f, ZOOM_MIN, ZOOM_MAX)
	if is_equal_approx(target, old):
		return
	_world.position = p - (p - _world.position) * (target / old)
	_world.scale = Vector2.ONE * target
	if _hover:
		_show_tip(_hover)



func _build_background() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/bg_squares.gdshader")
	m.set_shader_parameter("field_rect", Vector4(0, 0, 0, 0))
	m.set_shader_parameter("square_alpha", 0.14)
	m.set_shader_parameter("square_scale", 1.8)
	bg.material = m
	bg.gui_input.connect(_on_bg_input)
	add_child(bg)
	bg.z_as_relative = false
	bg.z_index = -2


func _on_bg_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_world.position = (_world.position + e.relative).clamp(Vector2(-300, -200), Vector2(940, 800))


func _build_start_button() -> void:
	var b := Button.new()
	b.text = "НАЧАТЬ"
	b.size = Vector2(100, 30)
	b.position = Vector2(640 - 100 - 20, 360 - 30 - 18)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_stylebox_override("normal", UIStyle.box(Color(0.95, 0.05, 0.05), Color(0.3, 0, 0), 2, 0, 6))
	b.add_theme_stylebox_override("hover", UIStyle.box(Color(1, 0.25, 0.25), Color(0.3, 0, 0), 2, 0, 6))
	b.add_theme_stylebox_override("pressed", UIStyle.box(Color(0.7, 0, 0), Color(0.3, 0, 0), 2, 0, 6))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): start_pressed.emit())
	add_child(b)


func _row(bg: Color) -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIStyle.box(bg, bg, 0, 0, 4))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	_tip.add_child(p)
	return [p, l]


func _build_tooltip() -> void:
	_tip = VBoxContainer.new()
	_tip.add_theme_constant_override("separation", 0)
	_tip.custom_minimum_size.x = 200
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_t_title = _row(Color(0.35, 0.35, 0.37))[1]
	_t_desc = _row(Color(0.2, 0.2, 0.21))[1]
	_t_delta = _row(Color(0.33, 0.33, 0.34))[1]
	_t_cost_row = PanelContainer.new()
	_cost_box = UIStyle.box(Color(0.4, 0.18, 0.18), Color(0.4, 0.18, 0.18), 0, 0, 4)
	_t_cost_row.add_theme_stylebox_override("panel", _cost_box)
	_t_cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_gem = GemIcon.new()
	hb.add_child(_cost_gem)
	_t_cost = Label.new()
	_t_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(_t_cost)
	_t_cost_row.add_child(hb)
	_tip.add_child(_t_cost_row)
	_tip.visible = false
	add_child(_tip)


func _on_hover(n: UpgradeNode) -> void:
	_hover = n
	_show_tip(n)


func _on_unhover(n: UpgradeNode) -> void:
	if _hover == n:
		_hover = null
		_tip.visible = false


func _show_tip(n: UpgradeNode) -> void:
	var u := n.data
	var lvl := GameState.level_of(u.id)
	var maxed := GameState.is_maxed(u)
	_t_title.text = u.title + ("  [%d/%d]" % [lvl, u.max_level] if u.max_level > 0 else "  [%d]" % lvl)
	_t_desc.text = u.description
	if maxed:
		_t_delta.text = "МАКС"
	elif u.kind == UpgradeData.Kind.STAT:
		var cur := GameState.stat(u.stat_key)
		_t_delta.text = "%s -> %s" % [NumFmt.fmt(cur), NumFmt.fmt(cur + u.per_level)]
	else:
		_t_delta.text = "%d -> %d" % [lvl, lvl + 1]
	_t_cost_row.visible = not maxed
	_cost_gem.color = Palette.BLUE if u.currency == UpgradeData.Currency.CRYSTALS else Palette.RED
	_cost_gem.queue_redraw()
	if not maxed:
		_t_cost.text = NumFmt.fmt(GameState.cost_of(u))
		var ok := GameState.can_buy(u)
		_cost_box.bg_color = Color(0.4, 0.18, 0.18) if ok else Color(0.22, 0.14, 0.18)
		_t_cost.add_theme_color_override("font_color", Color.WHITE if ok else Color(0.8, 0.4, 0.4))
	_tip.modulate.a = 0.0
	_tip.visible = true
	_tip.size = Vector2(200, 0)
	await get_tree().process_frame
	await get_tree().process_frame
	if _hover != n:
		return
	var z := _world.scale.x
	var pos := n.global_position + Vector2(n.size.x * 0.5 * z - _tip.size.x * 0.5, -_tip.size.y - 6)
	pos.x = clampf(pos.x, 4.0, 640.0 - _tip.size.x - 4.0)
	if pos.y < 4.0:
		pos.y = n.global_position.y + n.size.y * z + 6.0
	_tip.global_position = pos.round()
	_tip.modulate.a = 1.0
