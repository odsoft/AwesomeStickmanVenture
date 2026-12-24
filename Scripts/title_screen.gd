extends Control

func _ready() -> void:
	# initialize the music and discord rpc status
	MusicPlayer.play_music("title")
	Fade.fade_in()
	Globals.can_exit = true
	if !Globals.validate_save(Globals.datapath.path_join("save.dat")):
		$TitleUI/TitleMenu/TitleOptions/LoadButton.disabled = true
		$TitleUI/TitleMenu/TitleOptions/LoadButton.mouse_default_cursor_shape = CURSOR_FORBIDDEN

func _on_exit_button_pressed() -> void:
	SfxPlayer.play_effect("click-back")
	Globals.exit_game()

func _on_set_button_pressed() -> void:
	$TitleUI/TitleMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	$TitleUI/SettingsMenu/BuildLabel.text = ProjectSettings.get_setting("application/config/version")
	SfxPlayer.play_effect("click-normal")

func _on_set_back_button_pressed() -> void:
	$TitleUI/SettingsMenu.visible = false
	$TitleUI/TitleMenu.visible = true
	SfxPlayer.play_effect("click-back")

func _on_set_vid_back_button_pressed() -> void:
	$TitleUI/SettingsVideoMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	SfxPlayer.play_effect("click-back")


func _on_vid_button_pressed() -> void:
	$TitleUI/SettingsMenu.visible = false
	$TitleUI/SettingsVideoMenu.visible = true
	$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidDispButton.selected = Globals.current_settings["video"]["display"]
	$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.clear()
	if $TitleUI/SettingsVideoMenu/SetVidOptions/FpsSlider.value < 1:
		$TitleUI/SettingsVideoMenu/SetVidOptions/FpsLabel.text = tr("set_video_fpslimit") % [tr("set_video_fpslimit_nolimit")]
	else:
		$TitleUI/SettingsVideoMenu/SetVidOptions/FpsLabel.text = tr("set_video_fpslimit") % [str(int($TitleUI/SettingsVideoMenu/SetVidOptions/FpsSlider.value * 10))]
	if Globals.current_settings["video"]["display"] == 0:
		$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.disabled = false
		for i in Globals.RESOLUTIONS:
			$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.add_item(i)
		$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.selected = Globals.current_settings["video"]["resolution"]
	else:
		$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.disabled = true
	$TitleUI/SettingsVideoMenu/SetVidOptions/VsyncButton.button_pressed = Globals.current_settings["video"]["vsync"]
	$TitleUI/SettingsVideoMenu/SetVidOptions/FpsButton.button_pressed = Globals.current_settings["video"]["show_fps"]
	if RenderingServer.get_video_adapter_name() != "":
		$TitleUI/SettingsVideoMenu/GpuLabel.text = tr("set_video_gpu") % [RenderingServer.get_video_adapter_name()]
	else:
		$TitleUI/SettingsVideoMenu/GpuLabel.text = tr("set_video_gpu") % [tr("set_video_gpu_noid")]
	SfxPlayer.play_effect("click-normal")

func _on_set_vid_apply_button_pressed() -> void:
	if !$TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.disabled:
		Globals.current_settings["video"]["resolution"] = $TitleUI/SettingsVideoMenu/SetVidOptions/SetVidResButton.selected
	Globals.current_settings["video"]["vsync"] = $TitleUI/SettingsVideoMenu/SetVidOptions/VsyncButton.button_pressed
	Globals.current_settings["video"]["fps_limit"] = $TitleUI/SettingsVideoMenu/SetVidOptions/FpsSlider.value
	Globals.current_settings["video"]["show_fps"] = $TitleUI/SettingsVideoMenu/SetVidOptions/FpsButton.button_pressed
	Globals.current_settings["video"]["display"] = $TitleUI/SettingsVideoMenu/SetVidOptions/SetVidDispButton.selected
	$TitleUI/SettingsVideoMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	Globals.apply_settings()
	Globals.save_settings()
	if Globals.current_settings["video"]["display"] in [0, 1]:
		Globals.center_window()
	SfxPlayer.play_effect("click-normal")

func _on_aud_button_pressed() -> void:
	$TitleUI/SettingsMenu.visible = false
	$TitleUI/SettingsAudioMenu.visible = true
	$TitleUI/SettingsAudioMenu/SetAudOptions/VolSlider.value = Globals.current_settings["audio"]["master_volume"] * 100
	$TitleUI/SettingsAudioMenu/SetAudOptions/BgmVolSlider.value = Globals.current_settings["audio"]["bgm_volume"] * 100
	$TitleUI/SettingsAudioMenu/SetAudOptions/SfxVolSlider.value = Globals.current_settings["audio"]["sfx_volume"] * 100
	$TitleUI/SettingsAudioMenu/SetAudOptions/VolLabel.text = tr("set_audio_volume") % [Globals.current_settings["audio"]["master_volume"] * 100]
	$TitleUI/SettingsAudioMenu/SetAudOptions/BgmVolLabel.text = tr("set_audio_bgm_volume") % [Globals.current_settings["audio"]["bgm_volume"] * 100]
	$TitleUI/SettingsAudioMenu/SetAudOptions/SfxVolLabel.text = tr("set_audio_sfx_volume") % [Globals.current_settings["audio"]["sfx_volume"] * 100]
	SfxPlayer.play_effect("click-normal")

func _on_set_aud_back_button_pressed() -> void:
	$TitleUI/SettingsAudioMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	SfxPlayer.play_effect("click-back")

func _on_vol_slider_drag_ended(value_changed: bool) -> void:
	# change master volume
	if value_changed:
		Globals.current_settings["audio"]["master_volume"] = $TitleUI/SettingsAudioMenu/SetAudOptions/VolSlider.value / 100.0
		Globals.apply_settings()
		$TitleUI/SettingsAudioMenu/SetAudOptions/VolLabel.text = tr("set_audio_volume") % [Globals.current_settings["audio"]["master_volume"] * 100]
		Globals.save_settings()
	SfxPlayer.play_effect("click-normal")

func _on_bgm_vol_slider_drag_ended(value_changed: bool) -> void:
	# change music volume
	if value_changed:
		Globals.current_settings["audio"]["bgm_volume"] = $TitleUI/SettingsAudioMenu/SetAudOptions/BgmVolSlider.value / 100.0
		Globals.apply_settings()
		$TitleUI/SettingsAudioMenu/SetAudOptions/BgmVolLabel.text = tr("set_audio_bgm_volume") % [Globals.current_settings["audio"]["bgm_volume"] * 100]
		Globals.save_settings()
	SfxPlayer.play_effect("click-normal")

func _on_sfx_vol_slider_drag_ended(value_changed: bool) -> void:
	# change sfx volume
	if value_changed:
		Globals.current_settings["audio"]["sfx_volume"] = $TitleUI/SettingsAudioMenu/SetAudOptions/SfxVolSlider.value / 100.0
		Globals.apply_settings()
		$TitleUI/SettingsAudioMenu/SetAudOptions/SfxVolLabel.text = tr("set_audio_sfx_volume") % [Globals.current_settings["audio"]["sfx_volume"] * 100]
		Globals.save_settings()
	SfxPlayer.play_effect("click-normal")
	SfxPlayer.test_sound()

func _on_set_gen_back_button_pressed() -> void:
	$TitleUI/SettingsGeneralMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	SfxPlayer.play_effect("click-back")

func _on_gen_button_pressed() -> void:
	$TitleUI/SettingsMenu.visible = false
	$TitleUI/SettingsGeneralMenu.visible = true
	$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.clear()
	for i in len(Globals.LANGUAGES):
		$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.add_item(Globals.LANGUAGES[i])
	$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.selected = Globals.current_settings["general"]["language"]
	SfxPlayer.play_effect("click-normal")

func _on_game_dir_button_pressed() -> void:
	OS.shell_show_in_file_manager(Globals.datapath)
	SfxPlayer.play_effect("click-normal")

func _on_lang_button_item_selected(index: int) -> void:
	Globals.current_settings["general"]["language"] = index
	Globals.apply_settings()
	$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.clear()
	for i in len(Globals.LANGUAGES):
		$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.add_item(Globals.LANGUAGES[i])
	$TitleUI/SettingsGeneralMenu/SetGenOptions/LangButton.selected = Globals.current_settings["general"]["language"]
	Globals.save_settings()
	SfxPlayer.play_effect("click-normal")

func _on_fps_slider_drag_ended(value_changed: bool) -> void:
	if value_changed:
		if $TitleUI/SettingsVideoMenu/SetVidOptions/FpsSlider.value < 1:
			$TitleUI/SettingsVideoMenu/SetVidOptions/FpsLabel.text = tr("set_video_fpslimit") % [tr("set_video_fpslimit_nolimit")]
		else:
			$TitleUI/SettingsVideoMenu/SetVidOptions/FpsLabel.text = tr("set_video_fpslimit") % [str(int($TitleUI/SettingsVideoMenu/SetVidOptions/FpsSlider.value * 10))]
	SfxPlayer.play_effect("click-normal")

func _on_set_inp_back_button_pressed() -> void:
	$TitleUI/SettingsInputMenu.visible = false
	$TitleUI/SettingsMenu.visible = true
	SfxPlayer.play_effect("click-back")


func _on_inp_button_pressed() -> void:
	$TitleUI/SettingsMenu.visible = false
	$TitleUI/SettingsInputMenu.visible = true
	$TitleUI/SettingsInputMenu/SetInpOptions/RumbButton.selected = Globals.current_settings["input"]["rumble"]
	SfxPlayer.play_effect("click-normal")

func _on_rumb_button_item_selected(index: int) -> void:
	Globals.current_settings["input"]["rumble"] = index
	Globals.apply_settings()
	Globals.save_settings()
	SfxPlayer.play_effect("click-normal")

func _on_feed_button_pressed() -> void:
	OS.shell_open("https://github.com/odsoft/AwesomeStickmanVenture")
	SfxPlayer.play_effect("click-normal")


func _on_erase_no_button_pressed() -> void:
	$TitleUI/SettingsGeneralMenu/EraseConfirm.visible = false
	SfxPlayer.play_effect("click-back")


func _on_erase_yes_button_pressed() -> void:
	$TitleUI/SettingsGeneralMenu/EraseConfirm.visible = false
	Globals.initialize_settings()
	Globals.save_settings()
	$TitleUI/SettingsGeneralMenu.visible = false
	$TitleUI/TitleMenu.visible = true
	SfxPlayer.play_effect("click-normal")


func _on_erase_set_button_pressed() -> void:
	$TitleUI/SettingsGeneralMenu/EraseConfirm.visible = true
	SfxPlayer.play_effect("click-normal")


func _on_contact_button_pressed() -> void:
	OS.shell_open("mailto:odsoftdev@pm.me")
	SfxPlayer.play_effect("click-normal")


func _on_vsync_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		SfxPlayer.play_effect("click-normal")
	else:
		SfxPlayer.play_effect("click-back")


func _on_fps_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		SfxPlayer.play_effect("click-normal")
	else:
		SfxPlayer.play_effect("click-back")


func _on_new_button_pressed() -> void:
	$TitleUI/TitleMenu.visible = false
	$TitleUI/NewGameMenu.visible = true
	SfxPlayer.play_effect("click-normal")
	Globals.current_save_data = Globals.SAVE_TEMPLATE.duplicate(true)


func _on_new_game_back_button_pressed() -> void:
	$TitleUI/NewGameMenu.visible = false
	$TitleUI/TitleMenu.visible = true
	SfxPlayer.play_effect("click-back")
	Globals.current_save_data.clear()
