extends Control

func _ready() -> void:
	Campaign.audio.play_menu_music()
	for level in range(1, Campaign.FINAL_LEVEL + 1):
		var button: Button = get_node("Level%dButton" % level)
		button.disabled = not Campaign.is_unlocked(level)
		if button.disabled:
			button.text += " (Locked)"
			button.tooltip_text = "Beat Level %d to unlock." % (level - 1)

func _on_button_pressed() -> void:
	_open_level(1, "res://Scenes/main.tscn")


func _on_level_2_button_pressed() -> void:
	_open_level(2, "res://Scenes/Level2.tscn")


func _on_level_3_button_pressed() -> void:
	_open_level(3, "res://Scenes/Level3.tscn")


func _on_level_4_button_pressed() -> void:
	_open_level(4, "res://Scenes/Level4.tscn")


func _on_level_5_button_pressed() -> void:
	_open_level(5, "res://Scenes/Level5.tscn")

func _open_level(level: int, path: String) -> void:
	if Campaign.is_unlocked(level):
		get_tree().change_scene_to_file(path)
