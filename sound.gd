extends Node
var motor
var rain
var surf
var step
func loop_sound(kind):
	var a=AudioStreamPlayer.new()
	var s=AudioStreamWAV.new()
	var data=PackedByteArray()
	data.resize(44100)
	var low=0.
	for i in 22050:
		var t=TAU*i/22050.
		low=lerp(low,randf_range(-1.,1.),.14)
		var v=low
		match kind:
			0: v=(sin(t*47)+.43*sin(t*94)+.22*sin(t*141)+.24*sin(t*24)+low*.66)*.44
			1: v=low+.24*randf_range(-1.,1.)
			2: v=low*(.55+.34*sin(t))
			3: v=(low+sin(t*85)*.28)*exp(-fmod(t,PI)*6)
		data.encode_s16(i*2,int(clamp(v,-1,1)*30000))
	s.data=data
	s.format=AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate=22050
	s.loop_mode=AudioStreamWAV.LOOP_FORWARD
	s.loop_end=22050
	a.stream=s
	a.volume_db=-60
	add_child(a)
	if AudioServer.get_driver_name()!="Dummy": a.play()
	return a
func _ready():
	motor=loop_sound(0)
	rain=loop_sound(1)
	surf=loop_sound(2)
	step=loop_sound(3)
func mix_audio(driving,speed,wet,walk):
	motor.volume_db=-19+min(speed*.24,5.) if driving else -70
	motor.pitch_scale=.8+fmod(speed,11.)*.125+speed*.022
	rain.volume_db=-20 if wet else -70
	surf.volume_db=-31
	step.volume_db=-12 if walk>1 else -70
	step.pitch_scale=clamp(walk*.32,.8,2.)
