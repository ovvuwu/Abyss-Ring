# Capture with --write-movie ../cell.avi --fixed-fps 30
extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var w = load('res://main.tscn').instantiate()
	root.add_child(w)
	w.sound.muted = false
	w.start(0)
	while w.state=='intro': await physics_frame
	Input.action_press('right')
	var i := 0
	for tick in 430:
		await physics_frame
		if w.hero.is_on_floor() and i<4 and w.hero.position.x>=w.ledges[i].end.x-37:
			Input.action_press('leap')
			i+=1
		elif w.hero.velocity.y>0: Input.action_release('leap')
	print('preview: ',w.deaths,' falls; ',w.found, ' shards')
	quit()
