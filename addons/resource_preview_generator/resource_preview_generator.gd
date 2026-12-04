@tool
extends EditorPlugin


var generator: CustomEditorResourcePreviewGenerator


func _enable_plugin() -> void:
	pass


func _disable_plugin() -> void:
	pass


func _enter_tree() -> void:
	generator = CustomEditorResourcePreviewGenerator.new()
	EditorInterface.get_resource_previewer().add_preview_generator(generator)


func _exit_tree() -> void:
	EditorInterface.get_resource_previewer().remove_preview_generator(generator)  
	generator = null
