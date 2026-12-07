extends SceneTree
## Screenshots reais do projeto Godot em execução. Não simular UI/arte.
## Executado por GitHub Actions em display Xvfb no projeto clonado.
const Game = preload("res://scripts/main.gd")

func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var out_dir := OS.get_environment("REVIEW_SHOT_OUT")
	if out_dir.is_empty():
		push_error("REVIEW_SHOT_OUT não foi definido")
		quit(2)
		return
	var err := DirAccess.make_dir_recursive_absolute(out_dir)
	if err != OK:
		push_error("Falha ao criar saída: %d" % err)
		quit(2)
		return
	var app: Node2D = Game.new()
	app.set_meta("test_mode", true)
	root.add_child(app)
	await process_frame
	await process_frame
	for page in ["menu", "game", "pro"]:
		app.page = page
		if page == "game":
			app.rules.reset()
			app.paused = false
		app.queue_redraw()
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img.is_empty() or img.get_size().x < 360 or img.get_size().y < 640:
			push_error("Viewport indisponível para " + page)
			quit(3)
			return
		var path := out_dir.path_join(page + ".png")
		err = img.save_png(path)
		if err != OK:
			push_error("Erro ao salvar " + path + ": " + str(err))
			quit(4)
			return
		print("REVIEW_CAPTURE " + path + " " + str(img.get_size()))
	app.queue_free()
	quit(0)
