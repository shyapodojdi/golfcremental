class_name UpgradeData
extends Resource


enum Kind { STAT, PLACEABLE }

@export var id: String = ""
@export var title: String = ""
@export_multiline var description: String = ""
@export var kind: Kind = Kind.STAT

@export_group("Tree")
@export var parent_id: String = "" 
@export var tree_pos: Vector2 = Vector2.ZERO 
@export var icon_color: Color = Color.RED
@export var icon: Texture2D 

@export_group("Cost")
@export var base_cost: float = 10.0
@export var cost_growth: float = 1.15
@export var max_level: int = 0
enum Currency { POINTS, CRYSTALS }
@export var currency: Currency = Currency.POINTS

@export_group("Stat")
@export var stat_key: String = ""
@export var per_level: float = 0.0

@export_group("Placeable")
@export var scene: PackedScene
