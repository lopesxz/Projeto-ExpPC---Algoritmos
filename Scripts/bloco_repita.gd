extends VBoxContainer

# Bloco "REPITA X VEZES": guarda outros blocos dentro dele e o Mauro executa eles X vezes
@export var texto_do_bloco = "REPITA"
@export var nome_comando = "REPITA"
var selecionado = false
signal comando_selecionado

@onready var cabecalho = $ColorRect
@onready var campo_vezes:SpinBox = $ColorRect/HBox/Vezes
@onready var corpo = $Corpo
@onready var lista_interna = $Corpo/ListaInterna

@onready var area_montagem = get_tree().current_scene.find_child("AreaMontagem", true, false)
@onready var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)

signal vezes_changed(vezes)
signal comando_adicionado(comando)

func emitir_vezes_changed(vezes: float):
	vezes_changed.emit(int(vezes))

func get_texto_bloco():
	return texto_do_bloco

func get_nome_comando():
	return nome_comando

func _ready():
	var line_edit = campo_vezes.get_line_edit()
	
	# Mantenha como true para as setas continuarem ativas
	line_edit.editable = true
	# Impede clicar na caixa de texto com o mouse
	line_edit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Impede focar com Tab ou setas do teclado
	campo_vezes.focus_mode = Control.FOCUS_NONE
	line_edit.focus_mode = Control.FOCUS_NONE
	# Garante que não apareça o cursor de texto
	line_edit.mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	campo_vezes.value_changed.connect(emitir_vezes_changed)
	
	# O cabeçalho tem que caber o texto e o número, mas nunca fica menor que os outros blocos
	cabecalho.custom_minimum_size.x = max(180, $ColorRect/HBox.get_combined_minimum_size().x + 10)

	# Na estante o número não pode ser mexido (senão atrapalha o arraste)
	var filtro = Control.MOUSE_FILTER_STOP if esta_na_montagem() else Control.MOUSE_FILTER_IGNORE
	campo_vezes.mouse_filter = filtro
	campo_vezes.get_line_edit().mouse_filter = filtro

	# A caixa do número "segura" o mouse para poder ser clicada, e com isso
	# bloqueava o soltar de blocos em cima dela. Aqui ela repassa o soltar
	# para o REPITA, então a criança pode largar o bloco em qualquer parte dele.
	# (Callable() vazio = o arrastar continua funcionando normalmente.)
	campo_vezes.set_drag_forwarding(Callable(), _can_drop_data, _drop_data)
	campo_vezes.get_line_edit().set_drag_forwarding(Callable(), _can_drop_data, _drop_data)

	# Enquanto o Mauro anda, as setinhas do número ficam travadas
	GlobalJogo.execucao_mudou.connect(_on_execucao_mudou)

	if not lista_interna.child_order_changed.is_connected(_atualizar_corpo):
		lista_interna.child_order_changed.connect(_atualizar_corpo)
	_atualizar_corpo()

func esta_na_montagem():
	return get_parent() != null and get_parent().name == "ListaBlocos"

func obter_vezes():
	campo_vezes.apply()
	return int(campo_vezes.value)

func setar_vezes(vezes: int):
	if (vezes <= campo_vezes.max_value):
		campo_vezes.set_value_no_signal(float(vezes))

func get_lista_comandos():
	var lista_comandos = {
		"bloco": nome_comando,
		"num_reps": obter_vezes(),
		"comandos": obter_nome_blocos()
	}
	
	return lista_comandos

# Retorna os blocos que estão dentro do repita (na ordem em que aparecem)
func obter_blocos():
	var blocos = []
	for bloco in lista_interna.get_children():
		if "nome_comando" in bloco and not bloco.is_queued_for_deletion():
			blocos.append(bloco)
	return blocos

func obter_nome_blocos():
	var blocos = obter_blocos()
	var nome_blocos = []
	for b in blocos:
		nome_blocos.append(b.nome_comando)
	return nome_blocos

# Sem blocos dentro, o repita fica do tamanho dos outros. Com blocos, ele cresce.
func _atualizar_corpo():
	if is_instance_valid(corpo):
		corpo.visible = obter_blocos().size() > 0

func _get_drag_data(_at_position):
	# Se ele já está na Área de Montagem, NÃO PODE ser arrastado de novo
	if esta_na_montagem():
		return null

	var preview = Control.new()
	var visual_bloco = ColorRect.new()
	visual_bloco.color = cabecalho.color
	visual_bloco.size = cabecalho.size

	var visual_texto = Label.new()
	visual_texto.text = "REPITA " + str(int(campo_vezes.value)) + " VEZES"
	visual_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	visual_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	visual_texto.size = visual_bloco.size
	visual_texto.add_theme_color_override("font_color", Color.WHITE)

	visual_bloco.add_child(visual_texto)
	preview.add_child(visual_bloco)
	visual_bloco.position = -visual_bloco.size / 2
	set_drag_preview(preview)

	return self

# Aceita blocos soltos em cima do repita (só quando ele está na Área de Montagem)
func _can_drop_data(_at_position, data):
	if not esta_na_montagem() or GlobalJogo.executando:
		return false
	if data and "nome_comando" in data:
		return true
	return false

func adicionar_bloco(bloco):
	# Não dá pra colocar um repita dentro de outro: ele vai pro fim da montagem
	if bloco.nome_comando == "REPITA":
		if area_montagem:
			area_montagem.adicionar_bloco(bloco)
		return

	var bloco_final = bloco.duplicate()
	lista_interna.add_child(bloco_final)
	# O repita cresce com o bloco novo; se a montagem passar da tela, desfaz
	if area_montagem and not area_montagem.cabe_na_area():
		lista_interna.remove_child(bloco_final)
		bloco_final.queue_free()
		if aviso_limite:
			aviso_limite.visible = true
		return
	comando_adicionado.emit(bloco.duplicate())
	if area_montagem:
		area_montagem.conectar_selecao(bloco_final)
	if aviso_limite:
		aviso_limite.visible = false
	#if area_montagem:
	#	area_montagem.comando_adicionado.emit()

func apagar_ultimo_bloco():
	lista_interna.get_child(-1).queue_free()

func _drop_data(_at_position, data):
	adicionar_bloco(data)
 
func _gui_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not esta_na_montagem() or GlobalJogo.executando:
			return

		# SE JÁ ESTÁ SELECIONADO: Clicar de novo desmarca ele (Toggle)
		if selecionado:
			desmarcar()
			if GlobalJogo.bloco_selecionado == self:
				GlobalJogo.bloco_selecionado = null

		# SE NÃO ESTÁ SELECIONADO: Marca ele e desmarca os outros
		else:
			ressetar_selecao_geral()

			selecionado = true
			cabecalho.self_modulate = Color.from_rgba8(159, 143, 117, 255)
			corpo.self_modulate = Color.from_rgba8(159, 143, 117, 255)
			comando_selecionado.emit()
			GlobalJogo.bloco_selecionado = self

func ressetar_selecao_geral():
	for irmao in get_parent().get_children():
		if irmao != self and irmao.has_method("desmarcar"):
			irmao.desmarcar()
	# O bloco selecionado pode estar dentro de algum repita
	if GlobalJogo.bloco_selecionado and is_instance_valid(GlobalJogo.bloco_selecionado) and GlobalJogo.bloco_selecionado != self:
		if GlobalJogo.bloco_selecionado.has_method("desmarcar"):
			GlobalJogo.bloco_selecionado.desmarcar()

func desmarcar():
	selecionado = false
	cabecalho.self_modulate = Color(1, 1, 1)
	corpo.self_modulate = Color(1, 1, 1)

# Trava/destrava as setinhas do número enquanto o Mauro anda
func _on_execucao_mudou(executando):
	if executando or not esta_na_montagem():
		campo_vezes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		campo_vezes.mouse_filter = Control.MOUSE_FILTER_STOP
