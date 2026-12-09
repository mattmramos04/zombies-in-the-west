
extends Control

@onready var fullscreen_checkbox: CheckBox = $Panel/CenterContainer/VBoxContainer/CheckBox2
@onready var fullscreen_hint: Label = $Panel/CenterContainer/VBoxContainer/FullscreenHint

func _ready() -> void:
	var embedded := Engine.is_embedded_in_editor()
	fullscreen_checkbox.disabled = embedded
	fullscreen_hint.visible = embedded
	visibility_changed.connect(_sync_fullscreen_checkbox)
	_sync_fullscreen_checkbox()

func _sync_fullscreen_checkbox() -> void:
	var mode := get_tree().root.mode
	fullscreen_checkbox.set_pressed_no_signal(
		mode == Window.MODE_FULLSCREEN or mode == Window.MODE_EXCLUSIVE_FULLSCREEN
	)

func _on_check_box_2_toggled(enabled: bool) -> void:
	if Engine.is_embedded_in_editor():
		return
	var window := get_tree().root
	window.mode = Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED
	if not enabled:
		window.borderless = false

func _on_h_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Master"),
		linear_to_db(value / 100.0)
	)

func _on_button_pressed() -> void:
	if get_parent().has_node("Panel"):
		hide()
		get_parent().get_node("Panel").show()
		return
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
