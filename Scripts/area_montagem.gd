extends ColorRect
signal passos_prontos(lista)
signal comando_adicionado()
signal bloco_foi_selecionado(bloco)

func adicionar_bloco(bloco):
	var lista = $ListaBlocos
	var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)
	
	if bloco and "nome_comando" in bloco:
		var bloco_final = bloco.duplicate()
		lista.add_child(bloco_final)
		# Coloca o bloco e confere se tudo ainda cabe na tela. Se não couber, desfaz.
		if not cabe_na_area():
			lista.remove_child(bloco_final)
			bloco_final.queue_free()
			if aviso_limite:
				aviso_limite.visible = true
			return
		conectar_selecao(bloco_final)
		if aviso_limite:
			aviso_limite.visible = false
		comando_adicionado.emit()

func apagar_todos_blocos():
	var lista = $ListaBlocos
	if lista:
		for bloco in lista.get_children():
			bloco.queue_free()
	GlobalJogo.bloco_selecionado = null

func apagar_ultimo_bloco():
	var lista = $ListaBlocos
	if lista:
		lista.get_child(-1).queue_free()
	GlobalJogo.bloco_selecionado = null

func get_ultimo_bloco():
	var lista = $ListaBlocos
	if lista:
		return lista.get_child(-1)
	return null

# Liga o sinal de seleção do bloco ao sinal da área de montagem
func conectar_selecao(bloco):
	if bloco.has_signal("comando_selecionado") and not bloco.comando_selecionado.is_connected(_on_bloco_selecionado):
		bloco.comando_selecionado.connect(_on_bloco_selecionado.bind(bloco))

func _on_bloco_selecionado(bloco):
	bloco_foi_selecionado.emit(bloco)

# Conta os blocos da montagem, incluindo os que estão dentro dos blocos REPITA
func contar_blocos():
	var total = 0
	for bloco in $ListaBlocos.get_children():
		if bloco.is_queued_for_deletion():
			continue
		total += 1
		if bloco.has_method("obter_blocos"):
			total += bloco.obter_blocos().size()
	return total

# ---------------------------------------------------------------------------
# LIMITE POR ESPAÇO
# Em vez de limitar pela QUANTIDADE de blocos, simula o jeito que o ListaBlocos
# (VFlowContainer) organiza os blocos em colunas, usando o tamanho real de cada
# um (o REPITA cresce com os blocos de dentro). Se alguma coluna passar da parte
# visível da Área de Montagem, não cabe. Vale para qualquer fase, sem número fixo.
# ---------------------------------------------------------------------------
const MARGEM_DIREITA = 8 # folga entre a última coluna e a borda da área

func cabe_na_area() -> bool:
	var lista: Container = $ListaBlocos
	var sep_vertical = lista.get_theme_constant("v_separation")
	var sep_horizontal = lista.get_theme_constant("h_separation")
	var altura_max = lista.size.y
	# A área corta (clip) o que passa da borda, então o limite é a borda visível
	var largura_max = size.x - lista.position.x - MARGEM_DIREITA

	var y = 0.0
	var largura_coluna = 0.0
	var x_coluna = 0.0
	var tem_bloco_na_coluna = false

	for bloco in lista.get_children():
		if not bloco is Control or bloco.is_queued_for_deletion() or not bloco.visible:
			continue
		var tamanho = bloco.get_combined_minimum_size()
		# Um bloco sozinho mais alto que a área nunca vai caber
		if tamanho.y > altura_max:
			return false
		# Mesma regra do VFlowContainer: se não cabe na coluna, vai pra próxima
		if tem_bloco_na_coluna and y + tamanho.y > altura_max:
			x_coluna += largura_coluna + sep_horizontal
			y = 0.0
			largura_coluna = 0.0
		y += tamanho.y + sep_vertical
		largura_coluna = max(largura_coluna, tamanho.x)
		tem_bloco_na_coluna = true
		if x_coluna + largura_coluna > largura_max:
			return false
	return true

# 1. Garante que só aceita blocos válidos do estoque (mata o clique fantasma)
func _can_drop_data(at_position, data):
	# print("can_drop_data -- area montagem")
	if GlobalJogo.executando: # Mauro andando: não aceita blocos
		return false
	if data and "nome_comando" in data:
		return true
	return false

func _drop_data(at_position, data):
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	adicionar_bloco(data)

func _on_executar_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	var lista_blocos = []
	var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)
	var blocos_para_log = []
	
	var personagem = get_tree().current_scene.find_child("Mauro", true, false)
	if not personagem:
		personagem = get_tree().get_first_node_in_group("jogador")
	
	if GlobalJogo.bloco_selecionado and is_instance_valid(GlobalJogo.bloco_selecionado):
		if GlobalJogo.bloco_selecionado.has_method("desmarcar"):
			GlobalJogo.bloco_selecionado.desmarcar()
		else:
			GlobalJogo.bloco_selecionado.color = GlobalJogo.bloco_selecionado.cor_original
		GlobalJogo.bloco_selecionado = null

	for bloco in $ListaBlocos.get_children():
		lista_blocos.append(bloco)
		if bloco.has_method("get_lista_comandos"):
			var lista_comandos = bloco.get_lista_comandos()
			blocos_para_log.append(lista_comandos)
		elif "nome_comando" in bloco:
			blocos_para_log.append(bloco.nome_comando)
		
	if not cabe_na_area():
		if aviso_limite:
			aviso_limite.visible = true
			aviso_limite.add_theme_color_override("font_color", Color.WHITE)
		return
		
	if aviso_limite:
		aviso_limite.visible = false
		
	GerenciadorLog.definir_lista_blocos_tentativa(blocos_para_log)
	emit_signal("passos_prontos", lista_blocos)
	
	if personagem:
		if personagem.has_method("_on_area_montagem_passos_prontos"):
			personagem._on_area_montagem_passos_prontos(lista_blocos)

func _on_apagar_1_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	var aviso_selecione = get_tree().current_scene.find_child("SelecioneLabel", true, false)
	if GlobalJogo.bloco_selecionado and is_instance_valid(GlobalJogo.bloco_selecionado):
		aviso_selecione.visible = false
		GerenciadorLog.registrar_clique_botao("apagar_1")
		GlobalJogo.bloco_selecionado.queue_free()
		GlobalJogo.bloco_selecionado = null
	else:
		aviso_selecione.visible = true
		await get_tree().create_timer(2.5).timeout
		aviso_selecione.visible = false
			
	var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)
	if aviso_limite:
		aviso_limite.visible = false
		
func _on_apagar_todos_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	var painel_confirmacao = get_tree().current_scene.find_child("ConfirmacaoApagar", true, false)
	if painel_confirmacao:
		painel_confirmacao.visible = true
	GerenciadorLog.registrar_clique_botao("apagar_tudo")

func _on_seta_cima_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	if GlobalJogo.bloco_selecionado and is_instance_valid(GlobalJogo.bloco_selecionado):
		var bloco = GlobalJogo.bloco_selecionado
		var lista = bloco.get_parent()
		if lista and (lista.name == "ListaBlocos" or lista.name == "ListaInterna"):
			var indice_atual = bloco.get_index()
			if indice_atual > 0:
				lista.move_child(bloco, indice_atual - 1)
				# Trocar a ordem muda as colunas; se passar da tela, desfaz
				if not cabe_na_area():
					lista.move_child(bloco, indice_atual)
					_mostrar_aviso_limite()
					return
				GerenciadorLog.registrar_clique_botao("cima")
	else:
		var aviso_selecione = get_tree().current_scene.find_child("SelecioneLabel", true, false)
		aviso_selecione.visible = true
		await get_tree().create_timer(2.5).timeout
		aviso_selecione.visible = false

func _on_seta_baixo_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	if GlobalJogo.bloco_selecionado and is_instance_valid(GlobalJogo.bloco_selecionado):
		var bloco = GlobalJogo.bloco_selecionado
		var lista = bloco.get_parent()
		if lista and (lista.name == "ListaBlocos" or lista.name == "ListaInterna"):
			var indice_atual = bloco.get_index()
			var total_filhos = lista.get_child_count()
			if indice_atual < total_filhos - 1:
				lista.move_child(bloco, indice_atual + 1)
				if not cabe_na_area():
					lista.move_child(bloco, indice_atual)
					_mostrar_aviso_limite()
					return
				GerenciadorLog.registrar_clique_botao("baixo")

func _on_botao_sim_pressed():
	if GlobalJogo.executando: # Mauro andando: não mexe na montagem
		return
	var lista = get_tree().current_scene.find_child("ListaBlocos", true, false)
	if lista:
		for bloco in lista.get_children():
			bloco.queue_free()
			
	GlobalJogo.bloco_selecionado = null
	
	var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)
	if aviso_limite:
		aviso_limite.visible = false
		
	var painel_confirmacao = get_tree().current_scene.find_child("ConfirmacaoApagar", true, false)
	if painel_confirmacao:
		painel_confirmacao.visible = false

func _on_botao_nao_pressed():
	var painel_confirmacao = get_tree().current_scene.find_child("ConfirmacaoApagar", true, false)
	if painel_confirmacao:
		painel_confirmacao.visible = false

func _mostrar_aviso_limite():
	var aviso_limite = get_tree().current_scene.find_child("LimiteLabel", true, false)
	if aviso_limite:
		aviso_limite.visible = true
