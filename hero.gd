extends CharacterBody2D

@export var speed := 365.0
@export var impulse := 725.0
@export var gravity := 1780.0
@export var grace_time := 0.095
@export var buffer_time := 0.125
signal leaped
var end_x := 4000.0
var grace := 0.0
var buffered := 0.0
var distance := 0.0
var frames: Array[Texture2D] = []
@onready var pose: Sprite2D = $Pose

func _ready() -> void:
	for i in 6:
		frames.append(load('res://art/pose%d.png' % i))
	show_frame(0)

func reset_at(point: Vector2) -> void:
	position = point
	velocity = Vector2.ZERO
	buffered = 0
	grace = 0
	pose.flip_h = false
	show_frame(0)

func _physics_process(dt: float) -> void:
	var axis := Input.get_axis('left','right')
	if axis != 0:
		pose.flip_h = axis < 0
	velocity.x = move_toward(velocity.x, axis * speed, (3100 if is_on_floor() else 1850) * dt)
	grace = grace_time if is_on_floor() else maxf(0, grace - dt)
	buffered = buffer_time if Input.is_action_just_pressed('leap') else maxf(0, buffered - dt)
	if buffered > 0 and grace > 0:
		velocity.y = -impulse
		leaped.emit()
		grace = 0
		buffered = 0
	if not Input.is_action_pressed('leap'):
		velocity.y = maxf(velocity.y, -355)
	velocity.y = minf(1100, velocity.y + gravity * dt * (1.25 if velocity.y > 0 else 1.0))
	move_and_slide()
	position.x = clampf(position.x, 24, end_x)
	if not is_on_floor():
		show_frame(4 if velocity.y < 0 else 5)
	elif absf(velocity.x) > 5:
		distance += absf(velocity.x) * dt
		show_frame([1,2,3,1,2,3][int(distance/31) % 6])
	else:
		show_frame(0)

func show_frame(index: int) -> void:
	pose.texture = frames[index]
	var anchor: float = [15,31,39,24,31,30][index]
	if pose.flip_h:
		anchor = pose.texture.get_width() - anchor
	pose.position = Vector2(-anchor, -pose.texture.get_height() + (3 if index < 4 else 0))
