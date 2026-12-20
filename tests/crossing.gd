extends SceneTree
func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var world = load('res://main.tscn').instantiate()
	root.add_child(world)
	var p = world.get_node('Hero')
	for i in 10: await physics_frame
	Input.action_press('right')
	var n := 0
	for tick in 750:
		await physics_frame
		if n < 6 and p.is_on_floor() and p.position.x >= [564,1074,1519,2064,2514,2964][n]:
			Input.action_press('leap')
			print('Leap ',n,': ',p.position)
			n += 1
		elif p.velocity.y > 0:
			Input.action_release('leap')
		if world.finished and n == 6:
			print('PASS: ',p.position)
			quit(0)
			return
	push_error('Failed crossing at '+str(p.position))
	quit(1)
