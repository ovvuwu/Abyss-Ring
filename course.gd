extends Node2D
const Tracks = preload('res://tracks.gd')
const ACTIONS := ['left','right','leap','strike']
const START := Vector2(150,0)
@onready var hero = $Hero
@onready var camera: Camera2D = $Camera
var sound = preload('res://sound.gd').new()
var intro_time := 0.0
var ambience
var lifts := {}
var lift_gems := {}
var eyes := {}
var sky := Sprite2D.new()
var terrain := Node2D.new()
var ui := CanvasLayer.new()
var hud := Label.new()
var notice := Label.new()
var pads: Array[Label] = []
var fingers := {}
var gems := {}
var spikes: Array[Vector2] = []
var ledges: Array[Rect2] = []
var shrine: Sprite2D
var gate: Sprite2D
var checkpoint := Vector2.ZERO
var found := 0
var level := 0
var best := [0,0,0,0,0]
var unlocked := 0
var cleared := false
var state := 'menu'
var clock := 0.0
var message_time := 0.0
var deaths := 0
var overlay := Control.new()
var touch := false
var pause_button: Button
var config := ConfigFile.new()
var save_path := 'user://ring.cfg'

func _ready():
	var keys := {'left':[KEY_A,KEY_LEFT],'right':[KEY_D,KEY_RIGHT],'leap':[KEY_W,KEY_SPACE,KEY_UP],'restart':[KEY_R],'strike':[KEY_X,KEY_J]}
	for action in keys:
		if not InputMap.has_action(action): InputMap.add_action(action)
		for key in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action,event)
	add_child(sound)
	hero.struck.connect(sound.play.bind('hit'))
	hero.leaped.connect(sound.play.bind('lift'))
	if config.load('user://ring.cfg') == OK:
		unlocked = clampi(config.get_value('progress','open',0),0,4)
		best = config.get_value('progress','best',best)
		cleared = config.get_value('progress','done',false)
		sound.muted = config.get_value('progress','mute',false)
	sky.texture = preload('res://art/prison.png')
	sky.scale = Vector2(1680,740)/sky.texture.get_size()
	sky.z_index = -5
	add_child(sky)
	add_child(terrain)
	add_child(ui)
	touch = true
	label(ui,hud,Rect2(32,24,995,58),23,false)
	label(ui,notice,Rect2(140,112,1000,64),27)
	for i in 4:
		var pad := Label.new()
		label(ui,pad,Rect2([40,212,1060,878][i],562,152,124),[62,62,32,28][i])
		pad.text = ['<','>','JUMP','HIT'][i]
		pads.append(pad)
	pause_button = button(ui,'II',Rect2(1140,26,100,78),pause_game)
	ui.add_child(overlay)
	overlay.size = Vector2(1280,720)
	load_level(unlocked)
	menu()

func save():
	config.set_value('progress','open',unlocked)
	config.set_value('progress','best',best)
	config.set_value('progress','done',cleared)
	config.set_value('progress','mute',sound.muted)
	config.save(save_path)

func style(active:=false):
	var s := StyleBoxFlat.new()
	s.bg_color = Color('cca04bdf') if active else Color('071b2ac9')
	s.border_color = Color('ffd88c') if active else Color('8bc9caaa')
	s.set_border_width_all(2)
	s.set_corner_radius_all(22)
	return s

func label(parent:Node,l:Label,r:Rect2,font:int,center:=true):
	parent.add_child(l)
	l.position = r.position
	l.size = r.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override('font_size',font)
	l.add_theme_color_override('font_outline_color',Color('03131c'))
	l.add_theme_constant_override('outline_size',7)
	return l

func button(parent:Node,title:String,r:Rect2,callback:Callable):
	var b := Button.new()
	parent.add_child(b)
	b.text = title
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override('font_size',26)
	b.add_theme_stylebox_override('normal',style())
	b.add_theme_stylebox_override('pressed',style(true))
	b.add_theme_stylebox_override('hover',style(true))
	b.pressed.connect(callback)
	return b

func mode(next:String):
	state = next
	var playing := next == 'play'
	hero.set_physics_process(playing)
	for c in overlay.get_children():
		overlay.remove_child(c)
		c.queue_free()
	overlay.visible = not playing
	hud.visible = playing
	notice.visible = false
	pause_button.visible = playing
	fingers.clear()
	for action in ACTIONS: Input.action_release(action)
	for pad in pads:
		pad.visible = touch and playing and (hero.combat or pad != pads[3])
		pad.add_theme_stylebox_override('normal',style())
	if next == 'intro':
		overlay.visible = false
	elif not playing:
		var shade := ColorRect.new()
		shade.size = overlay.size
		shade.color = Color('02101bc4')
		overlay.add_child(shade)

func title(a:String,b:String):
	var l = label(overlay,Label.new(),Rect2(0,85,1280,120),74)
	l.text = a
	l.modulate = Color('ffe1a4')
	label(overlay,Label.new(),Rect2(0,204,1280,56),27).text = b

func menu():
	mode('menu')
	title('A B Y S S   R I N G','A broken lock. A forgotten oath.')
	button(overlay,'CONTINUE' if unlocked else 'BEGIN',Rect2(447,305,386,84),start.bind(unlocked))
	button(overlay,'CHAPTERS',Rect2(447,404,386,80),chapters)
	button(overlay,'SOUND   OFF' if sound.muted else 'SOUND   ON',Rect2(447,499,386,74),toggle_sound)
	label(overlay,Label.new(),Rect2(0,612,1280,55),22).text = 'Move left or right. Hold jump for height. Reach the golden ring.'

func toggle_sound():
	sound.muted = not sound.muted
	save()
	menu()

func chapters():
	mode('chapters')
	title('CHAPTERS','Best memory count per crossing')
	for i in 5:
		var b = button(overlay,('%02d    %s     %d / %d' % [i+1,Tracks.NAMES[i],best[i],Tracks.ROUTES[i].size()-2]) if i<=unlocked else '%02d    LOCKED' % (i+1),Rect2(347,270+70*i,586,61),start.bind(i))
		b.disabled = i>unlocked
	button(overlay,'BACK',Rect2(530,631,220,65),menu)

func pause_game():
	mode('pause')
	title('PAUSED',Tracks.NAMES[level])
	button(overlay,'RESUME',Rect2(451,292,378,80),resume)
	button(overlay,'RETRY CHAPTER',Rect2(451,389,378,80),start.bind(level))
	button(overlay,'MENU',Rect2(451,486,378,80),menu)

func resume():
	mode('play')

func start(index:int):
	load_level(index)
	if index==0:
		mode('intro')
		intro_time = 0
		intro(0)
	else:
		resume()
		say(['','Hold HIT or X to break a warden. Or jump over it.','Ride the brass lifts.','Keep your pace through the stair.','One last crossing.'][level])

func intro(dt:float):
	intro_time += dt
	var pull := smoothstep(2.55,4.65,intro_time)
	camera.zoom = Vector2.ONE*lerpf(2.25,1,pull)
	camera.position = Vector2(300,453).lerp(Vector2(640,360),pull)
	sky.position = Vector2(820,360)
	hero.show_frame(16+clampi(int((intro_time-0.95)*5.6),0,15))
	if intro_time>=4.65:
		hero.recovery = 0
		resume()
		say('CELL XIII     /     Hold JUMP to leap farther')

func finish():
	mode('won')
	sound.play('gate')
	best[level] = maxi(best[level],found)
	unlocked = maxi(unlocked,mini(4,level+1))
	cleared = cleared or level == 4
	save()
	title('THE RING OPENS' if level==4 else 'MEMORY   %02d' % (level+1),Tracks.ECHO[level])
	label(overlay,Label.new(),Rect2(0,295,1280,60),25).text = 'Shards   %d / %d      Falls   %d      Time   %.1f s' % [found,gems.size(),deaths,clock]
	if level < 4: button(overlay,'NEXT CHAPTER',Rect2(440,380,400,80),start.bind(level+1))
	else: button(overlay,'CHAPTERS',Rect2(440,380,400,80),chapters)
	button(overlay,'REPLAY',Rect2(440,478,400,74),start.bind(level))
	button(overlay,'MENU',Rect2(440,571,400,74),menu)

func item(texture:Texture2D,pos:Vector2,h:float):
	var s := Sprite2D.new()
	s.texture = texture
	s.scale = Vector2.ONE*h/texture.get_height()
	s.position = pos - Vector2(0,h/2)
	terrain.add_child(s)
	return s

func load_level(index:int):
	level = index
	camera.zoom = Vector2.ONE
	camera.position.y = 360
	hero.combat = level>0
	lifts.clear()
	lift_gems.clear()
	eyes.clear()
	sky.texture = load('res://art/%s.png' % ['prison','vigil','vault','ash','crown'][level])
	sky.scale = Vector2(1680,740)/sky.texture.get_size()
	sky.material = null
	if level==2:
		var water := ShaderMaterial.new()
		water.shader = preload('res://water.gdshader')
		sky.material = water
	clock = 0
	deaths = 0
	found = 0
	for c in terrain.get_children():
		terrain.remove_child(c)
		c.queue_free()
	gems.clear()
	spikes.clear()
	ledges.clear()
	var x := 0
	var route: Array = Tracks.ROUTES[level]
	sky.modulate = Color(Tracks.TINT[level])
	for i in route.size():
		var entry: Array = route[i]
		x += int(entry[0])
		var y := int(entry[1])
		var w := absi(entry[2])
		ledges.append(Rect2(x,y,w,420))
		var beat:String = entry[3] if entry.size()>3 else ''
		var moving := beat=='lift'
		var rock:StaticBody2D = AnimatableBody2D.new() if moving else StaticBody2D.new()
		if moving: lifts[rock] = y
		rock.position = Vector2(x,y)
		terrain.add_child(rock)
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(w,46 if moving else 420)
		shape.shape = box
		shape.position = box.size/2
		rock.add_child(shape)
		var surface := Sprite2D.new()
		surface.texture = preload('res://art/lift.png') if moving else preload('res://art/masonry.png')
		surface.centered = false
		surface.region_enabled = true
		surface.region_rect = Rect2(Vector2.ZERO,surface.texture.get_size()) if moving else Rect2(x%80,3,minf(940,w*1.55),720)
		surface.scale = Vector2(w,62 if moving else 420)/surface.region_rect.size
		rock.add_child(surface)
		var center := Vector2(x+w*0.5,y)
		if beat=='eye':
			var eye = item(preload('res://art/watcher.png'),center-Vector2(0,31),58)
			eyes[eye] = eye.position
		if beat=='spike':
			spikes.append(center)
			item(preload('res://art/thorn.png'),center+Vector2(0,3),60)
		if i == 0: checkpoint = Vector2(START.x,y)
		elif i == route.size()-1:
			gate = item(preload('res://art/ring.png'),Vector2(x+w-165,y+4),185)
		else:
			var gem = item(preload('res://art/shard.png'),center-Vector2(0,145 if beat=='spike' else (45 if beat=='eye' else 74)),44)
			if beat=="eye": gem.position.x += 115
			gems[gem] = gem.position.y
			if moving: lift_gems[gem] = rock
		if i == int(route.size()/2.0):
			shrine = item(preload('res://art/shrine.png'),Vector2(x+84,y+3),122)
			shrine.modulate = Color('819ca6')
		x += w
	ambience = preload('res://ambience.gd').new()
	terrain.add_child(ambience)
	ambience.setup(x)
	hero.end_x = x-24
	respawn()

func respawn():
	hero.reset_at(checkpoint)
	camera.position.x = clampf(checkpoint.x+126,640,hero.end_x-616)
	background()

func background():
	sky.position = Vector2(camera.position.x+180-360*(camera.position.x-640)/(hero.end_x-1256),360)

func say(text:String):
	notice.text = text
	notice.visible = true
	message_time = 2.4

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == 'play': pause_game()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			if state=='play': pause_game()
			elif state=='pause': resume()
			else: menu()
		elif e.keycode == KEY_ENTER:
			if state=='menu': start(unlocked)
			elif state=='won': start((level+1)%5)
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	touch = true
	if state != 'play': return
	if e is InputEventScreenTouch and not e.pressed: fingers.erase(e.index)
	else:
		var p:Vector2 = e.position
		if p.y>438 and (p.x<500 or p.x>825): fingers[e.index] = (3 if hero.combat and p.x<1040 else 2) if p.x>825 else (0 if p.x<194 else 1)
		else: fingers.erase(e.index)
	for i in 4:
		var active := fingers.values().has(i)
		if active: Input.action_press(ACTIONS[i])
		else: Input.action_release(ACTIONS[i])
		pads[i].visible = i<3 or hero.combat
		pads[i].add_theme_stylebox_override('normal',style(active))

func _physics_process(dt:float):
	if state != 'pause': ambience.advance(dt,camera.position.x)
	if state=='intro':
		intro(dt)
		return
	if state != 'play': return
	clock += dt
	gate.modulate = Color(1,0.94+0.06*sin(clock*4),0.9,0.9+0.1*sin(clock*4))
	for lift in lifts: lift.position.y = lifts[lift]+24*sin(clock*1.85+lift.position.x*0.01)
	message_time -= dt
	if message_time<=0: notice.visible = false
	var p:Vector2 = hero.position
	var dead := p.y>810
	for eye in eyes:
		if not eye.visible: continue
		var origin:Vector2 = eyes[eye]
		eye.position = origin+Vector2(32*sin(clock*2+origin.x),9*sin(clock*4.1))
		eye.rotation = 0.12*sin(clock*3.2)
		var offset:Vector2 = eye.position-p+Vector2(0,54)
		var ahead:float = offset.x*(-1 if hero.pose.flip_h else 1)
		if hero.attack>0.03 and hero.attack<0.32 and ahead>=-14 and ahead<104 and absf(offset.y)<68:
			eye.visible = false
			sound.play('gem')
		elif absf(offset.x)<37 and absf(offset.y)<57: dead = true
	for tip in spikes:
		if absf(p.x-tip.x)<29 and p.y>tip.y-45 and p.y<tip.y+12: dead = true
	if dead or Input.is_action_just_pressed('restart'):
		if dead:
			deaths += 1
			sound.play('fall')
		respawn()
		return
	camera.position.x = lerpf(camera.position.x,clampf(p.x+126,640,hero.end_x-616),1-exp(-9*dt))
	background()
	if p.x >= shrine.position.x and p.y <= shrine.position.y+62 and checkpoint.x < shrine.position.x:
		checkpoint = shrine.position+Vector2(0,58)
		shrine.modulate = Color.WHITE
		sound.play('save')
		say('Checkpoint lit')
	for gem in gems:
		if not gem.visible: continue
		gem.position.y = gems[gem]+sin(clock*3.6+gem.position.x)*6
		if lift_gems.has(gem): gem.position.y = lift_gems[gem].position.y-92+sin(clock*3.6)*5
		if absf(p.x-gem.position.x)<42 and absf(p.y-54-gem.position.y)<66:
			found += 1
			sound.play('gem')
			gem.visible = false
	hud.text = '%02d    /    %s       SHARDS   %d / %d       %.1f s' % [level+1,Tracks.NAMES[level],found,gems.size(),clock]
	if p.x>=gate.position.x-25 and hero.is_on_floor(): finish()
