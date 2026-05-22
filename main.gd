extends Control

const URL_BASE = "https://dattebayo-api.onrender.com/characters/"

@onready var line_edit_id: LineEdit = $MarginContainer/VBoxMain/HBoxBusca/LineEditID
@onready var botao_buscar: Button = $MarginContainer/VBoxMain/HBoxBusca/BotaoBuscar
@onready var label_status: Label = $MarginContainer/VBoxMain/LabelStatus
@onready var panel_resultado: PanelContainer = $MarginContainer/VBoxMain/PanelResultado
@onready var valor_id: Label = $MarginContainer/VBoxMain/PanelResultado/MarginResultado/HBoxResultado/VBoxInfo/HBoxID/ValorID
@onready var valor_nome: Label = $MarginContainer/VBoxMain/PanelResultado/MarginResultado/HBoxResultado/VBoxInfo/HBoxNome/ValorNome
@onready var valor_pai: Label = $MarginContainer/VBoxMain/PanelResultado/MarginResultado/HBoxResultado/VBoxInfo/HBoxPai/ValorPai
@onready var valor_mae: Label = $MarginContainer/VBoxMain/PanelResultado/MarginResultado/HBoxResultado/VBoxInfo/HBoxMae/ValorMae
@onready var vbox_jutsus: VBoxContainer = $MarginContainer/VBoxMain/PanelResultado/MarginResultado/HBoxResultado/VBoxInfo/ScrollContainer/VBoxJutsus
@onready var http_request: HTTPRequest = $HTTPRequest


func _ready() -> void:
	botao_buscar.pressed.connect(_on_botao_buscar_pressed)
	line_edit_id.text_submitted.connect(_on_line_edit_submitted)
	http_request.request_completed.connect(_on_request_completed)
	_aplicar_estilos()


func _aplicar_estilos() -> void:
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(1, 0.65, 0.1, 1)
	style_normal.corner_radius_top_left = 6
	style_normal.corner_radius_top_right = 6
	style_normal.corner_radius_bottom_left = 6
	style_normal.corner_radius_bottom_right = 6
	style_normal.content_margin_left = 16
	style_normal.content_margin_right = 16
	style_normal.content_margin_top = 6
	style_normal.content_margin_bottom = 6

	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color(1, 0.75, 0.25, 1)
	style_hover.corner_radius_top_left = 6
	style_hover.corner_radius_top_right = 6
	style_hover.corner_radius_bottom_left = 6
	style_hover.corner_radius_bottom_right = 6
	style_hover.content_margin_left = 16
	style_hover.content_margin_right = 16
	style_hover.content_margin_top = 6
	style_hover.content_margin_bottom = 6

	var style_pressed = StyleBoxFlat.new()
	style_pressed.bg_color = Color(0.85, 0.5, 0.05, 1)
	style_pressed.corner_radius_top_left = 6
	style_pressed.corner_radius_top_right = 6
	style_pressed.corner_radius_bottom_left = 6
	style_pressed.corner_radius_bottom_right = 6
	style_pressed.content_margin_left = 16
	style_pressed.content_margin_right = 16
	style_pressed.content_margin_top = 6
	style_pressed.content_margin_bottom = 6

	var style_disabled = StyleBoxFlat.new()
	style_disabled.bg_color = Color(0.5, 0.4, 0.2, 1)
	style_disabled.corner_radius_top_left = 6
	style_disabled.corner_radius_top_right = 6
	style_disabled.corner_radius_bottom_left = 6
	style_disabled.corner_radius_bottom_right = 6
	style_disabled.content_margin_left = 16
	style_disabled.content_margin_right = 16
	style_disabled.content_margin_top = 6
	style_disabled.content_margin_bottom = 6

	botao_buscar.add_theme_stylebox_override("normal", style_normal)
	botao_buscar.add_theme_stylebox_override("hover", style_hover)
	botao_buscar.add_theme_stylebox_override("pressed", style_pressed)
	botao_buscar.add_theme_stylebox_override("disabled", style_disabled)

	var style_panel = StyleBoxFlat.new()
	style_panel.bg_color = Color(0.12, 0.12, 0.17, 1)
	style_panel.border_color = Color(1, 0.65, 0.1, 0.4)
	style_panel.border_width_left = 1
	style_panel.border_width_right = 1
	style_panel.border_width_top = 1
	style_panel.border_width_bottom = 1
	style_panel.corner_radius_top_left = 8
	style_panel.corner_radius_top_right = 8
	style_panel.corner_radius_bottom_left = 8
	style_panel.corner_radius_bottom_right = 8
	panel_resultado.add_theme_stylebox_override("panel", style_panel)

	var style_lineedit = StyleBoxFlat.new()
	style_lineedit.bg_color = Color(0.15, 0.15, 0.2, 1)
	style_lineedit.border_color = Color(1, 0.65, 0.1, 0.5)
	style_lineedit.border_width_left = 1
	style_lineedit.border_width_right = 1
	style_lineedit.border_width_top = 1
	style_lineedit.border_width_bottom = 1
	style_lineedit.corner_radius_top_left = 6
	style_lineedit.corner_radius_top_right = 6
	style_lineedit.corner_radius_bottom_left = 6
	style_lineedit.corner_radius_bottom_right = 6
	style_lineedit.content_margin_left = 10
	style_lineedit.content_margin_right = 10
	style_lineedit.content_margin_top = 6
	style_lineedit.content_margin_bottom = 6
	line_edit_id.add_theme_stylebox_override("normal", style_lineedit)
	line_edit_id.add_theme_stylebox_override("focus", style_lineedit)


func _on_line_edit_submitted(_text: String) -> void:
	_iniciar_busca()


func _on_botao_buscar_pressed() -> void:
	_iniciar_busca()


func _iniciar_busca() -> void:
	var id_texto = line_edit_id.text.strip_edges()

	if id_texto.is_empty():
		_mostrar_status("Por favor, informe o ID do personagem.", Color(1, 0.6, 0.2, 1))
		return

	if not id_texto.is_valid_int():
		_mostrar_status("O ID deve ser um numero inteiro valido.", Color(1, 0.4, 0.4, 1))
		return

	var id_int = id_texto.to_int()
	if id_int <= 0:
		_mostrar_status("O ID deve ser um numero maior que zero.", Color(1, 0.4, 0.4, 1))
		return

	_desabilitar_busca(true)
	panel_resultado.visible = false
	_mostrar_status("Buscando personagem com ID " + id_texto + "...", Color(0.6, 0.8, 1, 1))

	var url = URL_BASE + id_texto
	var headers = ["Accept: application/json"]
	var erro = http_request.request(url, headers)
	if erro != OK:
		_mostrar_status("Erro ao iniciar a requisicao. Tente novamente.", Color(1, 0.4, 0.4, 1))
		_desabilitar_busca(false)


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_desabilitar_busca(false)

	if result != HTTPRequest.RESULT_SUCCESS:
		_mostrar_status("Erro de conexao. Verifique sua internet e tente novamente.", Color(1, 0.4, 0.4, 1))
		return

	if response_code == 404:
		_mostrar_status("Personagem nao encontrado. Tente outro ID (ex: 1344 para Naruto, 1346 para Sasuke).", Color(1, 0.4, 0.4, 1))
		panel_resultado.visible = false
		return

	if response_code != 200:
		_mostrar_status("Erro na resposta da API. Codigo HTTP: " + str(response_code), Color(1, 0.4, 0.4, 1))
		return

	var texto_body = body.get_string_from_utf8().strip_edges()

	var json = JSON.new()
	var parse_result = json.parse(texto_body)
	if parse_result != OK:
		_mostrar_status("Erro ao processar JSON da API.", Color(1, 0.4, 0.4, 1))
		return

	var dados = json.get_data()

	if dados == null:
		_mostrar_status("Resposta vazia da API.", Color(1, 0.4, 0.4, 1))
		return

	if dados is Array:
		if dados.is_empty():
			_mostrar_status("Personagem nao encontrado.", Color(1, 0.4, 0.4, 1))
			return
		dados = dados[0]

	if not dados is Dictionary:
		_mostrar_status("Formato de resposta inesperado da API.", Color(1, 0.4, 0.4, 1))
		return

	_exibir_personagem(dados)


func _exibir_personagem(dados: Dictionary) -> void:
	var id_personagem = str(dados.get("id", "-"))
	var nome = str(dados.get("name", "Desconhecido"))

	var familia = dados.get("family", {})
	var pai = "Desconhecido"
	var mae = "Desconhecido"
	if familia is Dictionary:
		var valor_pai_raw = familia.get("father", null)
		var valor_mae_raw = familia.get("mother", null)
		if valor_pai_raw != null and str(valor_pai_raw) != "" and str(valor_pai_raw) != "null":
			pai = str(valor_pai_raw)
		if valor_mae_raw != null and str(valor_mae_raw) != "" and str(valor_mae_raw) != "null":
			mae = str(valor_mae_raw)

	var jutsus = dados.get("jutsu", [])
	if not jutsus is Array:
		jutsus = []

	valor_id.text = id_personagem
	valor_nome.text = nome
	valor_pai.text = pai
	valor_mae.text = mae

	for filho in vbox_jutsus.get_children():
		filho.queue_free()

	if jutsus.is_empty():
		var lbl_vazio = Label.new()
		lbl_vazio.text = "Nenhum jutsu registrado."
		lbl_vazio.add_theme_color_override("font_color", Color(0.6, 0.6, 0.65, 1))
		lbl_vazio.add_theme_font_size_override("font_size", 13)
		vbox_jutsus.add_child(lbl_vazio)
	else:
		for jutsu in jutsus:
			var lbl = Label.new()
			lbl.text = "- " + str(jutsu)
			lbl.add_theme_color_override("font_color", Color(0.85, 0.85, 0.9, 1))
			lbl.add_theme_font_size_override("font_size", 13)
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox_jutsus.add_child(lbl)

	panel_resultado.visible = true
	_mostrar_status("Personagem encontrado: " + nome, Color(0.4, 1, 0.6, 1))


func _mostrar_status(mensagem: String, cor: Color = Color(0.7, 0.7, 0.75, 1)) -> void:
	label_status.text = mensagem
	label_status.add_theme_color_override("font_color", cor)


func _desabilitar_busca(desabilitado: bool) -> void:
	botao_buscar.disabled = desabilitado
	line_edit_id.editable = not desabilitado
	if desabilitado:
		botao_buscar.text = "Buscando..."
	else:
		botao_buscar.text = "Buscar"
