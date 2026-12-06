extends Node


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action(&"toggle_fullscreen") and event.is_pressed():
		var current_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
		if not current_mode == DisplayServer.WindowMode.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			get_viewport().set_input_as_handled()
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			get_viewport().set_input_as_handled()
