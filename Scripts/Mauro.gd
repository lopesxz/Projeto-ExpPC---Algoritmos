extends Node2D

var tamanho_passo = 64
var direcao = Vector2.UP
var posicao_inicial = Vector2.ZERO
var tentativas = 0
var bloco_com_erro = null
var cor_padrao_erro = null
var tempo_segundos = 0

@onready var sprite = $Sprite2D
@onready var raycast = $RayCast2D
@onready var tuc_sound = $TucSound

func _ready():
	var fase_atual = get_tree().current_scene.scene_file_path
	if "Fase_04" in fase_atual:
		direcao = Vector2.RIGHT
	elif "Fase_05" in fase_atual:
		direcao = Vector2.RIGHT
	elif "Fase_07" in fase_atual:
		direcao = Vector2.LEFT
	elif "Fase_09" in fase_atual:
		direcao = Vector2.RIGHT
	else:
		direcao = Vector2.UP # Valor predefinido para as outras fases
		
	posicao_inicial = position
	GlobalJogo.executando = false # garante que a fase começa destravada
	sprite.region_enabled = true
	atualizar_sprite()
	
	# Conecta o botão de reiniciar automaticamente ao iniciar a fase de forma segura
	var btn_reiniciar = _obter_ui("Reiniciar")
	if btn_reiniciar and not btn_reiniciar.pressed.is_connected(_on_botao_reiniciar_pressed):
		btn_reiniciar.pressed.connect(_on_botao_reiniciar_pressed)

# Função auxiliar universal que encontra os nós em qualquer nível da árvore (inclusive dentro do CanvasLayer reposicionado)
func _obter_ui(nome: String):
	return get_tree().current_scene.find_child(nome, true, false)

func avancar():
	raycast.target_position = direcao * (tamanho_passo * 0.8)
	raycast.force_raycast_update()
	
	if raycast.is_colliding():
		await play_bump_animation(raycast.get_collision_point())
		
		var aviso = _obter_ui("AvisoLabel")
		var botao = _obter_ui("Reiniciar")
		if aviso: aviso.visible = true
		if botao: botao.visible = true
		return false
	else:
		position += direcao * tamanho_passo
		return true

func virar_direita():
	if direcao == Vector2.RIGHT: direcao = Vector2.DOWN
	elif direcao == Vector2.DOWN: direcao = Vector2.LEFT
	elif direcao == Vector2.LEFT: direcao = Vector2.UP
	elif direcao == Vector2.UP: direcao = Vector2.RIGHT
	atualizar_sprite()

func virar_esquerda():
	if direcao == Vector2.RIGHT: direcao = Vector2.UP
	elif direcao == Vector2.UP: direcao = Vector2.LEFT
	elif direcao == Vector2.LEFT: direcao = Vector2.DOWN
	elif direcao == Vector2.DOWN: direcao = Vector2.RIGHT
	atualizar_sprite()

func atualizar_sprite():
	if direcao == Vector2.RIGHT:
		sprite.region_rect = Rect2(136, 392, 48, 48) 
	elif direcao == Vector2.LEFT:
		sprite.region_rect = Rect2(200, 392, 48, 48)
	elif direcao == Vector2.UP:
		sprite.region_rect = Rect2(200, 328, 48, 48)
	elif direcao == Vector2.DOWN:
		sprite.region_rect = Rect2(8, 264, 48, 48)

func play_bump_animation(point: Vector2):
	var original_pos = self.global_position
	
	var amount = abs(point - original_pos) - (sprite.get_rect().size / 3)
	var direction_bump = Vector2(point - original_pos).normalized()
	var bump_target = (direction_bump * amount) + original_pos
	
	tuc_sound.play()
	
	var tween = create_tween()
	tween.tween_property(self, "position", bump_target, 0.1).set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(self, "position", original_pos, 0.15).set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)	
	
	await tween.finished

# --------------------------------------------------------------------
# FUNÇÃO PRA MEXER NA SETINHA DO TECLADO --> TIRAR APÓS A FINALIZAÇÃO!!!!
# --------------------------------------------------------------------
#func _input(event):
#	if event.is_action_pressed("ui_up"):
#		avancar()
#	elif event.is_action_pressed("ui_right"):
#		virar_direita()
#	elif event.is_action_pressed("ui_left"):
#		virar_esquerda()
# --------------------------------------------------------------------

func _on_area_montagem_passos_prontos(lista_blocos):
	var cena_atual = get_tree().current_scene
	if cena_atual and "scene_file_path" in cena_atual:
		var nome_fase = cena_atual.scene_file_path.get_file().get_basename()
		GerenciadorLog.fase_atual = nome_fase

	# Trava a Área de Montagem enquanto o Mauro anda
	GlobalJogo.executando = true

	for item in lista_blocos:
		var comando = ""
		var retangulo = null
		
		if item is Node:
			comando = item.nome_comando
			retangulo = item.get_node("ColorRect")
		elif item is String:
			comando = item
			continue
		else:
			continue
			
		var cor_original = retangulo.color
		
		retangulo.color = Color.WEB_GRAY 
		await get_tree().create_timer(0.3).timeout 
		
		if comando == "AVANÇAR":
			var passo_ok = await avancar()
			if passo_ok == false:
				bloco_com_erro = item
				cor_padrao_erro = cor_original
				
				GerenciadorLog.finalizar_tentativa(false)
				
				var aviso = _obter_ui("AvisoLabel")
				var botao = _obter_ui("Reiniciar")
				if aviso: aviso.visible = true
				if botao: botao.visible = true
				break
				
		elif comando == "VIRAR À ESQUERDA" or comando == "VIRAR_ESQUERDA":
			virar_esquerda()
		elif comando == "VIRAR À DIREITA" or comando == "VIRAR_DIREITA":
			virar_direita()
		elif comando == "REPITA":
			var repita_ok = await executar_repita(item)
			if repita_ok == false:
				retangulo.color = cor_original
				break

		await get_tree().create_timer(0.5).timeout
		retangulo.color = cor_original

	# Terminou de andar (chegou, parou ou bateu): destrava a Área de Montagem
	GlobalJogo.executando = false

	# Se bateu em parede/caixa, a tentativa já foi registrada como erro: não pode contar como sucesso
	if bloco_com_erro != null:
		return

	var objetivo = get_tree().current_scene.find_child("Objetivo", true, false)

	if objetivo and position.distance_to(objetivo.global_position) > 10:
		if bloco_com_erro == null:
			# Caso termine os blocos mas pare fora do destino
			GerenciadorLog.finalizar_tentativa(false)
			var aviso = _obter_ui("AvisoLabel")
			var botao = _obter_ui("Reiniciar")
			if aviso: aviso.visible = true
			if botao: botao.visible = true
	else:
		# Sucesso absoluto no objetivo da fase atual!
		var sucesso = _obter_ui("SucessoLabel")
		GerenciadorLog.finalizar_tentativa(true)
		if sucesso: sucesso.visible = true
		GlobalJogo.proxima_fase()
		GerenciadorLog.reiniciar_e_continuar_cronometro()

# Executa os blocos que estão dentro do REPITA a quantidade de vezes escolhida
func executar_repita(bloco_repita):
	for i in bloco_repita.obter_vezes():
		for item in bloco_repita.obter_blocos():
			var comando = item.nome_comando
			var retangulo = item.get_node("ColorRect")
			var cor_original = retangulo.color

			retangulo.color = Color.WEB_GRAY
			await get_tree().create_timer(0.3).timeout

			if comando == "AVANÇAR":
				var passo_ok = await avancar()
				if passo_ok == false:
					bloco_com_erro = item
					cor_padrao_erro = cor_original

					GerenciadorLog.finalizar_tentativa(false)

					var aviso = _obter_ui("AvisoLabel")
					var botao = _obter_ui("Reiniciar")
					if aviso: aviso.visible = true
					if botao: botao.visible = true
					return false

			elif comando == "VIRAR À ESQUERDA" or comando == "VIRAR_ESQUERDA":
				virar_esquerda()
			elif comando == "VIRAR À DIREITA" or comando == "VIRAR_DIREITA":
				virar_direita()

			await get_tree().create_timer(0.5).timeout
			retangulo.color = cor_original
	return true

func _on_botao_reiniciar_pressed():
	var aviso_label = _obter_ui("AvisoLabel")
	var sucesso_label = _obter_ui("SucessoLabel")
	var botao_reiniciar = _obter_ui("Reiniciar")
	var contador_label = _obter_ui("ContadorLabel")
	direcao = Vector2.UP
	
	if aviso_label: aviso_label.visible = false
	if sucesso_label: sucesso_label.visible = false
	if botao_reiniciar: botao_reiniciar.visible = false
	
	if bloco_com_erro != null:
		if bloco_com_erro.has_node("ColorRect"):
			bloco_com_erro.get_node("ColorRect").color = cor_padrao_erro
		bloco_com_erro = null 
	
	position = posicao_inicial
	var fase_atual = get_tree().current_scene.scene_file_path
	if "Fase_04" in fase_atual:
		direcao = Vector2.RIGHT
	elif "Fase_05" in fase_atual:
		direcao = Vector2.RIGHT
	elif "Fase_07" in fase_atual:
		direcao = Vector2.LEFT
	elif "Fase_09" in fase_atual:
		direcao = Vector2.RIGHT
	else: 
		direcao = Vector2.UP
	atualizar_sprite()
	
	tentativas += 1
	if contador_label:
		contador_label.text = "Tentativas: " + str(tentativas)
	
	GerenciadorLog.reiniciar_e_continuar_cronometro()
