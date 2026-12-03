extends CanvasLayer

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var painel_madeira: Sprite2D = $PainelMadeiraTutorial
@onready var disable_top_ui: Label = $DisableTopUI #Bloqueio do excluir todos
@onready var disable_lower_except: Label = $DisableLowerUIExceptTurn
@onready var seu_trabalho_label: Label = $SeuTrabalhoLabel
@onready var mauro_ja_sabe_label: Label = $MauroJaSabeLabel
@onready var adicione_label: Label = $AdicioneLabel
@onready var botao_proximo: BaseButton = $BotaoProximo
@onready var imagem_proximo: Sprite2D = $ImagemProximoMadeira
@onready var disable_lower_all: Label = $DisableLowerAll
@onready var utilize_label: Label = $UtilizeSetasLabel
@onready var execute_label: Label = $ExecuteLabel
@onready var selecione_label: Label = $SelecioneLabel

var f: int = 0
var clique_setas: int = 0
func _ready() -> void:
	var bloco_avancar: Control = get_tree().current_scene.find_child("Avancar")
	var area_montagem: ColorRect = get_tree().current_scene.find_child("AreaMontagem")
	disable_top_ui.visible = true
	disable_lower_all.visible = true
	painel_madeira.visible = true
	imagem_proximo.visible = true
	botao_proximo.visible = true
	mauro_ja_sabe_label.visible = true

	area_montagem.bloco_foi_selecionado.connect(_on_area_montagem_bloco_selecionado)

	for i in range(8):
		area_montagem.adicionar_bloco(bloco_avancar.duplicate())
	


func _on_botao_proximo_pressed() -> void:
	f += 1
	if f == 1:
		mauro_ja_sabe_label.visible = false
		seu_trabalho_label.visible = true
		#MAO APONTANDO PRO VIRAR (PLAY)
	if f == 2:
		seu_trabalho_label.visible = false
		adicione_label.visible = true
		botao_proximo.visible = false
		imagem_proximo.visible = false
		disable_lower_all.visible = false
		disable_lower_except.visible = true
		# MAO APONTANDO PRO VIRAR STOP
		# MAO PEGANDO O VIRAR E COLOCANDO NA AREA DE MONTAGEM (PLAY)

func _on_area_montagem_comando_adicionado() -> void:
	if f == 2:
		# MAO PEGANDO O VIRAR E COLOCANDO NA AREA DE MONTAGEM (STOP)
		adicione_label.visible = false
		selecione_label.visible = true
		#MAO APONTANDO PRO BLOCO DE SELECIONAR
		f += 1

func _on_area_montagem_bloco_selecionado(bloco) -> void:
	# Só reage quando o bloco selecionado for o VIRAR À DIREITA
	if bloco.nome_comando == "VIRAR_DIREITA":
		if f == 3:
			selecione_label.visible = false
			utilize_label.visible = true
			f += 1
			# ANIMAÇÃO DA MAO APONTANDO PRA SETA PRA CIMA (PLAY)

func _on_seta_cima_pressed() -> void:
	clique_setas += 1
	if clique_setas == 7:
		utilize_label.visible = false
		painel_madeira.visible = true
		execute_label.visible = true
		# ANIMAÇÃO DA MAO APONTANDO PRA SETA PRA CIMA (STOP)


func _on_executar_pressed() -> void:
	if clique_setas == 7:
		painel_madeira.visible = false
		execute_label.visible = false
