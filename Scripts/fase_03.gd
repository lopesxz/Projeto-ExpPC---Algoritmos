extends Node2D

@onready var muito_bem_label: Label = $InterfaceBlocos/MuitoBemLabel
@onready var disable_lower_ui_all: Label = $InterfaceBlocos/DisableLowerUIAll
@onready var painel_madeira: Sprite2D = $InterfaceBlocos/PainelMadeiraTutorial
@onready var botao_estoupronto: Button = $InterfaceBlocos/BotaoEstouPronto
@onready var imagem_estoupronto: Sprite2D = $InterfaceBlocos/ImagemEstouPronto

func _ready() -> void:
	painel_madeira.visible = true
	botao_estoupronto.visible = true
	disable_lower_ui_all.visible = true
	imagem_estoupronto.visible = true
	muito_bem_label.visible = true


func _on_botao_estou_pronto_pressed() -> void:
	muito_bem_label.visible = false
	painel_madeira.visible = false
	botao_estoupronto.visible = false
	disable_lower_ui_all.visible = false
	imagem_estoupronto.visible = false
