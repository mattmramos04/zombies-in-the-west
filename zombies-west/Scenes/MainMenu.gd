extends Control

func _ready() -> void:
	Campaign.audio.play_menu_music()

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/LevelSelect.tscn")

func _on_options_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/OptionsMenu.tscn")

func _on_new_campaign_pressed() -> void:
	if Campaign.cleared_level > 0:
		$ConfirmNewCampaign.popup_centered()
	else:
		_start_new_campaign()

func _start_new_campaign() -> void:
	if Campaign.reset_campaign() != OK:
		$ResetError.popup_centered()
		return
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
