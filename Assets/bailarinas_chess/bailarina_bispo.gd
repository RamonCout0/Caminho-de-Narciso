extends PecaXadrez

func _nome() -> String:
	return "Bispo"

func _direcoes() -> Array[Vector2i]:
	return [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
