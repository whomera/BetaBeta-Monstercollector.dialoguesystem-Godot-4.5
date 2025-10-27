extends NinePatchRect

# ========================================
# CONSTANTS
# ========================================
const MAX_VISIBLE_LINES = 3
const CHAR_SPEED = 0.03
const SCROLL_DURATION = 0.7
const LABEL_START_POS = Vector2(39.0, 0.0)

# ========================================
# STATE MACHINE
# ========================================
enum DialogState {
	HIDDEN,
	WRITING,
	WAITING_FOR_INPUT,
	SCROLLING,
	CLOSING
}

# ========================================
# VARIABLES
# ========================================
var dialog_lines: Array = []
var current_line_index: int = 0
var current_state: DialogState = DialogState.HIDDEN
var line_height: float = 63.0  # Will be calculated dynamically

# ========================================
# NODE REFERENCES
# ========================================
@onready var label: RichTextLabel = $RichTextLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var input_timer: Timer = $Timer
@onready var scroll_timer: Timer = $Timer2
@onready var button: Button = $Button

# ========================================
# INITIALIZATION
# ========================================
func _ready() -> void:
	dialog_lines = new_script.lines
	hide()
	reset_label()
	
	# Calculate actual line height dynamically
	calculate_line_height()
	
	# Debug info
	print("Dialog System Ready")
	print("Lines loaded: ", dialog_lines.size())
	print("Line height: ", line_height)

func calculate_line_height() -> void:
	# Temporarily set text to measure line height
	var original_text = label.text
	var original_visible = label.visible_characters
	
	label.text = dialog_lines[0] if dialog_lines.size() > 0 else "Test"
	label.visible_characters = -1
	
	# Wait for the label to update its size
	await get_tree().process_frame
	
	# Try to get line height from the label
	if label.get_line_count() > 0:
		# Calculate from total height divided by line count
		var content_height = label.get_content_height()
		line_height = content_height / label.get_line_count()
		print("✅ Calculated line height: ", line_height)
	else:
		# Fallback to default
		line_height = 63.0
		print("⚠️ Using fallback line height: ", line_height)
	
	# Restore original state
	label.text = original_text
	label.visible_characters = original_visible

func reset_label() -> void:
	label.visible_characters = 0
	label.position = LABEL_START_POS

# ========================================
# INPUT HANDLING
# ========================================
func _process(_delta: float) -> void:
	# Show dialog when space is pressed and dialog is hidden
	if Input.is_action_just_pressed("ui_space") and current_state == DialogState.HIDDEN:
		show_dialog()
		return
	
	# Handle space input during active dialog
	if Input.is_action_just_pressed("ui_space") and current_state != DialogState.HIDDEN:
		handle_space_input()

func handle_space_input() -> void:
	match current_state:
		DialogState.WRITING:
			# Skip typewriter effect
			skip_writing_animation()
		
		DialogState.WAITING_FOR_INPUT:
			# Check if we need to scroll or advance
			if should_scroll_text():
				scroll_text()
			else:
				advance_to_next_line()
		
		DialogState.SCROLLING:
			# Ignore input while scrolling
			pass

# ========================================
# DIALOG FLOW CONTROL
# ========================================
func show_dialog() -> void:
	if not input_timer.is_stopped():
		return
	
	current_state = DialogState.WRITING
	current_line_index = 0
	show()
	display_current_line()

func display_current_line() -> void:
	label.text = dialog_lines[current_line_index]
	reset_label()
	
	var char_count = label.get_total_character_count()
	var duration = char_count * CHAR_SPEED
	
	animation_player.play("text_whrite")
	input_timer.wait_time = duration + 0.2
	input_timer.start()
	
	current_state = DialogState.WRITING

func skip_writing_animation() -> void:
	if current_state != DialogState.WRITING:
		return
	
	# Show all characters immediately
	label.visible_characters = -1
	animation_player.stop()
	input_timer.stop()
	current_state = DialogState.WAITING_FOR_INPUT

func should_scroll_text() -> bool:
	var line_count = label.get_line_count()
	var current_scroll_lines = abs(round(label.position.y / line_height))
	
	# Need to scroll if:
	# 1. Text has more lines than visible area
	# 2. Haven't scrolled enough to show all lines
	var needs_scroll = line_count > MAX_VISIBLE_LINES and current_scroll_lines < (line_count - MAX_VISIBLE_LINES)
	
	return needs_scroll

func scroll_text() -> void:
	if current_state == DialogState.SCROLLING or not scroll_timer.is_stopped():
		return
	
	current_state = DialogState.SCROLLING
	scroll_text_smooth()
	
	scroll_timer.wait_time = SCROLL_DURATION
	scroll_timer.start()

func advance_to_next_line() -> void:
	current_line_index += 1
	
	if current_line_index >= dialog_lines.size():
		close_dialog()
	else:
		display_current_line()

func close_dialog() -> void:
	current_state = DialogState.CLOSING
	current_line_index = 0
	hide()
	reset_label()
	current_state = DialogState.HIDDEN

# ========================================
# ANIMATION CONTROL (Dynamic Scrolling)
# ========================================
func scroll_text_smooth() -> void:
	var current_y = label.position.y
	var target_y = current_y - (line_height * MAX_VISIBLE_LINES)
	
	# Use tween for smooth scrolling based on actual line height
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(label, "position:y", target_y, SCROLL_DURATION)
	
	print("Scrolling from Y:", current_y, " to Y:", target_y, " (", MAX_VISIBLE_LINES, " lines)")

# ========================================
# TIMER CALLBACKS
# ========================================
func _on_timer_timeout() -> void:
	# Input timer finished - writing animation complete
	if current_state == DialogState.WRITING:
		current_state = DialogState.WAITING_FOR_INPUT

func _on_timer_2_timeout() -> void:
	# Scroll timer finished
	if current_state == DialogState.SCROLLING:
		current_state = DialogState.WAITING_FOR_INPUT

# ========================================
# ANIMATION CALLBACKS
# ========================================
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "text_whrite" and current_state == DialogState.WRITING:
		current_state = DialogState.WAITING_FOR_INPUT

# ========================================
# DEBUG (Remove in production)
# ========================================
func _on_button_pressed() -> void:
	if current_state == DialogState.WAITING_FOR_INPUT:
		scroll_text()

# Debug hotkeys - remove in production
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build():
		if event.is_action_pressed("ui_y"):
			print_debug_info()
		elif event.is_action_pressed("ui_+"):
			debug_next_line()
		elif event.is_action_pressed("ui_-"):
			debug_prev_line()
		elif event.is_action_pressed("ui_spaceb"):
			# Manual reset position
			label.position = LABEL_START_POS
			print("Label position reset")

func print_debug_info() -> void:
	var line_count = label.get_line_count()
	var current_scroll_lines = abs(round(label.position.y / line_height))
	var needs_more_scroll = line_count > MAX_VISIBLE_LINES and current_scroll_lines < (line_count - MAX_VISIBLE_LINES)
	
	print("\n=== DEBUG INFO ===")
	print("State: ", DialogState.keys()[current_state])
	print("Current Line Index: ", current_line_index, "/", dialog_lines.size())
	print("---")
	print("Label Position Y: ", label.position.y)
	print("Line Height: ", line_height)
	print("Scrolled Lines: ", current_scroll_lines)
	print("---")
	print("Total Line Count: ", line_count)
	print("Visible Line Count: ", label.get_visible_line_count())
	print("Max Visible Lines: ", MAX_VISIBLE_LINES)
	print("---")
	print("Should Scroll: ", needs_more_scroll)
	print("Visible Characters: ", label.visible_characters, "/", label.get_total_character_count())
	print("==================\n")

func debug_next_line() -> void:
	current_line_index = min(current_line_index + 1, dialog_lines.size() - 1)
	display_current_line()
	print("→ Line Index: ", current_line_index)

func debug_prev_line() -> void:
	current_line_index = max(current_line_index - 1, 0)
	display_current_line()
	print("← Line Index: ", current_line_index)
