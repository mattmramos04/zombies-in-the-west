
extends Control

@onready var controls_checkbox = $Panel/CenterContainer/VBoxContainer/CheckBox
@onready var fullscreen_checkbox = $Panel/CenterContainer/VBoxContainer/CheckBox2
@onready var volume_slider = $Panel/CenterContainer/VBoxContainer/HSlider

func _ready() -> void:
	fullscreen_checkbox.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

func _on_check_box_toggled(enabled: bool) -> void:
	# We'll connect this to the gameplay controls overlay next.
	pass

func _on_check_box_2_toggled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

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
