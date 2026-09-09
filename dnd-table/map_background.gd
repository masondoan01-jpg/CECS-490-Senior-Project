extends Node2D

func _ready():
	for child in get_children():
		if child is Sprite2D and child.texture:
			var tex_size = child.texture.get_size()
			child.scale = Vector2(1920.0 / tex_size.x, 1080.0 / tex_size.y)
			child.position = Vector2(960, 540)
