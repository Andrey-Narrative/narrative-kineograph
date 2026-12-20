extends Control

var styles_list: Array = []
var reactions_list: Array = []
var loaded_image: Image = null
var sliced_textures: Array[ImageTexture] = []
var sliced_images: Array = []
var current_frame: int = 0
var anim_accumulator: float = 0.0
var is_playing: bool = true
var current_lang: String = "ru"
var lang_btn: Button
var title_lbl: Label
var load_btn_ref: Button
var slice_btn_ref: Button
var play_btn_ref: Button
var export_btn_ref: Button
var copy_btn_ref: Button
var audio_btn_ref: Button
var left_hdr_lbl: Label
var right_hdr_lbl: Label

var I18N := {
	"ru": {
		"title": "NARRATIVE KINEOGRAPH (MVP 0.3) • Цифровой кинеограф — Андрей Нарратив (Andrey Narrativ)",
		"scene_def": "человек в пальто идёт против ветра, выразительное движение",
		"copy": "📋 Копировать промпт",
		"load": "📂 Загрузить сетку",
		"align": "Автоцентр",
		"slice": "✂️ Перерезать",
		"play": "⏯ Пауза / Пуск",
		"export": "💾 Экспорт кадров PNG",
		"cut_ph": "Текст перебивки / афоризм (для склейки сеток)...",
		"cut_chk": "Стоп-перебивка",
		"audio": "🎙️ Звук чтеца (OGG/WAV)",
		"left_hdr": "ИСХОДНЫЙ ЛИСТ СЕТКИ (РАЗМЕТКА КАДРОВ)",
		"right_hdr": "ЖИВОЙ КИНЕОГРАФ (ПРЕДПРОСМОТР АНИМАЦИИ)",
		"status_ready": "Статус: Готово. Загрузите сетку ИИ или оцените демо-флипбук.",
		"status_copied": "Статус: Промпт скопирован в буфер обмена!"
	},
	"en": {
		"title": "NARRATIVE KINEOGRAPH (MVP 0.3) • Digital Kineograph — Andrey Narrativ",
		"scene_def": "a man in a coat walking against the wind, expressive motion",
		"copy": "📋 Copy Prompt",
		"load": "📂 Load Sprite Sheet",
		"align": "Auto-Center",
		"slice": "✂️ Re-Slice",
		"play": "⏯ Pause / Play",
		"export": "💾 Export PNG Frames",
		"cut_ph": "Intertitle / aphorism text (for bridging grids)...",
		"cut_chk": "Stop-Intertitle",
		"audio": "🎙️ Voiceover (OGG/WAV)",
		"left_hdr": "SOURCE SPRITE SHEET (FRAME GRID)",
		"right_hdr": "LIVE KINEOGRAPH (ANIMATION PREVIEW)",
		"status_ready": "Status: Ready. Load an AI sprite sheet or preview the demo flipbook.",
		"status_copied": "Status: Prompt copied to clipboard!"
	},
	"es": {
		"title": "NARRATIVE KINEOGRAPH (MVP 0.3) • Cineógrafo Digital — Andrey Narrativ",
		"scene_def": "un hombre con abrigo caminando contra el viento, movimiento expresivo",
		"copy": "📋 Copiar Prompt",
		"load": "📂 Cargar Cuadrícula",
		"align": "Auto-Centrar",
		"slice": "✂️ Recortar",
		"play": "⏯ Pausa / Play",
		"export": "💾 Exportar PNG",
		"cut_ph": "Texto de intertítulo / aforismo (para unir escenas)...",
		"cut_chk": "Modo Intertítulo",
		"audio": "🎙️ Voz Narrador (OGG/WAV)",
		"left_hdr": "HOJA ORIGINAL (CUADRÍCULA DE FOTOGRAMAS)",
		"right_hdr": "CINEÓGRAFO EN VIVO (VISTA PREVIA)",
		"status_ready": "Estado: Listo. Cargue una cuadrícula IA o pruebe la animación demo.",
		"status_copied": "Estado: ¡Prompt copiado al portapapeles!"
	}
}


var scene_input: LineEdit
var style_option: OptionButton
var grid_option: OptionButton
var prompt_box: TextEdit
var cols_spin: SpinBox
var rows_spin: SpinBox
var crop_spin: SpinBox
var fps_spin: SpinBox
var jitter_spin: SpinBox
var align_check: CheckBox
var reaction_option: OptionButton
var cutaway_input: LineEdit
var cutaway_mode_check: CheckBox
var source_rect: TextureRect
var preview_rect: TextureRect
var overlay_control: Control
var status_label: Label
var file_dialog: FileDialog
var audio_dialog: FileDialog
var audio_player: AudioStreamPlayer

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
	root_vbox.add_theme_constant_override("separation", 8)
	margin.add_child(root_vbox)

	# Шапка + кнопка языка
	var top_bar := HBoxContainer.new()
	root_vbox.add_child(top_bar)

	title_lbl = Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color(0.94, 0.89, 0.76))
	top_bar.add_child(title_lbl)

	lang_btn = _make_btn("🌐 Язык: RU", Color(0.26, 0.30, 0.36), 135)
	lang_btn.pressed.connect(_cycle_language)
	top_bar.add_child(lang_btn)

	# --- КАРТОЧКА 1: ГЕНЕРАТОР ПРОМПТА ---
	var card1 := _make_card(root_vbox)
	var p_hbox := HBoxContainer.new()
	p_hbox.add_theme_constant_override("separation", 8)
	card1.add_child(p_hbox)

	scene_input = LineEdit.new()
	scene_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene_input.custom_minimum_size = Vector2(360, 34)
	scene_input.text_changed.connect(func(_t): _update_prompt())
	p_hbox.add_child(scene_input)

	style_option = OptionButton.new()
	style_option.custom_minimum_size = Vector2(270, 34)
	for s in styles_list:
		style_option.add_item(s.get("title", "Style"))
	style_option.item_selected.connect(func(_i): _update_prompt())
	p_hbox.add_child(style_option)

	grid_option = OptionButton.new()
	grid_option.custom_minimum_size = Vector2(145, 34)
	grid_option.add_item("3x3 (9)")
	grid_option.add_item("4x3 (12)")
	grid_option.add_item("4x4 (16)")
	grid_option.item_selected.connect(func(_i): _update_prompt())
	p_hbox.add_child(grid_option)

	copy_btn_ref = _make_btn("📋 Копировать промпт", Color(0.18, 0.42, 0.72), 175)
	copy_btn_ref.pressed.connect(func():
		DisplayServer.clipboard_set(prompt_box.text)
		status_label.text = I18N[current_lang]["status_copied"]
	)
	p_hbox.add_child(copy_btn_ref)

	prompt_box = TextEdit.new()
	prompt_box.custom_minimum_size = Vector2(0, 56)
	prompt_box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	card1.add_child(prompt_box)

	# --- КАРТОЧКА 2: КНОПКИ УПРАВЛЕНИЯ И НАРЕЗКА ---
	var card2 := _make_card(root_vbox)
	var c_flow := HFlowContainer.new()
	c_flow.add_theme_constant_override("h_separation", 8)
	c_flow.add_theme_constant_override("v_separation", 6)
	card2.add_child(c_flow)

	load_btn_ref = _make_btn("📂 Загрузить сетку", Color(0.22, 0.48, 0.78), 165)
	load_btn_ref.pressed.connect(func(): file_dialog.popup_centered(Vector2i(800, 520)))
	c_flow.add_child(load_btn_ref)

	cols_spin = _make_spin(c_flow, "Cols:", 3, 1, 10, 1)
	rows_spin = _make_spin(c_flow, "Rows:", 3, 1, 10, 1)
	crop_spin = _make_spin(c_flow, "Crop %:", 3, 0, 25, 1)
	fps_spin = _make_spin(c_flow, "FPS:", 10, 1, 30, 1)
	jitter_spin = _make_spin(c_flow, "Jitter:", 2, 0, 12, 1)

	align_check = CheckBox.new()
	align_check.button_pressed = true
	align_check.custom_minimum_size = Vector2(115, 34)
	align_check.toggled.connect(func(_b): _slice_sheet())
	c_flow.add_child(align_check)

	slice_btn_ref = _make_btn("✂️ Перерезать", Color(0.32, 0.34, 0.38), 135)
	slice_btn_ref.pressed.connect(_slice_sheet)
	c_flow.add_child(slice_btn_ref)

	play_btn_ref = _make_btn("⏯ Пауза / Пуск", Color(0.55, 0.40, 0.16), 145)
	play_btn_ref.pressed.connect(func():
		is_playing = not is_playing
		if audio_player.stream:
			audio_player.stream_paused = not is_playing
	)
	c_flow.add_child(play_btn_ref)

	export_btn_ref = _make_btn("💾 Экспорт PNG", Color(0.18, 0.54, 0.34), 175)
	export_btn_ref.pressed.connect(_export_frames)
	c_flow.add_child(export_btn_ref)

	# --- КАРТОЧКА 3: ПЕРЕБИВКИ, РЕАКЦИИ И АУДИО ЧТЕЦА ---
	var card3 := _make_card(root_vbox)
	var r_hbox := HBoxContainer.new()
	r_hbox.add_theme_constant_override("separation", 8)
	card3.add_child(r_hbox)

	reaction_option = OptionButton.new()
	reaction_option.custom_minimum_size = Vector2(235, 34)
	for r in reactions_list:
		reaction_option.add_item(r.get("title", "Reaction"))
	r_hbox.add_child(reaction_option)

	cutaway_input = LineEdit.new()
	cutaway_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cutaway_input.custom_minimum_size = Vector2(360, 34)
	r_hbox.add_child(cutaway_input)

	cutaway_mode_check = CheckBox.new()
	cutaway_mode_check.custom_minimum_size = Vector2(150, 34)
	r_hbox.add_child(cutaway_mode_check)

	audio_btn_ref = _make_btn("🎙️ Звук чтеца (OGG/WAV)", Color(0.42, 0.28, 0.58), 210)
	audio_btn_ref.pressed.connect(func(): audio_dialog.popup_centered(Vector2i(800, 520)))
	r_hbox.add_child(audio_btn_ref)

	# --- РАБОЧАЯ ОБЛАСТЬ (2 ОКНА) ---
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
	right_box.add_child(stage)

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

	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color(0.65, 0.88, 0.65))
	root_vbox.add_child(status_label)

	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg, *.webp ; Images"])
	file_dialog.file_selected.connect(_on_image_selected)
	add_child(file_dialog)

	audio_dialog = FileDialog.new()
	audio_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	audio_dialog.access = FileDialog.ACCESS_FILESYSTEM
	audio_dialog.filters = PackedStringArray(["*.ogg, *.wav ; Audio"])
	audio_dialog.file_selected.connect(_on_audio_selected)
	add_child(audio_dialog)

	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)

	_apply_language()

func _cycle_language() -> void:
	if current_lang == "ru":
		current_lang = "en"
	elif current_lang == "en":
		current_lang = "es"
	else:
		current_lang = "ru"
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
	slice_btn_ref.text = d["slice"]
	play_btn_ref.text = d["play"]
	export_btn_ref.text = d["export"]
	cutaway_input.placeholder_text = d["cut_ph"]
	cutaway_mode_check.text = d["cut_chk"]
	audio_btn_ref.text = d["audio"]
	left_hdr_lbl.text = d["left_hdr"]
	right_hdr_lbl.text = d["right_hdr"]
	status_label.text = d["status_ready"]
	_update_prompt()

func _make_card(parent: Control) -> VBoxContainer:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.15)
	sb.border_color = Color(0.24, 0.26, 0.30)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	pc.add_child(vb)
	return vb

func _make_btn(text_lbl: String, col: Color, min_w: int) -> Button:
	var b := Button.new()
	b.text = text_lbl
	b.custom_minimum_size = Vector2(min_w, 34)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(6)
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

func _make_spin(parent: Control, lbl_text: String, val: float, min_v: float, max_v: float, step_v: float) -> SpinBox:
	var l := Label.new()
	l.text = lbl_text
	parent.add_child(l)
	var sb := SpinBox.new()
	sb.min_value = min_v
	sb.max_value = max_v
	sb.step = step_v
	sb.value = val
	sb.custom_minimum_size = Vector2(64, 30)
	sb.value_changed.connect(func(_v): _slice_sheet())
	parent.add_child(sb)
	return sb

func _update_prompt() -> void:
	var idx := style_option.selected
	var suffix: String = styles_list[idx].get("prompt_suffix", "") if (idx >= 0 and idx < styles_list.size()) else ""
	var g_txt := "3x3 grid of 9 frames"
	if grid_option.selected == 1:
		g_txt = "4x3 grid of 12 frames"
	elif grid_option.selected == 2:
		g_txt = "4x4 grid of 16 frames"
	prompt_box.text = "Sequential animation storyboard sprite sheet, %s showing continuous motion left-to-right: %s. %s. Consistent character across all panels, no text, clean thin borders." % [g_txt, scene_input.text.strip_edges(), suffix]

func _generate_demo_sheet() -> void:
	var img := Image.create(600, 600, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.93, 0.90, 0.84))
	for row in range(3):
		for col in range(3):
			var idx := row * 3 + col
			var cx := col * 200 + 40 + idx * 14
			var cy := row * 200 + 130 - int(sin(idx / 8.0 * PI) * 55)
			for x in range(col * 200 + 15, col * 200 + 185):
				img.set_pixel(x, row * 200 + 160, Color(0.2, 0.2, 0.2))
			for y in range(row * 200 + 120, row * 200 + 160):
				img.set_pixel(col * 200 + 115, y, Color(0.75, 0.2, 0.15))
				img.set_pixel(col * 200 + 116, y, Color(0.75, 0.2, 0.15))
			for dy in range(-22, 18):
				img.set_pixel(cx, cy + dy, Color(0.1, 0.1, 0.15))
				img.set_pixel(cx + 1, cy + dy, Color(0.1, 0.1, 0.15))
			for dx in range(-18, 24):
				img.set_pixel(cx + dx, cy - 4 + int(dx * 0.2), Color(0.15, 0.35, 0.65))
	loaded_image = img
	_slice_sheet()

func _on_image_selected(path: String) -> void:
	var img := Image.load_from_file(path)
	if img and not img.is_empty():
		img.convert(Image.FORMAT_RGBA8)
		loaded_image = img
		_slice_sheet()
		status_label.text = "Статус: Загружен лист %dx%d px (%s)" % [img.get_width(), img.get_height(), path.get_file()]

func _on_audio_selected(path: String) -> void:
	var ext := path.get_extension().to_lower()
	if ext == "ogg":
		audio_player.stream = AudioStreamOggVorbis.load_from_file(path)
	elif ext == "wav":
		audio_player.stream = AudioStreamWAV.load_from_file(path)
	if audio_player.stream:
		audio_player.play()
		status_label.text = "Статус: Аудио чтеца подключено — %s" % path.get_file()

func _slice_sheet() -> void:
	if loaded_image == null:
		return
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
	sliced_textures.clear()
	sliced_images.clear()
	var base_center := Vector2.ZERO
	var has_base := false

	for r in range(rows):
		for c in range(cols):
			var sx := int(c * raw_w + pad_x)
			var sy := int(r * raw_h + pad_y)
			_draw_rect_outline(marked, Rect2i(sx, sy, cell_w, cell_h), Color(0.95, 0.25, 0.25))
			var cell := loaded_image.get_region(Rect2i(sx, sy, cell_w, cell_h))
			if align_check.button_pressed:
				var center := _compute_center_of_mass(cell)
				if not has_base:
					base_center = center
					has_base = true
				else:
					var shift := (base_center - center).clamp(Vector2(-cell_w * 0.15, -cell_h * 0.15), Vector2(cell_w * 0.15, cell_h * 0.15))
					cell = _shift_image(cell, Vector2i(int(shift.x), int(shift.y)))
			sliced_images.append(cell)
			sliced_textures.append(ImageTexture.create_from_image(cell))

	source_rect.texture = ImageTexture.create_from_image(marked)
	current_frame = 0
	if sliced_textures.size() > 0:
		preview_rect.texture = sliced_textures[0]

func _compute_center_of_mass(img: Image) -> Vector2:
	var w := img.get_width()
	var h := img.get_height()
	var bg := img.get_pixel(0, 0)
	var sum := Vector2.ZERO
	var weight := 0.0
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var p := img.get_pixel(x, y)
			var diff := absf(p.r - bg.r) + absf(p.g - bg.g) + absf(p.b - bg.b)
			if diff > 0.18:
				sum += Vector2(x, y) * diff
				weight += diff
	return sum / weight if weight > 0.0 else Vector2(w * 0.5, h * 0.5)

func _shift_image(src: Image, offset: Vector2i) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.fill(src.get_pixel(0, 0))
	out.blit_rect(src, Rect2i(0, 0, w, h), offset)
	return out

func _draw_rect_outline(img: Image, rect: Rect2i, col: Color) -> void:
	var x2: int = min(img.get_width() - 1, rect.position.x + rect.size.x - 1)
	var y2: int = min(img.get_height() - 1, rect.position.y + rect.size.y - 1)
	for x in range(rect.position.x, x2 + 1):
		img.set_pixel(x, rect.position.y, col)
		img.set_pixel(x, y2, col)
	for y in range(rect.position.y, y2 + 1):
		img.set_pixel(rect.position.x, y, col)
		img.set_pixel(x2, y, col)

func _process(delta: float) -> void:
	if not is_playing or sliced_textures.is_empty():
		return
	var step: float = 1.0 / max(1.0, fps_spin.value)
	anim_accumulator += delta
	if anim_accumulator >= step:
		anim_accumulator = fmod(anim_accumulator, step)
		if not cutaway_mode_check.button_pressed:
			current_frame = (current_frame + 1) % sliced_textures.size()
		preview_rect.texture = sliced_textures[current_frame]
		var j := jitter_spin.value
		preview_rect.position = Vector2(randf_range(-j, j), randf_range(-j, j))
		overlay_control.queue_redraw()

func _draw_overlay() -> void:
	var sz := overlay_control.size
	var r_idx := reaction_option.selected
	var r_type := "none"
	var r_sym := ""
	if r_idx >= 0 and r_idx < reactions_list.size():
		r_type = reactions_list[r_idx].get("type", "none")
		r_sym = reactions_list[r_idx].get("symbol", "")
	if cutaway_mode_check.button_pressed:
		overlay_control.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.08, 0.08, 0.09, 0.72), true)
	if r_type == "procedural_rain":
		for i in range(65):
			var p1 := Vector2(randf() * sz.x, randf() * sz.y)
			overlay_control.draw_line(p1, p1 + Vector2(-12, 34), Color(0.85, 0.9, 1.0, 0.35), 1.5)
	elif r_type == "procedural_snow":
		for i in range(80):
			overlay_control.draw_circle(Vector2(randf() * sz.x, randf() * sz.y), randf_range(1.5, 3.5), Color(1, 1, 1, 0.6))
	elif r_type == "procedural_sign" and r_sym != "":
		overlay_control.draw_string(ThemeDB.fallback_font, Vector2(sz.x * 0.5 - 30, sz.y * 0.45), r_sym, HORIZONTAL_ALIGNMENT_CENTER, -1, 96, Color(0.95, 0.35, 0.25, 0.9))
	var txt := cutaway_input.text.strip_edges()
	if txt != "":
		overlay_control.draw_rect(Rect2(Vector2(20, sz.y - 68), Vector2(sz.x - 40, 46)), Color(0.05, 0.05, 0.06, 0.78), true)
		overlay_control.draw_string(ThemeDB.fallback_font, Vector2(36, sz.y - 38), txt, HORIZONTAL_ALIGNMENT_LEFT, int(sz.x - 72), 20, Color(0.96, 0.94, 0.88))

func _export_frames() -> void:
	if sliced_images.is_empty():
		return
	var dir_path := "user://exports"
	DirAccess.make_dir_recursive_absolute(dir_path)
	for i in range(sliced_images.size()):
		sliced_images[i].save_png("%s/kineograph_frame_%03d.png" % [dir_path, i + 1])
	var real_path := ProjectSettings.globalize_path(dir_path)
	status_label.text = "Статус: Сохранено %d кадров в %s" % [sliced_images.size(), real_path]
	OS.shell_open(real_path)
