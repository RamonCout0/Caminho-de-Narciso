extends Resource
class_name Cutscene

# Lista de quadros tocados em sequência pelo autoload "Cutscenes".
# Crie um .tres em Content/Cutscenes/, adicione quadros no Inspector.

@export var quadros: Array[QuadroCutscene] = []
## Música opcional que toca por baixo da cutscene inteira.
@export var musica: AudioStream
## ID para tocar só uma vez por save (vazio = toda vez).
@export var id_unico: String = ""
