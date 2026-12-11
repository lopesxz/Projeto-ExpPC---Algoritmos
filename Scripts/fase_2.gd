extends CanvasLayer

@onready var painel_madeira: Sprite2D = $PainelMadeiraTutorial
@onready var seu_trabalho_label: Label = $SeuTrabalhoLabel
@onready var mauro_ja_sabe_label: Label = $MauroJaSabeLabel
@onready var adicione_label: Label = $AdicioneLabel
@onready var botao_proximo: BaseButton = $BotaoProximo
@onready var imagem_proximo: Sprite2D = $ImagemProximoMadeira
@onready var utilize_label: Label = $UtilizeSetasLabel
@onready var execute_label: Label = $ExecuteLabel
@onready var selecione_label: Label = $SelecioneLabel

@onready var disable_lower_ui_all: Label = $DisableLowerAll
@onready var disable_trash: Label = $DisableTrash
@onready var disable_setas: Label = $DisableSetas
@onready var disable_executar: Label = $DisableExecutar

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var mao_aponta: Sprite2D = $Aponta
@onready var mao_pega: Sprite2D = $Mao
@onready var disable_lower_ui_montagem: Label = $DisableLowerUIAreaMontagem
@onready var disable_lower_ui_montagem2: Label = $DisableLowerUIAreaMontagem2
@onready var disable_lower_except_turn: Label = $DisableLowerUIExceptTurn

var f: int = 0
var clique_setas: int = 0
func _ready() -> void:
	var bloco_avancar: Control = get_tree().current_scene.find_child("Avancar")
	var area_montagem: ColorRect = get_tree().current_scene.find_child("AreaMontagem")
	
	# Desabilita todos os comandos (de cima e de baixo)
	disable_executar.visible = true
	disable_trash.visible = true
	disable_setas.visible = true
	disable_lower_ui_all.visible = true
	
	painel_madeira.visible = true
	imagem_proximo.visible = true
	botao_proximo.visible = true
	mauro_ja_sabe_label.visible = true
	disable_lower_except_turn.visible = true
	disable_lower_ui_montagem.visible = true
	disable_lower_ui_montagem2.visible = true
	
	
	
	
	mao_aponta.visible = false
	mao_pega.visible = false
	animation_player.play("RESET")

	area_montagem.bloco_foi_selecionado.connect(_on_area_montagem_bloco_selecionado)

	for i in range(8):
		area_montagem.adicionar_bloco(bloco_avancar.duplicate())

func _on_botao_proximo_pressed() -> void:
	f += 1

	if f == 1:
		mauro_ja_sabe_label.visible = false
		seu_trabalho_label.visible = true
		
		# Mão apontando para o VIRAR À DIREITA
		mao_aponta.visible = true
		animation_player.play("aponta-1")
	elif f == 2:
		seu_trabalho_label.visible = false
		adicione_label.visible = true
		botao_proximo.visible = false
		imagem_proximo.visible = false
		
		# Mão pegando o virar e arrastando p/ a área de montagem
		mao_aponta.visible = false
		mao_pega.visible = true
		animation_player.play("arrasta-1")
		# Habilita clicar nos comandos
		disable_lower_ui_all.visible = false

func _on_area_montagem_comando_adicionado() -> void:
	if f == 2:
		adicione_label.visible = false
		selecione_label.visible = true
		
		# Mão apontando p/ clicar no comando adicionado
		mao_pega.visible = false
		animation_player.play("aponta-2")
		mao_aponta.visible = true
		
		# Desabilita clicar nos comandos de baixo
		disable_lower_ui_all.visible = true
		
		f += 1

func _on_area_montagem_bloco_selecionado(bloco) -> void:
	# Só reage quando o bloco selecionado for o VIRAR À DIREITA
	if bloco.nome_comando == "VIRAR_DIREITA" and f == 3:
		selecione_label.visible = false
		utilize_label.visible = true
		
		# Mão apontando p/ clicar na seta pra cima
		animation_player.play("aponta-3")
		# Habilita clicar nas setas
		disable_setas.visible = false
		
		f += 1

func _on_seta_cima_pressed() -> void:
	clique_setas += 1
	if clique_setas == 7:
		utilize_label.visible = false
		painel_madeira.visible = true
		execute_label.visible = true
		
		# Mão apontando p/ clicar em "executar"
		animation_player.play("aponta-4")
		# Desabilita clicar nas setas
		disable_setas.visible = true
		# Habilita o executar
		disable_executar.visible = false

func _on_executar_pressed() -> void:
	if clique_setas == 7:
		painel_madeira.visible = false
		execute_label.visible = false
		
		# Desliga as animações
		mao_aponta.visible = false
		mao_pega.visible = false
		animation_player.play("RESET")
		
		# Desabilita o executar
		disable_executar.visible = true
