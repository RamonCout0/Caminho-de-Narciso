extends PecaXadrez

func _nome() -> String:
	return "Torre"

func _direcoes() -> Array[Vector2i]:
	return [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
