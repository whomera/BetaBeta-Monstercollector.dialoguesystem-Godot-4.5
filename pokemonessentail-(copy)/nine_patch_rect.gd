extends NinePatchRect
var dialog_lines = new_script.lines
var current_line_index: int = 0
var twenty = Vector2(0, -20)
@onready var button = $Button
@onready var labellev = $RichTextLabel.position.y
@onready var label = $RichTextLabel
@onready var animation_player = $AnimationPlayer
@onready var input_timer = $Timer
@onready var scroll_timer = $Timer2
func _ready():
	# Crea un nuovo nodo Label
	hide()
	label.set_visible_characters(0)
	$RichTextLabel.set_position(Vector2(39.0, 0))
	# Cole linee di testo
	var visible_line_count = label.get_visible_line_count()
	var line_count = label.get_line_count()

	# Stampa il numero di linee
	print("Numero di linee: ", line_count)
	print("Numero di linee: ", visible_line_count)
func _process(delta):
	label.text = dialog_lines[current_line_index]  
	var new_line_count =    $RichTextLabel.get_line_count()
	var currenty_line = dialog_lines[current_line_index]
	var labellev = $RichTextLabel.position
	var line_count = label.get_line_count()
	var visible_line_count = label.get_visible_line_count()
	
	if Input.is_action_just_pressed("ui_space") and current_line_index < dialog_lines.size() and input_timer.is_stopped() :
		
		if (round(labellev.y/23) - 3) >= -(line_count) -1 :
			vertical_animation()
			scroll_timer.wait_time = 0.7
			scroll_timer.start()
		elif (round(labellev.y/23) ) <= -(line_count) +1 and  (current_line_index +1) < dialog_lines.size() and scroll_timer.is_stopped() : 
			var visible_characters_duration = label.get_total_character_count() * 0.05  
			text_animation()
			current_line_index =+  1
			animation_player.play("text_whrite")
			input_timer.wait_time = visible_characters_duration + 0.02
			input_timer.start()
		elif Input.is_action_just_pressed("ui_space") and (current_line_index +1) == dialog_lines.size():
			current_line_index = 0
			hide()
			# Disabilita la funzione _process()
			
			label.set_visible_characters(0)
			$RichTextLabel.set_position(Vector2(39.0, 0))
			await get_tree().create_timer(0.5).timeout
		
	if Input.is_action_just_pressed("ui_space") and not visible  and scroll_timer.is_stopped() :
		var visible_characters_duration = label.get_total_character_count() * 0.05
		show()
		text_animation()
		current_line_index = 0
		animation_player.play("text_whrite")
		input_timer.wait_time = visible_characters_duration + 0.2
		input_timer.start()
	

			
	elif Input.is_action_just_pressed("ui_spaceb"):
		$RichTextLabel.set_position(Vector2(39.0 , 0))
		#current_line_index += 1
	
	if Input.is_action_just_pressed("ui_+"):
		current_line_index += 1
		print(current_line_index)
	elif Input.is_action_just_pressed("ui_-"):
		current_line_index -= 1
		print(current_line_index)
	if Input.is_action_just_pressed("ui_y"):
		print("labellev",    labellev.y)
		print("nuovo line count",    $RichTextLabel.get_line_count())
		print("labellev n.", labellev.y/23)
		print("line_count", -(line_count ) +3)
		print("current_line_index", current_line_index)
		print("dialog_lines.size", dialog_lines.size())
		print($RichTextLabel.visible_characters)
		print($RichTextLabel.get_line_height(0))
		print(new_script.lines, new_script.lines.size(), ".",line_count,".",visible_line_count,".",dialog_lines[current_line_index] )


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	pass


func _on_button_pressed():
	vertical_animation() 
	await get_tree().create_timer(2).timeout
	
func vertical_animation():
	label.text = dialog_lines[current_line_index]  
	var currenty_line = dialog_lines[current_line_index]
	var labellev = $RichTextLabel.position
	var line_count = label.get_line_count()
	if labellev.y == 0.0:
		print("Numero di linee: ", line_count,  )
		print(labellev)
		animation_player.play("text_move_up1")
		await get_tree().create_timer(3).timeout
		print("text_move_up1")
		if (labellev.y/60) < line_count:
			print("bingo")
	elif labellev.y == -70:
		print(labellev)
		print("Numero di linee: ", line_count)
		animation_player.play("text_move_up2")
		await get_tree().create_timer(3).timeout
		print("text_move_up2")
		if (labellev.y/60) < line_count:
			print("bingo")
	elif labellev.y == -135:
		print(labellev)
		print("Numero di linee: ", line_count)
		animation_player.play("text_move_up3")
		await get_tree().create_timer(3).timeout
		print("text_move_up3")
		if (labellev.y/60) < line_count:
			print("bingo")
func text_animation():
	var currenty_line = dialog_lines[current_line_index]
	
	label.text = dialog_lines[current_line_index]  
	var labellev = $RichTextLabel.position
	var line_count = label.get_line_count()
	current_line_index += 1
	$RichTextLabel.set_position(Vector2(39.0 , 0))
	$RichTextLabel.set_visible_characters(0)
	var visible_characters_duration = label.get_total_character_count() + 0.25
	animation_player.play("text_whrite")
	input_timer.wait_time = visible_characters_duration
	input_timer.start()
	
