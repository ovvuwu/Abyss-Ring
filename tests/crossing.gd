extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var w = load('res://main.tscn').instantiate()
	root.add_child(w)
	w.sound.muted = true
	w.config = ConfigFile.new()
	w.save_path = "user://test.cfg"
	w.start(0)
	if w.state!="intro" or w.hero.pose.texture!=w.hero.frames[16]: quit(6);return
	for i in 286: await physics_frame
	for i in 5: await physics_frame
	tap(w,0,300,true)
	await physics_frame
	tap(w,1,1120,true)
	for i in 8: await physics_frame
	if w.hero.velocity.x<=0 or w.hero.velocity.y>=0: quit(3); return
	tap(w,1,1120,false)
	if not Input.is_action_pressed("right"): quit(4); return
	tap(w,0,300,false)
	w.hero.position.y=900
	for i in 4: await physics_frame
	if w.deaths!=1 or not w.hero.is_on_floor(): quit(5);return
	print("PASS multitouch and fall recovery")
	var p = w.hero
	w.start(1)
	tap(w,0,300,true)
	for i in 64: await physics_frame
	if w.deaths != 1: quit(7);return
	tap(w,1,950,true)
	for i in 60: await physics_frame
	if w.eyes.keys()[0].visible or w.deaths!=1: quit(8);return
	w.pause_game()
	var stopped = p.position
	for i in 12: await physics_frame
	if p.position!=stopped: quit(9);return
	print("PASS unarmed contact, touch attack and pause")
	var delay := int(OS.get_environment("WAIT_TICKS"))
	var margin := int(OS.get_environment("EDGE_MARGIN"))
	for level in 5:
		w.start(level)
		if level==0:
			for i in 286: await physics_frame
		else: Input.action_press("strike")
		for i in 5: await physics_frame
		if not p.is_on_floor() or absf(p.position.y-w.checkpoint.y)>1: quit(2); return
		for i in delay: await physics_frame
		Input.action_press('right')
		var markers := []
		for r in w.ledges:
			for s in w.spikes:
				if s.x>r.position.x and s.x<r.end.x: markers.append(s.x-140)
			if r!=w.ledges.back(): markers.append(r.end.x-20-margin)
		for tick in 1900:
			await physics_frame
			if w.deaths>0: break
			if p.is_on_floor() and markers.size() and p.position.x>=markers[0]:
				markers.pop_front()
				Input.action_press('leap')
			elif p.velocity.y>0: Input.action_release('leap')
			if w.state=='won': break
		print(level, ' ', w.state, ' ',p.position,' checkpoint ',w.checkpoint,' gems ', w.found,'/',w.gems.size(),' next ',markers)
		if w.state!='won' or w.checkpoint.x<200 or w.found != w.gems.size(): quit(1);return
	quit(0)
func tap(w,id,x,pressed):
	var e = InputEventScreenTouch.new()
	e.index = id
	e.position = Vector2(x,610)
	e.pressed = pressed
	w._input(e)
