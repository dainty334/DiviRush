# Words screen (D-036): the Words Level of Episode 1, 5 questions on the words of division
# (quotient, dividend, divisor, shared equally, equal groups). There is no timer and there are no
# points: the learner reads the question and taps one wide answer button. A wrong tap turns that
# button red and the right one green, then the next question comes, as in the division-fact Levels.
# At the end the screen shows how many were right; 4 of 5 passes with a tick. A pass gives no Stars
# and is not counted in the Records or Trophies. Opened from the "Words" card on Level select.
extends ScreenBase  # Shared background, margins and column.

const RIGHT_SECONDS := 1.0  # How long a right answer shows before the next question.
const WRONG_SECONDS := 1.8  # A wrong answer shows longer, so the learner can read the right one.
const BUTTON_SIZE := Vector2(900, 150)  # Wide answer buttons, so whole words fit (D-036).

var _run: WordsRun  # This play's questions and right answers.
var _count_label: Label  # "Question 1 of 5".
var _example: MathText  # The division on the card, for example "10 ÷ 2 = 5"; hidden when there is none.
var _question: Label  # The question, for example "What do we call the 5?".
var _answers: VBoxContainer  # Holds the answer buttons of the question showing now.
var _buttons: Array[Button] = []  # The answer buttons showing now.
var _waiting := false  # true while a result shows, so extra taps are ignored.
var _play_box: VBoxContainer  # Everything shown while playing; hidden at the end.
var _end_box: VBoxContainer  # The end of the play: how many were right, the tick, and the buttons.


# Builds the screen and shows the first question. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("play_%d" % Game.episode)  # Episode 1's play music (D-020).
	_run = WordsRun.new(Game.difficulty)  # A new play of this Difficulty's 5 questions, shuffled.
	add_header("Words", "Episode %d · %s" % [Game.episode, Difficulty.name_of(Game.difficulty)])  # Back button and title.
	_play_box = VBoxContainer.new()  # The playing part.
	_play_box.size_flags_vertical = Control.SIZE_EXPAND_FILL  # It takes the rest of the screen.
	_play_box.add_theme_constant_override("separation", 30)  # Space between its parts.
	column.add_child(_play_box)  # Under the header.
	_count_label = UiKit.label("", 44, Palette.WHITE, 12)  # "Question 1 of 5".
	_play_box.add_child(_count_label)  # At the top.
	_play_box.add_child(_build_card())  # The white question card.
	_answers = VBoxContainer.new()  # The answer buttons, one under the other.
	_answers.add_theme_constant_override("separation", 26)  # Space between buttons.
	_answers.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	_play_box.add_child(_answers)  # Under the card.
	_play_box.add_child(UiKit.label("Tap the right answer!", 42, Palette.WHITE, 10))  # Hint line, like the Play screen.
	_end_box = VBoxContainer.new()  # The end part, filled when the play ends.
	_end_box.size_flags_vertical = Control.SIZE_EXPAND_FILL  # Same room as the playing part.
	_end_box.add_theme_constant_override("separation", 34)  # Space between its parts.
	_end_box.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	_end_box.visible = false  # Hidden until the end.
	column.add_child(_end_box)  # Under the header too.
	_show_question()  # Start with the first question.


# Builds the white card that shows the division (when the question has one) and the question.
func _build_card() -> PanelContainer:
	var card := PanelContainer.new()  # The card.
	card.add_theme_stylebox_override("panel", UiKit.box(Palette.WHITE, 70))  # Rounded and outlined, like the Play screen card.
	card.custom_minimum_size = Vector2(900, 420)  # Room for a division and two lines of question.
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	var lines := VBoxContainer.new()  # Division above question.
	lines.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	lines.add_theme_constant_override("separation", 16)  # A little space between them.
	_example = MathText.new(130, Palette.INK, true)  # Big division, like the Play screen (with the vinculum when it is on, D-037).
	lines.add_child(_example)  # Add it.
	_question = UiKit.label("", 60, Palette.BLUE)  # The question in blue.
	_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # Wrap long questions onto two lines.
	_question.custom_minimum_size = Vector2(820, 0)  # Wrap inside the card.
	lines.add_child(_question)  # Add it.
	card.add_child(lines)  # Put the lines on the card.
	return card  # Hand back the card.


# Shows the question at the run's current place, with fresh answer buttons in a shuffled order.
func _show_question() -> void:
	var question := _run.current()  # The question to show.
	_count_label.text = "Question %d of %d" % [_run.index + 1, _run.questions.size()]  # "Question 1 of 5".
	_example.visible = question.example != ""  # Show the division only when the question has one.
	_example.set_text(question.example)  # For example "10 ÷ 2 = 5".
	_question.text = question.text  # The question.
	for old in _buttons:  # Each old button ...
		old.queue_free()  # ... goes.
	_buttons.clear()  # Forget them.
	var choices := WordsQuestions.shuffled_choices(question)  # The choices, mixed up.
	for i in range(choices.size()):  # Each choice ...
		var button := UiKit.button(choices[i], Palette.YELLOW, BUTTON_SIZE, 56)  # ... is a wide yellow button,
		button.pressed.connect(_on_answer.bind(button))  # ... that answers when tapped,
		_answers.add_child(button)  # ... shown under the card,
		UiKit.pop_in(button, 0.06 * i)  # ... popping in one after another.
		_buttons.append(button)  # Keep it.
	_waiting = false  # Wait for a tap.


# Runs when an answer button is tapped: right turns green; wrong turns red and the right one green.
func _on_answer(button: Button) -> void:
	if _waiting:  # A result is already showing ...
		return  # ... so ignore this tap.
	_waiting = true  # Only the first tap counts.
	var result := _run.submit(button.text)  # The rules decide (WordsRun).
	for each in _buttons:  # Every button ...
		each.disabled = true  # ... stops taking taps; the ones not involved turn grey.
		if each.text == result.answer:  # The right one ...
			_colour(each, Palette.GREEN)  # ... turns green.
	if result.correct:  # Right ...
		Audio.play_sfx("correct")  # ... happy sound,
		UiKit.pop_in(button)  # ... and a little bounce.
	else:  # Wrong ...
		_colour(button, Palette.RED)  # ... the tapped one turns red,
		UiKit.shake(button)  # ... and shakes,
		Audio.play_sfx("wrong")  # ... with the buzz sound,
		Game.vibrate()  # ... and a phone buzz if switched on.
	var wait := get_tree().create_timer(RIGHT_SECONDS if result.correct else WRONG_SECONDS)  # Let the learner see it.
	wait.timeout.connect(_on_result_shown)  # Then move on.


# Gives a switched-off button one colour, so it keeps that colour instead of the grey "locked" look.
func _colour(button: Button, colour: Color) -> void:
	button.add_theme_stylebox_override("disabled", UiKit.box(colour))  # The colour while it can no longer be tapped.
	button.add_theme_color_override("font_disabled_color", Palette.INK)  # Dark words, easy to read on the colour.


# Runs when a result has shown long enough: the next question, or the end after the 5th.
func _on_result_shown() -> void:
	if not is_inside_tree():  # The learner already left with Back ...
		return  # ... so nothing to do.
	if _run.is_finished():  # That was the last question ...
		_finish()  # ... so end the play.
	else:  # More questions ...
		_show_question()  # ... show the next one.


# Ends the play: keeps a pass (4 or 5 right) and shows how many were right with Play again and Levels.
func _finish() -> void:
	var saved := Save.record_words(Game.difficulty, _run.correct_count)  # Keep a pass; nothing else is saved (D-036).
	var passed: bool = saved.passed  # Did the learner pass?
	_play_box.visible = false  # Hide the questions.
	_end_box.visible = true  # Show the end.
	if passed:  # Passed ...
		Audio.play_music("win", "play_%d" % Game.episode)  # ... the win jingle, then the play music again.
	_end_box.add_child(UiKit.label("Words passed!" if passed else "Try again!", 110, Palette.YELLOW if passed else Palette.WHITE, 26))  # Big heading.
	if passed:  # Passed ...
		var tick := UiKit.icon(UiKit.Icon.TICK, 220)  # ... a big tick,
		tick.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ... centred,
		_end_box.add_child(tick)  # ... under the heading,
		UiKit.pop_in(tick, 0.3)  # ... popping in.
	var card := PanelContainer.new()  # A white card with the count.
	card.add_theme_stylebox_override("panel", UiKit.box(Palette.WHITE, 60))  # Rounded and outlined.
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	card.custom_minimum_size = Vector2(840, 0)  # Wide enough that the note never touches the card's edge.
	var lines := VBoxContainer.new()  # The lines on the card.
	lines.add_child(UiKit.label("%d of %d right" % [_run.correct_count, _run.questions.size()], 70, Palette.INK))  # "4 of 5 right".
	var note := "You know the division words!" if passed else "Get %d right to pass." % WordsQuestions.PASS_MARK  # What the count means.
	lines.add_child(UiKit.label(note, 44, Palette.BLUE))  # Show it.
	card.add_child(lines)  # Put the lines on the card.
	_end_box.add_child(card)  # Show the card.
	var again := UiKit.button("Play again", Palette.YELLOW, Vector2(760, 140), 60)  # Replay the Words Level.
	again.pressed.connect(_on_again)  # A new shuffle.
	_end_box.add_child(again)  # Show it.
	var levels := UiKit.button("Levels", Palette.WHITE, Vector2(760, 140), 60)  # Back to Level select.
	levels.pressed.connect(go_back)  # Go there.
	_end_box.add_child(levels)  # Show it.


# Play again: a new play of the same Words Level, with the questions shuffled again.
func _on_again() -> void:
	Game.go_to("words_screen")  # A fresh Words screen.


# Returns true once the end of the play is showing. Used by the tests.
func is_finished() -> bool:
	return _end_box.visible  # The end part is showing.


# Back leaves the Words Level and returns to Level select. A play left early saves nothing.
func go_back() -> void:
	Game.go_to("level_select")  # Level select.


# This screen shows Episode 1's world, like its other Levels (D-020).
func sky_look() -> int:
	return SkyBackground.for_episode(Game.episode)  # The chosen Episode's look.
