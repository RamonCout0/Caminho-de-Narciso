extends ColorRect

# Tela de Opções do menu principal: coloca o painel de opções
# (UI/Opcoes/painel_opcoes.gd) acima do botão "MENU" que já existe.

@onready var _lista: VBoxContainer = $MarginContainer/PanelContainer/VBoxContainer

func _ready() -> void:
	var painel := PainelOpcoes.new()
	painel.mostrar_voltar = false # o botão "MENU" da cena já faz isso
	_lista.add_child(painel)
	_lista.move_child(painel, 0)
