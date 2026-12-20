extends Node
var bank := {}
var muted := false
func _ready():
	for cue in {'hit':[640,85,0.15], 'lift':[245,490,0.12], 'gem':[884,1330,0.24], 'fall':[185,52,0.35], 'save':[440,880,0.5], 'gate':[330,660,0.85]}.keys():
		var values = {'hit':[640,85,0.15], 'lift':[245,490,0.12], 'gem':[884,1330,0.24], 'fall':[185,52,0.35], 'save':[440,880,0.5], 'gate':[330,660,0.85]}[cue]
		var wav := AudioStreamWAV.new()
		wav.mix_rate = 22050
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		var data := PackedByteArray()
		var count := int(values[2]*22050)
		data.resize(count*2)
		var phase := 0.0
		for i in count:
			var t := float(i)/count
			phase += TAU*lerpf(values[0],values[1],t)/22050
			data.encode_s16(i*2,int(4300*(sin(phase)+0.22*sin(phase*1.5))*minf(t*30,1)*pow(1-t,2)))
		wav.data = data
		var player := AudioStreamPlayer.new()
		player.stream = wav
		add_child(player)
		bank[cue] = player
func play(cue: String):
	if not muted: bank[cue].play()
