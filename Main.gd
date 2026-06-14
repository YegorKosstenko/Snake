extends Node2D


var speed : float = 0.15
var points_to_snake : Array[Vector2i] = []

var size_cell : int = 32

var direction : Vector2i = Vector2i.ZERO
var last_direction : Vector2i = Vector2i.RIGHT
var current_direction : Vector2i = Vector2i.RIGHT

var position_snake : Vector2i = Vector2i.ZERO
var position_apple : Vector2i = Vector2i.ZERO

var length_snake : int = 1

var game_over : bool = false
var pause : bool = false


func _ready():
	new_game()


func new_game():
	length_snake = 1
	
	game_over = false
	
	pause = false
	
	var timer_update = Timer.new()
	
	timer_update.wait_time = speed
	timer_update.timeout.connect(update_move)
	timer_update.name = "Timer_update"
	add_child(timer_update)
	
	points_to_snake.append(Vector2i(7, 7))
	points_to_snake.append(Vector2i(8, 7))
	
	position_snake = Vector2i(8, 7)
	
	respawn_apple()
	
	timer_update.start()


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"): pause = not pause
	
	Input.set_mouse_mode(Input.MouseMode.MOUSE_MODE_HIDDEN)
	
	direction = Vector2i(Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down"))
	
	if direction != Vector2i.ZERO and direction != current_direction * -1:
		last_direction = direction
	
	if game_over:
		if Input.is_action_just_pressed("ui_accept"):
			new_game()


func update_move():
	if not pause:
		current_direction = last_direction
		
		position_snake += last_direction
		
		if points_to_snake.size() > length_snake:
			points_to_snake.remove_at(0)
		
		for i in points_to_snake:
			if position_snake == i:
				game_over = true
		
		if (position_snake.x > Vector2i.ONE.x * 19) or (position_snake.y > Vector2i.ONE.y * 19) or (position_snake.x < Vector2i.ZERO.x) or (position_snake.y < Vector2i.ZERO.y):
			game_over = true
		
		points_to_snake.append(position_snake)
		
		if position_snake == position_apple:
			length_snake += 1
			respawn_apple()
		
	queue_redraw()


func respawn_apple():
	position_apple = Vector2i(randi_range(0, 19), randi_range(0, 19))
	
	for points in points_to_snake:
		if position_apple == points:
			position_apple = Vector2i(randi_range(0, 19), randi_range(0, 19))


func _draw():
	if game_over:
		draw_string(ThemeDB.fallback_font, Vector2(64, 64), "GAME OVER!", HORIZONTAL_ALIGNMENT_LEFT, -1, ThemeDB.fallback_font_size)
		draw_string(ThemeDB.fallback_font, Vector2(64, get_viewport_rect().size.y - 64), "Press ENTER or SPACE for start new game.", HORIZONTAL_ALIGNMENT_LEFT, -1, ThemeDB.fallback_font_size)
		draw_string(ThemeDB.fallback_font, Vector2(64, 88), "Score: %d" % (length_snake - 1), HORIZONTAL_ALIGNMENT_LEFT, -1, ThemeDB.fallback_font_size)
		
		points_to_snake.clear()
		
		if has_node("Timer_update"):
			get_node("Timer_update").stop()
			get_node("Timer_update").timeout.disconnect(update_move)
			get_node("Timer_update").queue_free()
		
		last_direction = Vector2i.RIGHT
	else:
		for x in 20:
			for y in 20:
				draw_rect(Rect2(Vector2(x, y) * size_cell, Vector2.ONE * size_cell), Color(0.1, 0.1, 0.1, 1.0), false, 1.0, true)
		
		draw_rect(Rect2(position_apple * size_cell, Vector2.ONE * size_cell), Color.RED, true, -1.0, true)
		
		for points in points_to_snake:
			draw_rect(Rect2(points * size_cell, Vector2.ONE * size_cell), Color.GREEN, true, -1.0, true)
		
		if pause:
			draw_string(ThemeDB.fallback_font, Vector2(64, 64), "Pause  I I", HORIZONTAL_ALIGNMENT_LEFT, -1, ThemeDB.fallback_font_size)
			
