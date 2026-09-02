extends AudioStreamPlayer

var current_music := ""

func play_music(path: String):

	# mesma música já tocando
	if current_music == path and playing:
		return

	stop()

	stream = load(path)
	current_music = path

	play()


func stop_music():

	if playing:
		stop()

	current_music = ""
