extends CharacterBody2D

@export var speed := 400.0
@export var impulse := 775.0
@export var gravity := 2020.0
@export var grace_time := 0.105
@export var buffer_time := 0.135
signal leaped
signal struck
var end_x := 4000.0
var grace := 0.0
var buffered := 0.0
var distance := 0.0
var idle := 0.0
var recovery := 1.0
var attack := 0.0
var combat := false
var frames: Array[Texture2D] = []
@onready var pose: Sprite2D = $Pose

func _ready() -> void:
	for i in 40:
		frames.append(load('res://art/knight/%02d.png' % i))
	pose.scale = Vector2.ONE * 0.5
	show_frame(0)

func reset_at(point: Vector2) -> void:
	position = point
	velocity = Vector2.ZERO
	buffered = 0
	grace = 0
	attack = 0
	recovery = 1
	pose.flip_h = false
	show_frame(0)

func _physics_process(dt: float) -> void:
	var axis := Input.get_axis('left','right')
	attack = maxf(0,attack-dt)
	if axis != 0:
		recovery = minf(1,recovery+dt/2.3)
		if attack < 0.08: pose.flip_h = axis < 0
	if combat and attack<=0 and Input.is_action_pressed('strike'):
		attack = 0.36
		struck.emit()
	var pace := lerpf(0.29,1.0,smoothstep(0,1,recovery))
	velocity.x = move_toward(velocity.x,axis*speed*pace,(3500 if is_on_floor() else 2250)*dt*pace)
	grace = grace_time if is_on_floor() else maxf(0, grace - dt)
	buffered = buffer_time if Input.is_action_just_pressed('leap') else maxf(0, buffered - dt)
	if buffered > 0 and grace > 0:
		velocity.y = -impulse
		leaped.emit()
		grace = 0
		buffered = 0
	if not Input.is_action_pressed('leap'): velocity.y = maxf(velocity.y,-380)
	var weight := 1.23 if velocity.y>0 else 1.0
	if absf(velocity.y)<72 and Input.is_action_pressed('leap'): weight = 0.77
	velocity.y = minf(1150, velocity.y + gravity*dt*weight)
	move_and_slide()
	position.x = clampf(position.x, 24, end_x)
	if attack>0:
		show_frame(32+clampi(int((0.36-attack)/0.045),0,7))
	elif not is_on_floor():
		show_frame(12 if velocity.y < -620 else (13 if velocity.y < -110 else (14 if velocity.y < 160 else 15)))
	elif absf(velocity.x) > 5:
		distance += absf(velocity.x)*dt
		show_frame(4+int(distance/21)%8)
	else:
		idle += dt
		show_frame([0,1,2,3,2,1][int(idle*6)%6])

func show_frame(index:int):
	pose.texture = frames[index]
	var pivot := 0.64
	if index>=32: pivot = [0.61,0.55,0.54,0.45,0.43,0.46,0.57,0.62][index-32]
	elif index>=16: pivot = lerpf(0.40,0.64,smoothstep(16,27,index))
	elif index>=4: pivot = [0.57,0.56,0.56,0.53,0.54,0.58,0.6,0.54,0.57,0.56,0.54,0.57][index-4]
	if pose.flip_h: pivot = 1-pivot
	pose.position = Vector2(-pose.texture.get_width()*pivot,-pose.texture.get_height())*pose.scale+Vector2(0,2)
