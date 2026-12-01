extends PecaXadrez

func _nome() -> String:
	return "Cavalo"

func _direcoes() -> Array[Vector2i]:
	return [Vector2i(2, 1), Vector2i(2, -1), Vector2i(-2, 1), Vector2i(-2, -1),
			Vector2i(1, 2), Vector2i(1, -2), Vector2i(-1, 2), Vector2i(-1, -2)]

func _desliza() -> bool:
	return false
