extends Resource
class_name QuadroCutscene

# Um quadro (imagem) de uma cutscene. Para trocar a arte, redesenhe o
# PNG em Assets/Cutscenes/ com o mesmo nome — nada mais precisa mudar.

@export var imagem: Texture2D
@export_multiline var legenda: String = ""
## Segundos na tela (o jogador pode pular com E/Espaço depois de 0.5s).
@export var duracao: float = 4.0
@export var som: AudioStream
## Treme a imagem (batida, susto).
@export var tremer: bool = false
## Clarão no início do quadro (alpha 0 = sem clarão).
@export var cor_clarao: Color = Color(1, 1, 1, 0)
## Zoom lento durante o quadro (1.0 = parado).
@export var zoom_final: float = 1.06
