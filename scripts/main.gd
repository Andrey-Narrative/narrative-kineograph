extends Control

var styles_list: Array = []
var reactions_list: Array = []
var loaded_image: Image = null
var sliced_textures: Array[ImageTexture] = []
var sliced_images: Array = []

var sequence: Array[Dictionary] = []
var current_seq_pos: int = 0
var play_direction: int = 1
var current_hold_tick: int = 0
var selected_seq_pos: int = 0

var anim_accumulator: float = 0.0
var scene_elapsed: float = 0.0
var is_playing: bool = true
var current_lang: String = "ru"

var lang_btn: Button
var title_lbl: Label
var load_btn_ref: Button
var slice_btn_ref: Button
var play_btn_ref: Button
var export_btn_ref: Button
var video_btn_ref: Button
var copy_btn_ref: Button
var audio_btn_ref: Button
var left_hdr_lbl: Label
var right_hdr_lbl: Label
var timeline_hdr_lbl: Label

var I18N := {
	"ru": {
		"title": "NARRATIVE KINEOGRAPH (MVP 1.0) • Цифровой кинеограф — Андрей Нарратив (Andrey Narrativ)",
		"scene_def": "человек в пальто идёт против ветра, выразительное движение",
		"copy": "📋 Промпт",
		"load": "📂 Сетка",
		"align": "Автоцентр",
		"onion": "Калька [O]",
		"slice": "✂️ Нарезать",
		"play": "⏯ Пуск [Space]",
		"export": "💾 PNG",
		"video": "🎬 MP4 / GIF",
		"cut_ph": "Текст перебивки / афоризм (для склейки сеток)...",
		"cut_chk": "Стоп-перебивка",
		"audio": "🎙️ Звук (MP3/OGG/WAV)",
		"left_hdr": "ИСХОДНЫЙ ЛИСТ СЕТКИ (РАЗМЕТКА КАДРОВ)",
		"right_hdr": "ЖИВОЙ КИНЕОГРАФ (ПРЕДПРОСМОТР АНИМАЦИИ)",
		"tl_hdr": "МОНТАЖ: ЛКМ выбор • ПКМ/[X] вкл/выкл • </> порядок • [H] пауза 1x-4x • [←/→] кадр • [Shift+Стрелки] сдвиг",
		"status_ready": "Статус: Готово (MVP 1.0). Поддержка 1-60 FPS, форматов 9:16 / 16:9 и рендера MP4/GIF.",
		"status_copied": "Статус: Промпт скопирован в буфер обмена!"
	},
	"en": {
		"title": "NARRATIVE KINEOGRAPH (MVP 1.0) • Digital Kineograph — Andrey Narrativ",
		"scene_def": "a man in a coat walking against the wind, expressive motion",
		"copy": "📋 Prompt",
		"load": "📂 Load Sheet",
		"align": "Auto-Center",
		"onion": "Onion [O]",
		"slice": "✂️ Slice",
		"play": "⏯ Play [Space]",
		"export": "💾 PNG",
		"video": "🎬 MP4 / GIF",
		"cut_ph": "Intertitle / aphorism text (for bridging grids)...",
		"cut_chk": "Stop-Intertitle",
		"audio": "🎙️ Audio (MP3/OGG/WAV)",
		"left_hdr": "SOURCE SPRITE SHEET (FRAME GRID)",
		"right_hdr": "LIVE KINEOGRAPH (ANIMATION PREVIEW)",
		"tl_hdr": "SEQUENCER: LMB select • RMB/[X] toggle • </> order • [H] hold 1x-4x • [←/→] step • [Shift+Arrows] nudge",
		"status_ready": "Status: Ready (MVP 1.0). Supports 1-60 FPS, 9:16 / 16:9 ratios and MP4/GIF export.",
		"status_copied": "Status: Prompt copied to clipboard!"
	},
	"es": {
		"title": "NARRATIVE KINEOGRAPH (MVP 1.0) • Cineógrafo Digital — Andrey Narrativ",
		"scene_def": "un hombre con abrigo caminando contra el viento, movimiento expresivo",
		"copy": "📋 Prompt",
		"load": "📂 Cargar",
		"align": "Auto-Centrar",
		"onion": "Cebolla [O]",
		"slice": "✂️ Cortar",
		"play": "⏯ Play [Space]",
		"export": "💾 PNG",
		"video": "🎬 MP4 / GIF",
		"cut_ph": "Texto de intertítulo / aforismo (para unir escenas)...",
		"cut_chk": "Modo Intertítulo",
		"audio": "🎙️ Voz (MP3/OGG/WAV)",
		"left_hdr": "HOJA ORIGINAL (CUADRÍCULA DE FOTOGRAMAS)",
		"right_hdr": "CINEÓGRAFO EN VIVO (VISTA PREVIA)",
		"tl_hdr": "SECUENCIADOR: Clic elegir • Der/[X] activar • </> orden • [H] pausa • [←/→] paso • [Shift+Flechas] mover",
		"status_ready": "Estado: Listo (MVP 1.0). Soporta 1-60 FPS, formatos 9:16 / 16:9 y exportación MP4/GIF.",
		"status_copied": "Estado: ¡Prompt copiado al portapapeles!"
	}
}

var scene_input: LineEdit
var style_option: OptionButton
var grid_option: OptionButton
var ratio_option: OptionButton
var prompt_box: TextEdit
var cols_spin: SpinBox
var rows_spin: SpinBox
var crop_spin: SpinBox
var fps_spin: SpinBox
var jitter_spin: SpinBox
var loop_mode_option: OptionButton
var align_check: CheckBox
var onion_check: CheckBox
var offset_x_spin: SpinBox
var offset_y_spin: SpinBox

var fx1_option: OptionButton
var fx2_option: OptionButton
var emoji_option: OptionButton
var fx_items: Array = []
var emoji_items: Array = []
var cutaway_input: LineEdit
var cutaway_mode_check: CheckBox
var source_rect: TextureRect
var onion_rect: TextureRect
var preview_rect: TextureRect
var overlay_control: Control
var timeline_hbox: HBoxContainer
var reel_hbox: HBoxContainer
var reel_hdr_lbl: Label
var scene_dur_spin: SpinBox
var add_scene_btn: Button
var build_film_btn: Button
var storyboard_reel: Array[Dictionary] = []
var status_label: Label
var file_dialog: FileDialog
var multi_file_dialog: FileDialog
var multi_btn_ref: Button
var audio_dialog: FileDialog
var audio_player: AudioStreamPlayer
var loaded_audio_path: String = ""

func _ready() -> void:
	_load_packs()
	_build_ui()
	_update_prompt()
	_generate_demo_sheet()

func _load_packs() -> void:
	styles_list.clear()
	var f_styles := FileAccess.open("res://packs/styles/core_styles.json", FileAccess.READ)
	if f_styles:
		var parsed = JSON.parse_string(f_styles.get_as_text())
		if typeof(parsed) == TYPE_DICTIONARY and parsed.has("styles"):
			styles_list = parsed["styles"]
	reactions_list.clear()
	var dir := DirAccess.open("res://packs/reactions")
	if dir:
		dir.list_dir_begin()
		var folder := dir.get_next()
		while folder != "":
			if dir.current_is_dir() and not folder.begins_with("."):
				var p_path := "res://packs/reactions/" + folder + "/pack.json"
				if FileAccess.file_exists(p_path):
					var f_pack := FileAccess.open(p_path, FileAccess.READ)
					var p_data = JSON.parse_string(f_pack.get_as_text())
					if typeof(p_data) == TYPE_DICTIONARY and p_data.has("reactions"):
						for r in p_data["reactions"]:
							r["_pack_dir"] = "res://packs/reactions/" + folder + "/"
							reactions_list.append(r)
			folder = dir.get_next()

func _build_ui() -> void:
	get_window().size = Vector2i(1360, 860)
	get_window().files_dropped.connect(_on_os_files_dropped)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.07, 0.08)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 7)
	margin.add_child(root_vbox)

	var top_bar := HBoxContainer.new()
	root_vbox.add_child(top_bar)

	title_lbl = Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 15)
	title_lbl.add_theme_color_override("font_color", Color(0.94, 0.89, 0.76))
	top_bar.add_child(title_lbl)

	lang_btn = _make_btn("🌐 RU", Color(0.26, 0.30, 0.36), 95)
	lang_btn.pressed.connect(_cycle_language)
	top_bar.add_child(lang_btn)

	var card1 := _make_card(root_vbox)
	var p_hbox := HBoxContainer.new()
	p_hbox.add_theme_constant_override("separation", 6)
	card1.add_child(p_hbox)

	scene_input = LineEdit.new()
	scene_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene_input.custom_minimum_size = Vector2(180, 32)
	scene_input.text_changed.connect(func(_t): _update_prompt())
	p_hbox.add_child(scene_input)

	style_option = OptionButton.new()
	style_option.custom_minimum_size = Vector2(185, 32)
	for s in styles_list:
		style_option.add_item(s.get("title", "Style"))
	style_option.item_selected.connect(func(_i): _update_prompt())
	p_hbox.add_child(style_option)

	grid_option = OptionButton.new()
	grid_option.custom_minimum_size = Vector2(105, 32)
	grid_option.add_item("3x3 (9)")
	grid_option.add_item("4x3 (12)")
	grid_option.add_item("4x4 (16)")
	grid_option.item_selected.connect(func(i):
		if i == 0: cols_spin.set_value_no_signal(3); rows_spin.set_value_no_signal(3)
		elif i == 1: cols_spin.set_value_no_signal(4); rows_spin.set_value_no_signal(3)
		elif i == 2: cols_spin.set_value_no_signal(4); rows_spin.set_value_no_signal(4)
		_update_prompt()
		if loaded_image == null or loaded_image.get_width() <= 1000: _generate_demo_sheet()
		else: _slice_sheet()
	)
	p_hbox.add_child(grid_option)

	ratio_option = OptionButton.new()
	ratio_option.custom_minimum_size = Vector2(130, 32)
	ratio_option.add_item("1:1 Квадрат")
	ratio_option.add_item("9:16 Shorts")
	ratio_option.add_item("16:9 Видео")
	ratio_option.add_item("3:4 Портрет")
	ratio_option.item_selected.connect(func(_i):
		_update_prompt()
		_generate_demo_sheet()
	)
	p_hbox.add_child(ratio_option)

	copy_btn_ref = _make_btn("📋 Промпт", Color(0.18, 0.42, 0.72), 120)
	copy_btn_ref.pressed.connect(func():
		DisplayServer.clipboard_set(prompt_box.text)
		status_label.text = I18N[current_lang]["status_copied"]
	)
	p_hbox.add_child(copy_btn_ref)

	prompt_box = TextEdit.new()
	prompt_box.custom_minimum_size = Vector2(0, 44)
	prompt_box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	card1.add_child(prompt_box)

	var card2 := _make_card(root_vbox)
	var c_flow := HFlowContainer.new()
	c_flow.add_theme_constant_override("h_separation", 7)
	c_flow.add_theme_constant_override("v_separation", 5)
	card2.add_child(c_flow)

	load_btn_ref = _make_btn("📂 Сетка", Color(0.22, 0.48, 0.78), 95)
	load_btn_ref.pressed.connect(func(): file_dialog.popup_centered(Vector2i(800, 520)))
	c_flow.add_child(load_btn_ref)

	multi_btn_ref = _make_btn("🖼️ Кадры", Color(0.25, 0.42, 0.68), 95)
	multi_btn_ref.pressed.connect(func(): multi_file_dialog.popup_centered(Vector2i(800, 520)))
	c_flow.add_child(multi_btn_ref)

	cols_spin = _make_spin(c_flow, "Cols:", 3, 1, 10, 1, true)
	rows_spin = _make_spin(c_flow, "Rows:", 3, 1, 10, 1, true)
	crop_spin = _make_spin(c_flow, "Crop%:", 3, 0, 25, 1, true)
	fps_spin = _make_spin(c_flow, "FPS:", 10, 0.1, 60, 0.25, false)
	fps_spin.custom_minimum_size = Vector2(72, 30)
	jitter_spin = _make_spin(c_flow, "Jitter:", 1, 0, 12, 1, false)

	loop_mode_option = OptionButton.new()
	loop_mode_option.custom_minimum_size = Vector2(118, 32)
	loop_mode_option.add_item("🔁 Loop")
	loop_mode_option.add_item("↔️ Ping-Pong")
	loop_mode_option.add_item("◀️ Reverse")
	loop_mode_option.item_selected.connect(func(_i): play_direction = 1)
	c_flow.add_child(loop_mode_option)

	align_check = CheckBox.new()
	align_check.button_pressed = true
	align_check.custom_minimum_size = Vector2(100, 32)
	align_check.toggled.connect(func(_b): _slice_sheet())
	c_flow.add_child(align_check)

	onion_check = CheckBox.new()
	onion_check.button_pressed = false
	onion_check.custom_minimum_size = Vector2(105, 32)
	onion_check.toggled.connect(func(_b): _refresh_preview_display())
	c_flow.add_child(onion_check)

	offset_x_spin = _make_spin(c_flow, "X:", 0, -250, 250, 2, false)
	offset_x_spin.value_changed.connect(_on_manual_offset_changed)
	offset_y_spin = _make_spin(c_flow, "Y:", 0, -250, 250, 2, false)
	offset_y_spin.value_changed.connect(_on_manual_offset_changed)

	slice_btn_ref = _make_btn("✂️ Нарезать", Color(0.32, 0.34, 0.38), 115)
	slice_btn_ref.pressed.connect(_slice_sheet)
	c_flow.add_child(slice_btn_ref)

	play_btn_ref = _make_btn("⏯ Пуск", Color(0.55, 0.40, 0.16), 130)
	play_btn_ref.pressed.connect(_toggle_playback)
	c_flow.add_child(play_btn_ref)

	export_btn_ref = _make_btn("💾 PNG", Color(0.18, 0.54, 0.34), 85)
	export_btn_ref.pressed.connect(_export_frames)
	c_flow.add_child(export_btn_ref)

	video_btn_ref = _make_btn("🎬 MP4 / GIF", Color(0.62, 0.24, 0.36), 115)
	video_btn_ref.pressed.connect(_export_video_and_gif)
	c_flow.add_child(video_btn_ref)

	scene_dur_spin = _make_spin(c_flow, "Сек:", 6, 1, 180, 1, false)
	add_scene_btn = _make_btn("➕ В сценарий", Color(0.24, 0.50, 0.45), 130)
	add_scene_btn.pressed.connect(_add_current_to_reel)
	c_flow.add_child(add_scene_btn)

	build_film_btn = _make_btn("🎞️ Собрать фильм", Color(0.72, 0.36, 0.14), 155)
	build_film_btn.pressed.connect(_export_full_film)
	c_flow.add_child(build_film_btn)

	var card3 := _make_card(root_vbox)
	var r_hbox := HBoxContainer.new()
	r_hbox.add_theme_constant_override("separation", 8)
	card3.add_child(r_hbox)

	fx_items.clear(); emoji_items.clear()
	for r in reactions_list:
		if r.get("group", "fx") == "emoji": emoji_items.append(r)
		else: fx_items.append(r)
	fx1_option = OptionButton.new()
	fx1_option.custom_minimum_size = Vector2(135, 32)
	for r in fx_items: fx1_option.add_item(r.get("title", "FX"))
	r_hbox.add_child(fx1_option)
	fx2_option = OptionButton.new()
	fx2_option.custom_minimum_size = Vector2(135, 32)
	for r in fx_items: fx2_option.add_item(r.get("title", "FX"))
	r_hbox.add_child(fx2_option)
	emoji_option = OptionButton.new()
	emoji_option.custom_minimum_size = Vector2(135, 32)
	for r in emoji_items: emoji_option.add_item(r.get("title", "Emoji"))
	r_hbox.add_child(emoji_option)

	cutaway_input = LineEdit.new()
	cutaway_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cutaway_input.custom_minimum_size = Vector2(180, 32)
	cutaway_input.text_changed.connect(func(new_t: String):
		scene_elapsed = 0.0
		var cues := _parse_subtitle_cues(new_t)
		if cues.size() > 1: scene_dur_spin.value = ceilf(cues[-1]["end"])
		overlay_control.queue_redraw()
	)
	r_hbox.add_child(cutaway_input)

	cutaway_mode_check = CheckBox.new()
	cutaway_mode_check.custom_minimum_size = Vector2(145, 32)
	r_hbox.add_child(cutaway_mode_check)

	audio_btn_ref = _make_btn("🎙️ Звук (MP3/OGG/WAV)", Color(0.42, 0.28, 0.58), 185)
	audio_btn_ref.pressed.connect(func(): audio_dialog.popup_centered(Vector2i(800, 520)))
	r_hbox.add_child(audio_btn_ref)

	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	var left_box := _make_viewport_box(split, "")
	left_hdr_lbl = left_box.get_child(0)
	source_rect = TextureRect.new()
	source_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	source_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	source_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	left_box.add_child(source_rect)

	var right_box := _make_viewport_box(split, "")
	right_hdr_lbl = right_box.get_child(0)
	var stage := Control.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	right_box.add_child(stage)

	onion_rect = TextureRect.new()
	onion_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	onion_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	onion_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	onion_rect.modulate = Color(1.0, 0.35, 0.35, 0.35)
	onion_rect.visible = false
	stage.add_child(onion_rect)

	preview_rect = TextureRect.new()
	preview_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stage.add_child(preview_rect)

	overlay_control = Control.new()
	overlay_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_control.draw.connect(_draw_overlay)
	stage.add_child(overlay_control)

	var card_tl := _make_card(root_vbox)
	timeline_hdr_lbl = Label.new()
	timeline_hdr_lbl.add_theme_font_size_override("font_size", 11)
	timeline_hdr_lbl.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
	card_tl.add_child(timeline_hdr_lbl)

	var tl_scroll := ScrollContainer.new()
	tl_scroll.custom_minimum_size = Vector2(0, 104)
	tl_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_tl.add_child(tl_scroll)

	timeline_hbox = HBoxContainer.new()
	timeline_hbox.add_theme_constant_override("separation", 6)
	tl_scroll.add_child(timeline_hbox)

	reel_hdr_lbl = Label.new()
	reel_hdr_lbl.text = "СЦЕНАРНЫЙ ПЛЕЙЛИСТ (МУЛЬТИ-СЦЕНЫ ДЛЯ ДЛИННОГО ФИЛЬМА — 0 сцен, 0 сек):"
	reel_hdr_lbl.add_theme_font_size_override("font_size", 11)
	reel_hdr_lbl.add_theme_color_override("font_color", Color(0.95, 0.78, 0.45))
	card_tl.add_child(reel_hdr_lbl)

	var reel_scroll := ScrollContainer.new()
	reel_scroll.custom_minimum_size = Vector2(0, 74)
	reel_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card_tl.add_child(reel_scroll)

	reel_hbox = HBoxContainer.new()
	reel_hbox.add_theme_constant_override("separation", 6)
	reel_scroll.add_child(reel_hbox)

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color(0.65, 0.88, 0.65))
	root_vbox.add_child(status_label)

	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	file_dialog.file_selected.connect(_on_image_selected)
	add_child(file_dialog)

	multi_file_dialog = FileDialog.new()
	multi_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILES
	multi_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	multi_file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	multi_file_dialog.files_selected.connect(_on_multi_images_selected)
	add_child(multi_file_dialog)

	audio_dialog = FileDialog.new()
	audio_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	audio_dialog.access = FileDialog.ACCESS_FILESYSTEM
	audio_dialog.filters = PackedStringArray(["*.mp3, *.ogg, *.wav ; Audio"])
	audio_dialog.file_selected.connect(_on_audio_selected)
	add_child(audio_dialog)

	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

	_apply_language()


func _parse_subtitle_cues(raw_text: String) -> Array[Dictionary]:
	var cues: Array[Dictionary] = []
	var clean := raw_text.replace("\n", "|").strip_edges()
	if clean == "": return cues
	var parts := clean.split("|", false)
	var t_cursor := 0.0
	for part in parts:
		var s := part.strip_edges()
		if s == "": continue
		var dur := 0.0
		var line_txt := s
		var colon_idx := s.find(":")
		if colon_idx > 0 and colon_idx <= 6:
			var prefix := s.substr(0, colon_idx).strip_edges().replace(",", ".")
			if prefix.is_valid_float():
				dur = maxf(0.5, prefix.to_float())
				line_txt = s.substr(colon_idx + 1).strip_edges()
		if dur <= 0.0:
			dur = maxf(2.5, float(line_txt.length()) / 14.0)
		cues.append({"start": t_cursor, "end": t_cursor + dur, "dur": dur, "text": line_txt})
		t_cursor += dur
	return cues

func _get_active_subtitle(raw_text: String, elapsed_sec: float) -> String:
	var cues := _parse_subtitle_cues(raw_text)
	if cues.is_empty(): return ""
	var total_d: float = cues[-1]["end"]
	var t := fmod(elapsed_sec, maxf(0.1, total_d))
	for c in cues:
		if t >= c["start"] and t < c["end"]:
			return c["text"]
	return cues[-1]["text"]

func _toggle_playback() -> void:
	is_playing = not is_playing
	if audio_player.stream:
		audio_player.stream_paused = not is_playing

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is LineEdit or focus_owner is TextEdit:
		return
	if sequence.is_empty():
		return

	var k: Key = event.keycode
	if k == KEY_SPACE:
		_toggle_playback()
		get_viewport().set_input_as_handled()
	elif k == KEY_O:
		onion_check.button_pressed = not onion_check.button_pressed
		get_viewport().set_input_as_handled()
	elif k == KEY_X or k == KEY_DELETE or k == KEY_BACKSPACE:
		var idx := clampi(selected_seq_pos, 0, sequence.size() - 1)
		sequence[idx]["enabled"] = not sequence[idx]["enabled"]
		_rebuild_timeline()
		_refresh_preview_display()
		get_viewport().set_input_as_handled()
	elif k == KEY_H:
		var idx := clampi(selected_seq_pos, 0, sequence.size() - 1)
		sequence[idx]["hold"] = (sequence[idx]["hold"] % 4) + 1
		_rebuild_timeline()
		get_viewport().set_input_as_handled()
	elif event.shift_pressed and (k == KEY_LEFT or k == KEY_RIGHT or k == KEY_UP or k == KEY_DOWN):
		var step_px := 2.0
		if k == KEY_LEFT: offset_x_spin.value -= step_px
		elif k == KEY_RIGHT: offset_x_spin.value += step_px
		elif k == KEY_UP: offset_y_spin.value -= step_px
		elif k == KEY_DOWN: offset_y_spin.value += step_px
		get_viewport().set_input_as_handled()
	elif k == KEY_LEFT or k == KEY_RIGHT:
		is_playing = false
		var dir := 1 if k == KEY_RIGHT else -1
		selected_seq_pos = (selected_seq_pos + dir + sequence.size()) % sequence.size()
		current_seq_pos = selected_seq_pos
		_sync_offset_spins()
		_rebuild_timeline()
		_refresh_preview_display()
		get_viewport().set_input_as_handled()

func _cycle_language() -> void:
	current_lang = "en" if current_lang == "ru" else ("es" if current_lang == "en" else "ru")
	_apply_language()

func _apply_language() -> void:
	var d: Dictionary = I18N[current_lang]
	lang_btn.text = "🌐 " + current_lang.to_upper()
	title_lbl.text = d["title"]
	if scene_input.text == "" or scene_input.text == I18N["ru"]["scene_def"] or scene_input.text == I18N["en"]["scene_def"] or scene_input.text == I18N["es"]["scene_def"]:
		scene_input.text = d["scene_def"]
	copy_btn_ref.text = d["copy"]
	load_btn_ref.text = d["load"]
	align_check.text = d["align"]
	onion_check.text = d["onion"]
	slice_btn_ref.text = d["slice"]
	play_btn_ref.text = d["play"]
	export_btn_ref.text = d["export"]
	video_btn_ref.text = d["video"]
	cutaway_input.placeholder_text = "Фраза 1 | Фраза 2  или  3.5: Первая фраза | 5: Вторая..."
	cutaway_mode_check.text = d["cut_chk"]
	audio_btn_ref.text = d["audio"]
	left_hdr_lbl.text = d["left_hdr"]
	right_hdr_lbl.text = d["right_hdr"]
	timeline_hdr_lbl.text = d["tl_hdr"]
	status_label.text = d["status_ready"]
	_update_prompt()

func _make_card(parent: Control) -> VBoxContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.15)
	sb.border_color = Color(0.24, 0.26, 0.30)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(6)
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	pc.add_child(vb)
	return vb

func _make_btn(text_lbl: String, col: Color, min_w: int) -> Button:
	var b := Button.new()
	b.text = text_lbl
	b.custom_minimum_size = Vector2(min_w, 32)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(5)
	b.add_theme_stylebox_override("normal", sb)
	var sb_h := sb.duplicate()
	sb_h.bg_color = col.lightened(0.15)
	b.add_theme_stylebox_override("hover", sb_h)
	return b

func _make_viewport_box(parent: Control, header: String) -> VBoxContainer:
	var pc := PanelContainer.new()
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.06)
	sb.border_color = Color(0.22, 0.24, 0.28)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(6)
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	pc.add_child(vb)
	var lbl := Label.new()
	lbl.text = header
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.65, 0.68, 0.72))
	vb.add_child(lbl)
	return vb

func _make_spin(parent: Control, lbl_text: String, val: float, min_v: float, max_v: float, step_v: float, reslice: bool) -> SpinBox:
	var l := Label.new()
	l.text = lbl_text
	parent.add_child(l)
	var sb := SpinBox.new()
	sb.min_value = min_v
	sb.max_value = max_v
	sb.step = step_v
	sb.value = val
	sb.custom_minimum_size = Vector2(60, 30)
	if reslice:
		sb.value_changed.connect(func(_v): _slice_sheet())
	parent.add_child(sb)
	return sb

func _update_prompt() -> void:
	var idx := style_option.selected
	var suffix: String = styles_list[idx].get("prompt_suffix", "") if (idx >= 0 and idx < styles_list.size()) else ""
	var g_txt := "3x3 grid of 9 frames"
	if grid_option.selected == 1: g_txt = "4x3 grid of 12 frames"
	elif grid_option.selected == 2: g_txt = "4x4 grid of 16 frames"
	var r_txt := "square 1:1 panels (--ar 1:1)"
	if ratio_option.selected == 1: r_txt = "vertical 9:16 portrait panels for mobile shorts (--ar 9:16)"
	elif ratio_option.selected == 2: r_txt = "widescreen 16:9 cinematic panels (--ar 16:9)"
	elif ratio_option.selected == 3: r_txt = "vertical 3:4 book-page panels (--ar 3:4)"
	prompt_box.text = "Animation keyframe storyboard grid, %s, %s. Fixed camera angle, identical character face and clothes in every panel, subtle step-by-step motion: %s. %s. Clean panel dividers, no text, no speech bubbles." % [g_txt, r_txt, scene_input.text.strip_edges(), suffix]

func _generate_demo_sheet() -> void:
	var c_cnt := int(cols_spin.value)
	var r_cnt := int(rows_spin.value)
	var total: int = max(1, c_cnt * r_cnt - 1)
	var cell_w := 200
	var cell_h := 200
	if ratio_option.selected == 1: cell_w = 135; cell_h = 240
	elif ratio_option.selected == 2: cell_w = 240; cell_h = 135
	elif ratio_option.selected == 3: cell_w = 165; cell_h = 220
	var img := Image.create(cell_w * c_cnt, cell_h * r_cnt, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.93, 0.90, 0.84))
	for row in range(r_cnt):
		for col in range(c_cnt):
			var idx := row * c_cnt + col
			var ox := col * cell_w
			var oy := row * cell_h
			var cx := ox + int(cell_w * 0.25) + idx * int(cell_w * 0.06)
			var cy := oy + int(cell_h * 0.65) - int(sin(float(idx) / float(total) * PI) * (cell_h * 0.25))
			var ground_y := oy + int(cell_h * 0.8)
			for x in range(ox + 12, ox + cell_w - 12):
				img.set_pixel(x, ground_y, Color(0.2, 0.2, 0.2))
			for y in range(ground_y - 35, ground_y):
				img.set_pixel(ox + int(cell_w * 0.58), y, Color(0.75, 0.2, 0.15))
			for dy in range(-20, 16):
				img.set_pixel(cx, cy + dy, Color(0.1, 0.1, 0.15))
				img.set_pixel(cx + 1, cy + dy, Color(0.1, 0.1, 0.15))
			for dx in range(-16, 22):
				img.set_pixel(cx + dx, cy - 4 + int(dx * 0.2), Color(0.15, 0.35, 0.65))
	loaded_image = img
	_slice_sheet()

func _on_multi_images_selected(paths: PackedStringArray) -> void:
	if paths.is_empty(): return
	var sorted_paths := Array(paths)
	sorted_paths.sort()
	var raw_imgs: Array = []
	var max_w := 64; var max_h := 64
	for p_str in sorted_paths:
		var im := Image.load_from_file(p_str)
		if im and not im.is_empty():
			im.convert(Image.FORMAT_RGBA8)
			raw_imgs.append(im)
			max_w = maxi(max_w, im.get_width())
			max_h = maxi(max_h, im.get_height())
	if raw_imgs.is_empty(): return
	sliced_textures.clear(); sliced_images.clear(); sequence.clear()
	var base_center := Vector2.ZERO; var has_base := false
	var sheet_preview := Image.create(max_w * raw_imgs.size(), max_h, false, Image.FORMAT_RGBA8)
	for i in range(raw_imgs.size()):
		var cell: Image = raw_imgs[i]
		if cell.get_width() != max_w or cell.get_height() != max_h:
			cell.resize(max_w, max_h, Image.INTERPOLATE_LANCZOS)
		sheet_preview.blit_rect(cell, Rect2i(0, 0, max_w, max_h), Vector2i(i * max_w, 0))
		if align_check.button_pressed:
			var center := _compute_center_of_mass(cell)
			if not has_base: base_center = center; has_base = true
			else:
				var shift := (base_center - center).clamp(Vector2(-max_w * 0.15, -max_h * 0.15), Vector2(max_w * 0.15, max_h * 0.15))
				cell = _shift_image(cell, Vector2i(int(shift.x), int(shift.y)))
		var idx := sliced_images.size()
		sliced_images.append(cell); sliced_textures.append(ImageTexture.create_from_image(cell))
		sequence.append({"tex_idx": idx, "enabled": true, "hold": 1, "offset": Vector2.ZERO})
	loaded_image = sheet_preview
	source_rect.texture = ImageTexture.create_from_image(sheet_preview)
	current_seq_pos = 0; selected_seq_pos = 0; play_direction = 1; current_hold_tick = 0
	_rebuild_timeline(); _sync_offset_spins(); _refresh_preview_display()
	status_label.text = "Статус: Загружено %d отдельных кадров (%dx%d px)" % [raw_imgs.size(), max_w, max_h]

func _on_image_selected(path: String) -> void:
	var img := Image.load_from_file(path)
	if img and not img.is_empty():
		img.convert(Image.FORMAT_RGBA8)
		loaded_image = img
		_slice_sheet()
		status_label.text = "Статус: Загружен лист %dx%d px (%s)" % [img.get_width(), img.get_height(), path.get_file()]

func _on_audio_selected(path: String) -> void:
	scene_elapsed = 0.0
	loaded_audio_path = path
	var ext := path.get_extension().to_lower()
	if ext == "mp3": audio_player.stream = AudioStreamMP3.load_from_file(path)
	elif ext == "ogg": audio_player.stream = AudioStreamOggVorbis.load_from_file(path)
	elif ext == "wav": audio_player.stream = AudioStreamWAV.load_from_file(path)
	if audio_player.stream:
		audio_player.play()
		status_label.text = "Статус: Аудио чтеца подключено — %s" % path.get_file()

func _slice_sheet() -> void:
	if loaded_image == null: return
	var cols := int(cols_spin.value)
	var rows := int(rows_spin.value)
	var crop_pct := crop_spin.value / 100.0
	var raw_w := float(loaded_image.get_width()) / cols
	var raw_h := float(loaded_image.get_height()) / rows
	var pad_x := int(raw_w * crop_pct)
	var pad_y := int(raw_h * crop_pct)
	var cell_w: int = max(8, int(raw_w - pad_x * 2))
	var cell_h: int = max(8, int(raw_h - pad_y * 2))
	var marked := loaded_image.duplicate()
	sliced_textures.clear(); sliced_images.clear(); sequence.clear()
	var base_center := Vector2.ZERO; var has_base := false
	for r in range(rows):
		for c in range(cols):
			var sx := int(c * raw_w + pad_x); var sy := int(r * raw_h + pad_y)
			_draw_rect_outline(marked, Rect2i(sx, sy, cell_w, cell_h), Color(0.95, 0.25, 0.25))
			var cell := loaded_image.get_region(Rect2i(sx, sy, cell_w, cell_h))
			if align_check.button_pressed:
				var center := _compute_center_of_mass(cell)
				if not has_base: base_center = center; has_base = true
				else:
					var shift := (base_center - center).clamp(Vector2(-cell_w * 0.15, -cell_h * 0.15), Vector2(cell_w * 0.15, cell_h * 0.15))
					cell = _shift_image(cell, Vector2i(int(shift.x), int(shift.y)))
			var idx := sliced_images.size()
			sliced_images.append(cell); sliced_textures.append(ImageTexture.create_from_image(cell))
			sequence.append({"tex_idx": idx, "enabled": true, "hold": 1, "offset": Vector2.ZERO})
	source_rect.texture = ImageTexture.create_from_image(marked)
	current_seq_pos = 0; selected_seq_pos = 0; play_direction = 1; current_hold_tick = 0
	_rebuild_timeline(); _sync_offset_spins(); _refresh_preview_display()

func _rebuild_timeline() -> void:
	for child in timeline_hbox.get_children(): child.queue_free()
	for i in range(sequence.size()):
		var item: Dictionary = sequence[i]
		var is_en: bool = item["enabled"]
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.18, 0.21) if is_en else Color(0.22, 0.10, 0.10)
		sb.border_color = Color(0.95, 0.78, 0.25) if (i == selected_seq_pos) else (Color(0.35, 0.38, 0.42) if is_en else Color(0.75, 0.2, 0.2))
		sb.set_border_width_all(2 if (i == selected_seq_pos) else 1)
		sb.set_corner_radius_all(4); sb.set_content_margin_all(3)
		card.add_theme_stylebox_override("panel", sb); timeline_hbox.add_child(card)
		var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 2); card.add_child(vb)
		var thumb_btn := TextureButton.new()
		thumb_btn.texture_normal = sliced_textures[item["tex_idx"]]
		thumb_btn.ignore_texture_size = true; thumb_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		thumb_btn.custom_minimum_size = Vector2(62, 52)
		thumb_btn.modulate = Color(1, 1, 1, 1.0) if is_en else Color(1, 0.4, 0.4, 0.4)
		thumb_btn.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed:
				if ev.button_index == MOUSE_BUTTON_LEFT:
					selected_seq_pos = i; current_seq_pos = i; is_playing = false
					_sync_offset_spins(); _rebuild_timeline(); _refresh_preview_display()
				elif ev.button_index == MOUSE_BUTTON_RIGHT:
					sequence[i]["enabled"] = not sequence[i]["enabled"]
					_rebuild_timeline(); _refresh_preview_display()
		)
		_attach_dnd(thumb_btn, "frame", i)
		vb.add_child(thumb_btn)
		var ctrl_row := HBoxContainer.new(); ctrl_row.add_theme_constant_override("separation", 2); vb.add_child(ctrl_row)
		var left_b := Button.new(); left_b.text = "<"; left_b.custom_minimum_size = Vector2(18, 20); left_b.disabled = (i == 0)
		left_b.pressed.connect(func():
			var tmp = sequence[i - 1]; sequence[i - 1] = sequence[i]; sequence[i] = tmp
			if selected_seq_pos == i: selected_seq_pos = i - 1
			_rebuild_timeline()
		)
		ctrl_row.add_child(left_b)
		var hold_b := Button.new(); hold_b.text = "%dx" % item["hold"]; hold_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; hold_b.custom_minimum_size = Vector2(24, 20)
		hold_b.pressed.connect(func(): sequence[i]["hold"] = (sequence[i]["hold"] % 4) + 1; _rebuild_timeline())
		ctrl_row.add_child(hold_b)
		var right_b := Button.new(); right_b.text = ">"; right_b.custom_minimum_size = Vector2(18, 20); right_b.disabled = (i == sequence.size() - 1)
		right_b.pressed.connect(func():
			var tmp = sequence[i + 1]; sequence[i + 1] = sequence[i]; sequence[i] = tmp
			if selected_seq_pos == i: selected_seq_pos = i + 1
			_rebuild_timeline()
		)
		ctrl_row.add_child(right_b)

func _sync_offset_spins() -> void:
	if selected_seq_pos >= 0 and selected_seq_pos < sequence.size():
		var off: Vector2 = sequence[selected_seq_pos]["offset"]
		offset_x_spin.set_value_no_signal(off.x); offset_y_spin.set_value_no_signal(off.y)

func _on_manual_offset_changed(_v: float) -> void:
	if selected_seq_pos >= 0 and selected_seq_pos < sequence.size():
		sequence[selected_seq_pos]["offset"] = Vector2(offset_x_spin.value, offset_y_spin.value)
		current_seq_pos = selected_seq_pos; _refresh_preview_display()

func _get_enabled_indices() -> Array[int]:
	var res: Array[int] = []
	for i in range(sequence.size()):
		if sequence[i]["enabled"]: res.append(i)
	return res

func _refresh_preview_display() -> void:
	if sequence.is_empty(): return
	var pos := clampi(current_seq_pos, 0, sequence.size() - 1)
	var item := sequence[pos]
	preview_rect.texture = sliced_textures[item["tex_idx"]]
	var j := jitter_spin.value if is_playing else 0.0
	preview_rect.position = item["offset"] + Vector2(randf_range(-j, j), randf_range(-j, j))
	if onion_check.button_pressed:
		var enabled := _get_enabled_indices()
		var idx_in_en := enabled.find(pos)
		if enabled.size() > 1 and idx_in_en != -1:
			var prev_item := sequence[enabled[(idx_in_en - 1 + enabled.size()) % enabled.size()]]
			onion_rect.texture = sliced_textures[prev_item["tex_idx"]]
			onion_rect.position = prev_item["offset"]; onion_rect.visible = true
		else: onion_rect.visible = false
	else: onion_rect.visible = false

func _compute_center_of_mass(img: Image) -> Vector2:
	var w := img.get_width(); var h := img.get_height(); var bg := img.get_pixel(0, 0)
	var sum := Vector2.ZERO; var weight := 0.0
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var p := img.get_pixel(x, y)
			var diff := absf(p.r - bg.r) + absf(p.g - bg.g) + absf(p.b - bg.b)
			if diff > 0.18: sum += Vector2(x, y) * diff; weight += diff
	return sum / weight if weight > 0.0 else Vector2(w * 0.5, h * 0.5)

func _shift_image(src: Image, offset: Vector2i) -> Image:
	var w := src.get_width(); var h := src.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.fill(src.get_pixel(0, 0)); out.blit_rect(src, Rect2i(0, 0, w, h), offset)
	return out

func _draw_rect_outline(img: Image, rect: Rect2i, col: Color) -> void:
	var x2: int = min(img.get_width() - 1, rect.position.x + rect.size.x - 1)
	var y2: int = min(img.get_height() - 1, rect.position.y + rect.size.y - 1)
	for x in range(rect.position.x, x2 + 1): img.set_pixel(x, rect.position.y, col); img.set_pixel(x, y2, col)
	for y in range(rect.position.y, y2 + 1): img.set_pixel(rect.position.x, y, col); img.set_pixel(x2, y, col)

func _process(delta: float) -> void:
	if not is_playing or sequence.is_empty(): return
	scene_elapsed += delta
	var enabled := _get_enabled_indices()
	if enabled.is_empty(): return
	var step: float = 1.0 / maxf(0.05, fps_spin.value)
	anim_accumulator += delta
	if anim_accumulator >= step:
		anim_accumulator = fmod(anim_accumulator, step)
		if not cutaway_mode_check.button_pressed:
			var cur_item := sequence[clampi(current_seq_pos, 0, sequence.size() - 1)]
			current_hold_tick += 1
			if current_hold_tick >= cur_item["hold"]:
				current_hold_tick = 0
				var idx_in_en := enabled.find(current_seq_pos)
				if idx_in_en == -1: idx_in_en = 0
				var mode := loop_mode_option.selected
				if mode == 0: idx_in_en = (idx_in_en + 1) % enabled.size()
				elif mode == 1 and enabled.size() > 1:
					idx_in_en += play_direction
					if idx_in_en >= enabled.size(): idx_in_en = enabled.size() - 2; play_direction = -1
					elif idx_in_en < 0: idx_in_en = 1; play_direction = 1
				elif mode == 2: idx_in_en = (idx_in_en - 1 + enabled.size()) % enabled.size()
				current_seq_pos = enabled[idx_in_en]
		_refresh_preview_display(); overlay_control.queue_redraw()

func _draw_overlay() -> void:
	_draw_overlay_on_canvas(overlay_control, overlay_control.size)

func _apply_single_fx(canvas: CanvasItem, sz: Vector2, r_dict: Dictionary) -> void:
	var r_type: String = r_dict.get("type", "none")
	var r_sym: String = r_dict.get("symbol", "")
	var scale_f := maxf(0.5, sz.y / 480.0)
	if r_type == "procedural_rain":
		for i in range(75):
			var p1 := Vector2(randf() * sz.x, randf() * sz.y)
			var p2 := p1 + Vector2(-14, 38) * scale_f
			canvas.draw_line(p1 + Vector2(1.5, 0), p2 + Vector2(1.5, 0), Color(0.12, 0.16, 0.24, 0.45), 1.8 * scale_f)
			canvas.draw_line(p1, p2, Color(0.75, 0.88, 1.0, 0.65), 1.5 * scale_f)
	elif r_type == "procedural_snow":
		for i in range(85):
			var c := Vector2(randf() * sz.x, randf() * sz.y)
			var rad := randf_range(2.0, 4.2) * scale_f
			canvas.draw_circle(c, rad + 1.0, Color(0.15, 0.18, 0.22, 0.35))
			canvas.draw_circle(c, rad, Color(1, 1, 1, 0.85))
	elif r_type == "procedural_ash":
		for i in range(55):
			var c := Vector2(randf() * sz.x, randf() * sz.y)
			canvas.draw_circle(c, randf_range(1.5, 3.5) * scale_f, Color(0.98, 0.42, 0.12, 0.75))
	elif r_type == "procedural_grain":
		for i in range(110):
			var c := Vector2(randf() * sz.x, randf() * sz.y)
			canvas.draw_rect(Rect2(c, Vector2(2, 2) * scale_f), Color(0.1, 0.1, 0.1, 0.22), true)
		for j in range(3):
			var lx := randf() * sz.x
			canvas.draw_line(Vector2(lx, 0), Vector2(lx + randf_range(-4, 4), sz.y), Color(0.15, 0.15, 0.15, 0.22), 1.0)
	elif r_type == "procedural_vignette":
		var b := 26.0 * scale_f
		canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(sz.x, b)), Color(0.03, 0.03, 0.04, 0.55), true)
		canvas.draw_rect(Rect2(Vector2(0, sz.y - b), Vector2(sz.x, b)), Color(0.03, 0.03, 0.04, 0.55), true)
		canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(b, sz.y)), Color(0.03, 0.03, 0.04, 0.55), true)
		canvas.draw_rect(Rect2(Vector2(sz.x - b, 0), Vector2(b, sz.y)), Color(0.03, 0.03, 0.04, 0.55), true)
	elif r_type == "procedural_speedlines":
		var center := sz * 0.5
		for i in range(36):
			var ang := (float(i) / 36.0) * TAU + randf_range(-0.03, 0.03)
			var dir := Vector2(cos(ang), sin(ang))
			canvas.draw_line(center + dir * (sz.length() * 0.34), center + dir * (sz.length() * 0.6), Color(0.1, 0.1, 0.12, 0.45), 2.0 * scale_f)
	elif r_type == "procedural_sign" and r_sym != "":
		var f_sz := int(76 * scale_f)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(sz.x - f_sz * 1.4, f_sz * 1.25), r_sym, HORIZONTAL_ALIGNMENT_CENTER, -1, f_sz, Color(1, 1, 1, 0.95))

func _draw_overlay_on_canvas(canvas: CanvasItem, sz: Vector2, at_time: float = -1.0) -> void:
	if cutaway_mode_check.button_pressed:
		canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.08, 0.09, 0.72), true)
	if fx1_option.selected >= 0 and fx1_option.selected < fx_items.size():
		_apply_single_fx(canvas, sz, fx_items[fx1_option.selected])
	if fx2_option.selected >= 0 and fx2_option.selected < fx_items.size():
		_apply_single_fx(canvas, sz, fx_items[fx2_option.selected])
	if emoji_option.selected >= 0 and emoji_option.selected < emoji_items.size():
		_apply_single_fx(canvas, sz, emoji_items[emoji_option.selected])
	var scale_f := maxf(0.5, sz.y / 480.0)
	var t_val := scene_elapsed if at_time < 0.0 else at_time
	var txt := _get_active_subtitle(cutaway_input.text, t_val)
	if txt != "":
		var bar_h := 46.0 * scale_f
		var pad_x := 16.0 * scale_f
		var font_px := maxi(14, int(19 * scale_f))
		canvas.draw_rect(Rect2(Vector2(pad_x, sz.y - bar_h - pad_x), Vector2(sz.x - pad_x * 2.0, bar_h)), Color(0.05, 0.05, 0.06, 0.82), true)
		canvas.draw_string(ThemeDB.fallback_font, Vector2(pad_x + 12.0 * scale_f, sz.y - pad_x - bar_h * 0.32), txt, HORIZONTAL_ALIGNMENT_LEFT, int(sz.x - (pad_x + 12.0 * scale_f) * 2.0), font_px, Color(0.96, 0.94, 0.88))

func _render_sequence_to_disk(dir_path: String) -> int:
	var enabled := _get_enabled_indices()
	if enabled.is_empty(): return 0
	DirAccess.make_dir_recursive_absolute(dir_path)
	var out_num := 1
	var render_order := enabled.duplicate()
	if loop_mode_option.selected == 1 and enabled.size() > 2:
		for k in range(enabled.size() - 2, 0, -1): render_order.append(enabled[k])
	elif loop_mode_option.selected == 2:
		render_order.reverse()
	var base_img: Image = sliced_images[sequence[render_order[0]]["tex_idx"]]
	var sz := Vector2i(base_img.get_width(), base_img.get_height())
	var vp := SubViewport.new()
	vp.size = sz
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var tex_node := TextureRect.new()
	tex_node.size = Vector2(sz)
	tex_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vp.add_child(tex_node)
	var render_time := 0.0
	var frame_dt := 1.0 / maxf(0.05, fps_spin.value)
	var ov_node := Control.new()
	ov_node.size = Vector2(sz)
	ov_node.draw.connect(func(): _draw_overlay_on_canvas(ov_node, Vector2(sz), render_time))
	vp.add_child(ov_node)
	var cues := _parse_subtitle_cues(cutaway_input.text)
	var target_dur: float = cues[-1]["end"] if cues.size() > 1 else 0.0
	while true:
		for seq_idx in render_order:
			var item := sequence[seq_idx]
			var img: Image = sliced_images[item["tex_idx"]]
			if item["offset"] != Vector2.ZERO: img = _shift_image(img, Vector2i(int(item["offset"].x), int(item["offset"].y)))
			tex_node.texture = ImageTexture.create_from_image(img)
			for h in range(item["hold"]):
				var j := jitter_spin.value
				tex_node.position = Vector2(randf_range(-j, j), randf_range(-j, j))
				ov_node.queue_redraw()
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var out_img := vp.get_texture().get_image()
				out_img.convert(Image.FORMAT_RGB8)
				out_img.save_png("%s/kineograph_frame_%03d.png" % [dir_path, out_num])
				out_num += 1
				render_time += frame_dt
		if render_time >= target_dur: break
	vp.queue_free()
	return out_num - 1

func _export_frames() -> void:
	var dir_path := "user://exports"
	var count := await _render_sequence_to_disk(dir_path)
	if count == 0: return
	var real_path := ProjectSettings.globalize_path(dir_path)
	status_label.text = "Статус: Сохранено %d кадров PNG в %s" % [count, real_path]
	OS.shell_open(real_path)

func _export_video_and_gif() -> void:
	var dir_path := "user://exports"
	var real_path := ProjectSettings.globalize_path(dir_path)
	var dir := DirAccess.open(dir_path)
	if dir:
		dir.list_dir_begin()
		var fn := dir.get_next()
		while fn != "":
			if fn.begins_with("kineograph_frame_") and fn.ends_with(".png"): dir.remove(fn)
			fn = dir.get_next()
	var count := await _render_sequence_to_disk(dir_path)
	if count == 0: return
	var ffmpeg_bin := "/opt/homebrew/bin/ffmpeg"
	if not FileAccess.file_exists(ffmpeg_bin):
		ffmpeg_bin = "/usr/local/bin/ffmpeg" if FileAccess.file_exists("/usr/local/bin/ffmpeg") else "ffmpeg"
	var fps_str := str(fps_spin.value)
	var in_pat := real_path + "/kineograph_frame_%03d.png"
	var out_mp4 := real_path + "/kineograph_out.mp4"
	var out_gif := real_path + "/kineograph_out.gif"
	var out_log := []
	var mp4_args := ["-y"]
	if loaded_audio_path != "" and FileAccess.file_exists(loaded_audio_path):
		mp4_args.append_array(["-stream_loop", "-1", "-framerate", fps_str, "-i", in_pat, "-i", loaded_audio_path, "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-shortest", out_mp4])
	else:
		mp4_args.append_array(["-framerate", fps_str, "-i", in_pat, "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", "-c:v", "libx264", "-pix_fmt", "yuv420p", out_mp4])
	var err1 := OS.execute(ffmpeg_bin, mp4_args, out_log, true)
	OS.execute(ffmpeg_bin, ["-y", "-framerate", fps_str, "-i", in_pat, "-vf", "split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse", out_gif], out_log, true)
	if err1 == 0:
		status_label.text = "Статус: Рендер MP4 и GIF завершен (%d FPS) -> %s" % [int(fps_spin.value), real_path]
		OS.shell_open(real_path)
	else:
		status_label.text = "Статус: Ошибка ffmpeg (%d): %s" % [err1, str(out_log)]

func _add_current_to_reel() -> void:
	var enabled := _get_enabled_indices()
	if enabled.is_empty(): return
	var snap_images: Array = []
	var snap_holds: Array[int] = []
	var render_order := enabled.duplicate()
	if loop_mode_option.selected == 1 and enabled.size() > 2:
		for k in range(enabled.size() - 2, 0, -1): render_order.append(enabled[k])
	elif loop_mode_option.selected == 2:
		render_order.reverse()
	for seq_idx in render_order:
		var item := sequence[seq_idx]
		var img: Image = sliced_images[item["tex_idx"]]
		if item["offset"] != Vector2.ZERO: img = _shift_image(img, Vector2i(int(item["offset"].x), int(item["offset"].y)))
		snap_images.append(img.duplicate())
		snap_holds.append(item["hold"])
	var thumb := ImageTexture.create_from_image(snap_images[0])
	storyboard_reel.append({
		"title": scene_input.text.strip_edges().left(22),
		"duration": int(scene_dur_spin.value),
		"fps": int(fps_spin.value),
		"jitter": jitter_spin.value,
		"cutaway": cutaway_mode_check.button_pressed,
		"text": cutaway_input.text.strip_edges(),
		"fx1": fx1_option.selected,
		"fx2": fx2_option.selected,
		"emoji": emoji_option.selected,
		"images": snap_images,
		"holds": snap_holds,
		"thumb": thumb
	})
	_rebuild_reel_ui()
	status_label.text = "Статус: Сцена добавлена в плейлист! Всего сцен: %d" % storyboard_reel.size()

func _rebuild_reel_ui() -> void:
	for c in reel_hbox.get_children(): c.queue_free()
	var total_sec := 0
	for s in storyboard_reel: total_sec += int(s["duration"])
	var mins := total_sec / 60
	var secs := total_sec % 60
	reel_hdr_lbl.text = "СЦЕНАРНЫЙ ПЛЕЙЛИСТ: %d сцен • Общая длительность: %02d:%02d (%d сек)" % [storyboard_reel.size(), mins, secs, total_sec]
	for i in range(storyboard_reel.size()):
		var sc: Dictionary = storyboard_reel[i]
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.18, 0.16, 0.14); sb.border_color = Color(0.75, 0.55, 0.25)
		sb.set_border_width_all(1); sb.set_corner_radius_all(4); sb.set_content_margin_all(4)
		pc.add_theme_stylebox_override("panel", sb); reel_hbox.add_child(pc)
		var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 5); pc.add_child(hb)
		var tr := TextureRect.new(); _attach_dnd(tr, "scene", i); tr.texture = sc["thumb"]; tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; tr.custom_minimum_size = Vector2(46, 46); hb.add_child(tr)
		var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 2); hb.add_child(vb)
		var lbl := Label.new(); lbl.text = "#%d • %dс • %s" % [i + 1, sc["duration"], sc["title"]]
		lbl.add_theme_font_size_override("font_size", 11); vb.add_child(lbl)
		var brow := HBoxContainer.new(); brow.add_theme_constant_override("separation", 3); vb.add_child(brow)
		var b_l := Button.new(); b_l.text = "<"; b_l.disabled = (i == 0); b_l.custom_minimum_size = Vector2(22, 22)
		b_l.pressed.connect(func(): var t = storyboard_reel[i - 1]; storyboard_reel[i - 1] = storyboard_reel[i]; storyboard_reel[i] = t; _rebuild_reel_ui())
		brow.add_child(b_l)
		var b_m := Button.new(); b_m.text = "-2с"; b_m.custom_minimum_size = Vector2(30, 22)
		b_m.pressed.connect(func(): storyboard_reel[i]["duration"] = maxi(1, int(storyboard_reel[i]["duration"]) - 2); _rebuild_reel_ui())
		brow.add_child(b_m)
		var b_p := Button.new(); b_p.text = "+2с"; b_p.custom_minimum_size = Vector2(30, 22)
		b_p.pressed.connect(func(): storyboard_reel[i]["duration"] = int(storyboard_reel[i]["duration"]) + 2; _rebuild_reel_ui())
		brow.add_child(b_p)
		var b_r := Button.new(); b_r.text = ">"; b_r.disabled = (i == storyboard_reel.size() - 1); b_r.custom_minimum_size = Vector2(22, 22)
		b_r.pressed.connect(func(): var t = storyboard_reel[i + 1]; storyboard_reel[i + 1] = storyboard_reel[i]; storyboard_reel[i] = t; _rebuild_reel_ui())
		brow.add_child(b_r)
		var b_x := Button.new(); b_x.text = "✖"; b_x.custom_minimum_size = Vector2(22, 22)
		b_x.pressed.connect(func(): storyboard_reel.remove_at(i); _rebuild_reel_ui())
		brow.add_child(b_x)

func _export_full_film() -> void:
	if storyboard_reel.is_empty():
		status_label.text = "Статус: Сначала добавьте хотя бы одну сцену кнопкой [➕ В сценарий]!"
		return
	var dir_path := "user://exports/film_build"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var real_path := ProjectSettings.globalize_path(dir_path)
	var ffmpeg_bin := "/opt/homebrew/bin/ffmpeg"
	if not FileAccess.file_exists(ffmpeg_bin):
		ffmpeg_bin = "/usr/local/bin/ffmpeg" if FileAccess.file_exists("/usr/local/bin/ffmpeg") else "ffmpeg"
	var target_w := 1080; var target_h := 1080
	if ratio_option.selected == 1: target_w = 1080; target_h = 1920
	elif ratio_option.selected == 2: target_w = 1920; target_h = 1080
	elif ratio_option.selected == 3: target_w = 1080; target_h = 1440
	var concat_lines := PackedStringArray()
	var out_log := []
	for s_idx in range(storyboard_reel.size()):
		status_label.text = "Статус: Рендер сцены %d из %d..." % [s_idx + 1, storyboard_reel.size()]
		await get_tree().process_frame
		var sc: Dictionary = storyboard_reel[s_idx]
		var sc_dir := "%s/sc_%03d" % [dir_path, s_idx + 1]
		DirAccess.make_dir_recursive_absolute(sc_dir)
		var sc_real := ProjectSettings.globalize_path(sc_dir)
		var imgs: Array = sc["images"]; var holds: Array = sc["holds"]
		var sz := Vector2i(imgs[0].get_width(), imgs[0].get_height())
		var vp := SubViewport.new(); vp.size = sz; vp.transparent_bg = false; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)
		var tn := TextureRect.new(); tn.size = Vector2(sz); tn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; vp.add_child(tn)
		var ov := Control.new(); ov.size = Vector2(sz)
		ov.draw.connect(func():
			if sc["cutaway"]: ov.draw_rect(Rect2(Vector2.ZERO, Vector2(sz)), Color(0.08, 0.08, 0.09, 0.72), true)
			if sc["fx1"] >= 0 and sc["fx1"] < fx_items.size(): _apply_single_fx(ov, Vector2(sz), fx_items[sc["fx1"]])
			if sc["fx2"] >= 0 and sc["fx2"] < fx_items.size(): _apply_single_fx(ov, Vector2(sz), fx_items[sc["fx2"]])
			if sc["emoji"] >= 0 and sc["emoji"] < emoji_items.size(): _apply_single_fx(ov, Vector2(sz), emoji_items[sc["emoji"]])
			var t_str := _get_active_subtitle(sc["text"], sc.get("_cur_t", 0.0))
			if t_str != "":
				var sf := maxf(0.5, float(sz.y) / 480.0); var bh := 46.0 * sf; var px := 16.0 * sf
				ov.draw_rect(Rect2(Vector2(px, sz.y - bh - px), Vector2(sz.x - px * 2.0, bh)), Color(0.05, 0.05, 0.06, 0.82), true)
				ov.draw_string(ThemeDB.fallback_font, Vector2(px + 12.0 * sf, sz.y - px - bh * 0.32), t_str, HORIZONTAL_ALIGNMENT_LEFT, int(sz.x - (px + 12.0 * sf) * 2.0), maxi(14, int(19 * sf)), Color(0.96, 0.94, 0.88))
		)
		vp.add_child(ov)
		var f_num := 1
		var sc_t := 0.0
		var sc_dt := 1.0 / maxf(0.05, float(sc["fps"]))
		var max_sc_t := float(sc["duration"]) if _parse_subtitle_cues(sc["text"]).size() > 1 else 0.0
		while true:
			for k in range(imgs.size()):
				tn.texture = ImageTexture.create_from_image(imgs[k])
				for h in range(int(holds[k])):
					sc["_cur_t"] = sc_t
					var j: float = sc["jitter"]
					tn.position = Vector2(randf_range(-j, j), randf_range(-j, j))
					ov.queue_redraw(); await get_tree().process_frame; await RenderingServer.frame_post_draw
					var oimg := vp.get_texture().get_image(); oimg.convert(Image.FORMAT_RGB8)
					oimg.save_png("%s/f_%03d.png" % [sc_dir, f_num]); f_num += 1
					sc_t += sc_dt
			if sc_t >= max_sc_t: break
		vp.queue_free()
		var clip_mp4 := "%s/clip_%03d.mp4" % [real_path, s_idx + 1]
		var vf_scale := "scale=%d:%d:force_original_aspect_ratio=decrease,pad=%d:%d:(ow-iw)/2:(oh-ih)/2:color=black" % [target_w, target_h, target_w, target_h]
		OS.execute(ffmpeg_bin, ["-y", "-stream_loop", "-1", "-framerate", str(sc["fps"]), "-i", sc_real + "/f_%03d.png", "-t", str(sc["duration"]), "-vf", vf_scale, "-r", "30", "-c:v", "libx264", "-pix_fmt", "yuv420p", clip_mp4], out_log, true)
		concat_lines.append("file '%s'" % clip_mp4)
	var list_file := FileAccess.open(dir_path + "/list.txt", FileAccess.WRITE)
	list_file.store_string("
".join(concat_lines))
	list_file.close()
	var final_mp4 := ProjectSettings.globalize_path("user://exports/Narrative_Kineograph_Film.mp4")
	var merge_args := ["-y", "-f", "concat", "-safe", "0", "-i", real_path + "/list.txt"]
	if loaded_audio_path != "" and FileAccess.file_exists(loaded_audio_path):
		merge_args.append_array(["-i", loaded_audio_path, "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", final_mp4])
	else:
		merge_args.append_array(["-c", "copy", final_mp4])
	var err := OS.execute(ffmpeg_bin, merge_args, out_log, true)
	if err == 0:
		status_label.text = "Статус: Фильм готов (%d сцен) -> %s" % [storyboard_reel.size(), final_mp4]
		OS.shell_open(ProjectSettings.globalize_path("user://exports"))
	else:
		status_label.text = "Статус: Ошибка склейки (%d): %s" % [err, str(out_log)]

func _attach_dnd(ctrl: Control, kind: String, idx: int) -> void:
	ctrl.set_drag_forwarding(
		func(_pos: Vector2):
			var prev := Label.new()
			prev.text = " ↔ #%d " % (idx + 1)
			set_drag_preview(prev)
			return {"kind": kind, "idx": idx},
		func(_pos: Vector2, data):
			return typeof(data) == TYPE_DICTIONARY and data.get("kind") == kind and data.get("idx") != idx,
		func(_pos: Vector2, data):
			var from_i: int = data["idx"]
			if kind == "frame":
				var item = sequence[from_i]
				sequence.remove_at(from_i)
				sequence.insert(idx, item)
				selected_seq_pos = idx; current_seq_pos = idx
				_rebuild_timeline(); _refresh_preview_display()
			elif kind == "scene":
				var sc = storyboard_reel[from_i]
				storyboard_reel.remove_at(from_i)
				storyboard_reel.insert(idx, sc)
				_rebuild_reel_ui()
	)

func _on_os_files_dropped(files: PackedStringArray) -> void:
	var img_paths := PackedStringArray()
	for f in files:
		var ext := f.get_extension().to_lower()
		if ext in ["mp3", "ogg", "wav"]:
			_on_audio_selected(f)
		elif ext in ["png", "jpg", "jpeg", "webp"]:
			img_paths.append(f)
	if img_paths.size() == 1:
		_on_image_selected(img_paths[0])
	elif img_paths.size() > 1:
		_on_multi_images_selected(img_paths)
