extends Node2D
@onready var painel_madeira: Sprite2D = $InterfaceBlocos/Tutorial/PainelMadeiraTutorial

@onready var disable_top_ui: Label = $InterfaceBlocos/Tutorial/DisableTopUI #BLOQUEIO DOS COMANDOS DE CIMA
@onready var disable_lower_ui_all: Label = $InterfaceBlocos/Tutorial/DisableLowerUIAll
@onready var disable_lower_ui_except_repita: Label = $InterfaceBlocos/Tutorial/DisableLowerUIExceptRepita

@onready var mao_aponta: Sprite2D = $InterfaceBlocos/Tutorial/Aponta
@onready var mao: Sprite2D = $InterfaceBlocos/Tutorial/Mao
@onready var animation_player: AnimationPlayer = $InterfaceBlocos/Tutorial/AnimationPlayer
@onready var explosion_animation: AnimatedSprite2D = $InterfaceBlocos/Tutorial/Explosion

@onready var diag1: Label = $InterfaceBlocos/Tutorial/Diag1
@onready var diag2: Label = $InterfaceBlocos/Tutorial/Diag2
@onready var diag3: Label = $InterfaceBlocos/Tutorial/Diag3
@onready var diag4: Label = $InterfaceBlocos/Tutorial/Diag4
@onready var diag5: Label = $InterfaceBlocos/Tutorial/Diag5
@onready var diag6: Label = $InterfaceBlocos/Tutorial/Diag6
@onready var diag7: Label = $InterfaceBlocos/Tutorial/Diag7
@onready var diag8: Label = $InterfaceBlocos/Tutorial/Diag8

@onready var botao_proximo: Button = $InterfaceBlocos/Tutorial/BotaoProximo
@onready var imagem_proximo: Sprite2D = $InterfaceBlocos/Tutorial/ImagemProximoMadeira

@onready var lista_blocos:VFlowContainer = $InterfaceBlocos/Control/AreaMontagem/ListaBlocos

@onready var bloco_avancar: Control = get_tree().current_scene.find_child("Avancar")
@onready var bloco_repita: VBoxContainer = get_tree().current_scene.find_child("Repita")
@onready var bloco_virar_direita: Control = get_tree().current_scene.find_child("Virar Direita")
@onready var area_montagem: ColorRect = get_tree().current_scene.find_child("AreaMontagem")

var f: int = 0

func _ready() -> void:
	f = 0
	
	# Adicionando 7 avançar no painel
	for i in range(7):
		area_montagem.adicionar_bloco(bloco_avancar.duplicate())
	
	area_montagem.adicionar_bloco(bloco_virar_direita.duplicate())
	area_montagem.adicionar_bloco(bloco_avancar.duplicate())
	area_montagem.adicionar_bloco(bloco_avancar.duplicate())
	area_montagem.adicionar_bloco(bloco_virar_direita.duplicate())
	
	# Desliga a UI
	disable_top_ui.visible = true
	disable_lower_ui_all.visible = true 
	
	explosion_animation.visible = false
	
	# Desliga os outros diálogos que ainda não serão usados
	diag2.visible = false
	diag3.visible = false
	diag4.visible = false
	diag5.visible = false
	diag6.visible = false
	diag7.visible = false
	diag8.visible = false
	
	# Liga painel e diálogo 1
	painel_madeira.visible = true
	diag1.visible = true
	imagem_proximo.visible = true
	botao_proximo.visible = true
	
	# Desliga mãos e reinicia o animation player
	mao.visible = false
	mao_aponta.visible = false
	animation_player.play("RESET")

func _on_botao_proximo_pressed() -> void:
	if f == 0:
		diag1.visible = false
		diag2.visible = true
		f += 1
	elif f == 1:
		diag2.visible = false
		diag3.visible = true
		
		# Vamos criar o nosso repita com um "AVANÇAR" dentro
		area_montagem.apagar_todos_blocos()
		area_montagem.adicionar_bloco(bloco_repita)
		
		# Só dá pra mexer no repita depois que ele entra na cena (antes disso os @onready dele são null)
		var repita_custom: VBoxContainer = lista_blocos.get_child(-1)
		repita_custom.adicionar_bloco(bloco_avancar)
		repita_custom.setar_vezes(7)
		
		area_montagem.adicionar_bloco(bloco_virar_direita.duplicate())
		area_montagem.adicionar_bloco(bloco_avancar.duplicate())
		area_montagem.adicionar_bloco(bloco_avancar.duplicate())
		area_montagem.adicionar_bloco(bloco_virar_direita.duplicate())
		
		explosion_animation.visible = true
		explosion_animation.play("explosion")
		await explosion_animation.animation_finished
		explosion_animation.visible = false
		
		f += 1
	elif f == 2:
		diag3.visible = false
		diag4.visible = true
		
		mao_aponta.visible = true
		animation_player.play("aponta-1")
		
		f += 1
	elif f == 3:
		diag4.visible = false
		diag5.visible = true
		
		botao_proximo.visible = false
		imagem_proximo.visible = false
		
		disable_lower_ui_all.visible = false
		
		mao_aponta.visible = false
		mao.visible = true
		animation_player.play("mao-1")

var repita_jogador: VBoxContainer = null
func _on_comando_adicionado():
	if f != 3:
		return
	
	var comando: Node = area_montagem.get_ultimo_bloco()
	
	if f == 3 and comando.has_method("get_nome_comando") and comando.get_nome_comando() == "REPITA":
		repita_jogador = comando
		
		# Pede pra adicionar o AVANÇAR dentro do REPITA
		diag5.visible = false
		diag6.visible = true
		
		mao.visible = true
		animation_player.play("mao-2")
		
		f += 1
	else:
		# Comando errado. Apagamos ele
		area_montagem.apagar_ultimo_bloco()
	
func _on_repita_vezes_changed(vezes: int) -> void:
	if f == 5 and vezes == 7:
		disable_top_ui.visible = false
		disable_lower_ui_all.visible = true
		
		diag7.visible = false
		diag8.visible = true
		
		mao_aponta.visible = true
		animation_player.play("aponta-3")
		
		f += 1

# Chamado quando o usuário adiciona um comando dentro do repita
func _on_repita_comando_adicionado(comando: Node) -> void:
	if f != 4:
		return
	
	if f == 4 and comando.has_method("get_nome_comando") and comando.get_nome_comando() == "AVANÇAR":
		# Avançar foi adicionado dentro do REPITA.
		# Agora pedimos pra mudar o número de vezes que o REPITA executa
		diag6.visible = false
		diag7.visible = true
		
		mao.visible = false
		mao_aponta.visible = true
		animation_player.play("aponta-2")

		f += 1
	else:
		# Comando errado foi adicionado, excluimos ele
		repita_jogador.apagar_ultimo_bloco()


func _on_executar_pressed() -> void:
	mao.visible = false
	mao_aponta.visible = false
	
	animation_player.play("RESET")
	
	diag8.visible = false
	painel_madeira.visible = false
	imagem_proximo.visible = false
	botao_proximo.visible = false
