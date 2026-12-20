extends Node2D
var chains := []
var fires := []
var specks := []
var age := 0.0

func setup(length:float):
	z_index = -2
	for i in range(0,int(length),465):
		var chain := Sprite2D.new()
		chain.texture = preload('res://art/chain.png')
		chain.centered = false
		chain.offset.x = -chain.texture.get_width()/2.0
		chain.position = Vector2(i+370,-16)
		chain.scale = Vector2.ONE*(0.31+0.15*sin(i))
		chain.modulate = Color('96a6becc')
		add_child(chain)
		chains.append(chain)
	for i in range(0,int(length),788):
		var fire := Sprite2D.new()
		fire.texture = preload('res://art/torch.png')
		fire.position = Vector2(i+505,330+40*sin(i))
		fire.scale = Vector2.ONE*0.24
		add_child(fire)
		fires.append(fire)
	for i in 42:
		var mote := Sprite2D.new()
		mote.texture = preload('res://art/shard.png')
		mote.scale = Vector2.ONE*(0.009+0.003*(i%4))
		add_child(mote)
		specks.append(mote)

func advance(dt:float,cam:float):
	age += dt
	position.x = (cam-640)*0.28
	for chain in chains: chain.rotation = 0.11*sin(age*1.42+chain.position.x)
	for fire in fires:
		var phase:float = age*11+fire.position.x
		var flicker := sin(phase)*0.08+sin(phase*2.43)*0.05
		fire.scale.y = 0.24+flicker*0.15
		fire.self_modulate = Color(1.12+flicker,0.91+flicker,0.84,0.92)
	for i in specks.size():
		var mote:Sprite2D = specks[i]
		var phase := age*0.7+i*3.4
		mote.position = Vector2(cam-position.x-700+fposmod(i*181+age*17+sin(phase)*30-cam*0.24,1400),fposmod(i*71-age*(14+i%17),720))
		mote.modulate.a = 0.32+0.22*sin(phase*2)
