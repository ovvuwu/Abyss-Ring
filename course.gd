extends Node2D

const LEDGES := [[0,570,590],[710,530,390],[1230,460,315],[1720,550,370],[2240,490,300],[2680,415,310],[3180,505,670]]
const START := Vector2(165,565)
@onready var hero: CharacterBody2D = $Hero
@onready var camera: Camera2D = $Camera
var sky := Sprite2D.new()
var hint := Label.new()
var finished := false

func _ready() -> void:
	var keys := {'left':[KEY_A, KEY_LEFT], 'right':[KEY_D, KEY_RIGHT], 'leap':[KEY_W, KEY_SPACE, KEY_UP], 'restart':[KEY_R]}
	for action in keys:
		InputMap.add_action(action)
		for key in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action,event)
	sky.texture = preload('res://art/abyss.png')
	sky.scale = Vector2(1670,740) / sky.texture.get_size()
	sky.z_index = -5
	add_child(sky)
	for ledge in LEDGES:
		build_ledge(ledge[0],ledge[1],ledge[2])
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(hint)
	hint.position = Vector2(44,40)
	hint.add_theme_font_size_override('font_size',20)
	hint.add_theme_color_override('font_outline_color',Color('0b1823'))
	hint.add_theme_constant_override('outline_size',6)
	restart()

func build_ledge(x: int, y: int, width: int) -> void:
	var rock := StaticBody2D.new()
	rock.position = Vector2(x,y)
	add_child(rock)
	var collider := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(width,400)
	collider.shape = box
	collider.position = box.size/2
	rock.add_child(collider)
	var surface := Sprite2D.new()
	surface.texture = preload('res://art/basalt.png')
	surface.centered = false
	surface.region_enabled = true
	surface.region_rect = Rect2(x%900,0,width*1.45,302)
	surface.scale = Vector2(width,400) / surface.region_rect.size
	rock.add_child(surface)

func restart() -> void:
	hero.reset_at(START)
	camera.position.x = 640
	finished = false
	hint.text = 'ABYSS RING     /     A   D   Move      SPACE   Hold to jump      R   Restart'

func _physics_process(dt: float) -> void:
	if Input.is_action_just_pressed('restart') or hero.position.y > 840:
		restart()
	camera.position.x = lerpf(camera.position.x,clampf(hero.position.x+140,640,3200),1-exp(-8*dt))
	sky.position = Vector2(camera.position.x + (1920-camera.position.x)*0.14,360)
	if hero.position.x > 3500 and not finished:
		finished = true
		hint.text = 'ABYSS RING     /     Crossing complete      R   Replay'
	hint.visible = finished or hero.position.x < 475
