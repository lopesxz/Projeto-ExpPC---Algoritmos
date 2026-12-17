extends Node

var bloco_selecionado = null

# Fica true enquanto o Mauro está executando o algoritmo (andando).
# Nesse tempo a Área de Montagem não pode ser alterada.
signal execucao_mudou(executando)
var executando = false:
	set(valor):
		executando = valor
		execucao_mudou.emit(valor)

# Função para avançar automaticamente para a fase seguinte
func proxima_fase() -> void:
	var objetivo_nodes = get_tree().get_nodes_in_group("objetivo_group")

	if objetivo_nodes.size() > 0:
		var scene = objetivo_nodes[0].get("next_scene")
		if not (scene is PackedScene):
			push_warning("Objetivo sem next_scene valido (falta o script objetivo.gd?)")
			scene = null
		
		if scene:
			get_tree().change_scene_to_packed(scene)
		else:
			print("Fim das fases! A voltar ao menu principal...")
			get_tree().change_scene_to_file("res://Cenas/Menu/menu_principal.tscn")
	else:
		print("Nao ha nodo objetivo!!")
