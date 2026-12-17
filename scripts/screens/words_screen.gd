# Words screen (D-036, D-038): one Words Level of Episode 1, Division Words: 5 questions on the
# words of division (quotient, dividend, divisor, shared equally, equal groups). There is no timer
# and there are no points: the learner reads the question and taps one wide answer button. A wrong
# tap turns that button red and the right one green, then the next question comes, as in the
# division-fact Levels. At the end the screen shows how many were right; 4 of 5 passes with a tick.
# A pass gives no Stars and is not counted in the Records, but it can earn the Words Trophies. The
# play that passes the last of the three Words Levels asks "Are you ready to solve divisions?".
# Opened from Words select.
extends ScreenBase  # Shared background, margins and column.

const WORDS_WORLD := 1  # The Words screens use Easy Facts' world and music, the first world the learner sees (D-038).
const RIGHT_SECONDS := 1.0  # How long a right answer shows before the next question.
const WRONG_SECONDS := 1.8  # A wrong answer shows longer, so the learner can read the right one.
const BUTTON_SIZE := Vector2(900, 170)  # Wide, tall answer buttons, so whole words fit and are easy to tap (D-036).

var _run: WordsRun  # This play's questions and right answers.
var _count_label: Label  # "Question 1 of 5".
var _example: MathText  # The division on the card, for example "10 ÷ 2 = 5"; hidden when there is none.
var _question: Label  # The question, for example "What do we call the 5?".
var _answers: VBoxContainer  # Holds the answer buttons of the question showing now.
var _buttons: Array[Button] = []  # The answer buttons showing now.
var _waiting := false  # true while a result shows, so extra taps are ignored.
var _play_box: VBoxContainer  # Everything shown while playing; hidden at the end.
var _end_box: VBoxContainer  # The end of the play: how many were right, the tick, and the buttons.
var _ready_card: Control = null  # The "Are you ready?" card, made only by the play that finishes the Words Episode.
var _pause_button: Button  # The Pause button in the Back button's place (D-040); at the end Back takes its place again.
var _pause_card: PauseMenu  # The "Paused" card: Resume, Restart, Levels and Settings (D-040).
var _paused := false  # true while the "Paused" card shows.
var _wait: Timer  # Waits while a result shows; it holds while paused.


# Builds the screen and shows the first question. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("play_%d" % WORDS_WORLD)  # Easy Facts' play music (D-020).
	_run = WordsRun.new(Game.difficulty)  # A new play of this Difficulty's 5 questions, shuffled.
	_pause_button = make_pause_button(pause_level)  # Pause, not Back, while playing (D-040).
	add_header("Words", "Episode %d · %s" % [Progress.shown_number(Progress.WORDS_EPISODE), Difficulty.name_of(Game.difficulty)], _pause_button)  # Pause button and title, for example "Episode 1 · Easy".
	_play_box = VBoxContainer.new()  # The playing part.
	_play_box.size_flags_vertical = Control.SIZE_EXPAND_FILL  # It takes the rest of the screen.
	_play_box.add_theme_constant_override("separation", 0)  # The spacers below set the gaps instead.
	column.add_child(_play_box)  # Under the header.
	_count_label = UiKit.label("", 48, Palette.WHITE, 12)  # "Question 1 of 5".
	_play_box.add_child(_count_label)  # At the top.
	_play_box.add_child(_gap(1.0))  # Room above the card, so the screen is not cramped at the top.
	_play_box.add_child(_build_card())  # The white question card.
	_play_box.add_child(_gap(1.4))  # A wider gap, so the answers sit in the lower half, near the thumb, like the Play screen bubbles.
	_answers = VBoxContainer.new()  # The answer buttons, one under the other.
	_answers.add_theme_constant_override("separation", 40)  # Clear space between buttons.
	_answers.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	_play_box.add_child(_answers)  # Under the card.
	_play_box.add_child(_gap(0.6))  # Room between the answers and the hint.
	_play_box.add_child(UiKit.label("Tap the right answer!", 42, Palette.WHITE, 10))  # Hint line, like the Play screen.
	_play_box.add_child(_gap(0.4))  # A little room under the hint, above the bottom edge.
	_end_box = VBoxContainer.new()  # The end part, filled when the play ends.
	_end_box.size_flags_vertical = Control.SIZE_EXPAND_FILL  # Same room as the playing part.
	_end_box.add_theme_constant_override("separation", 34)  # Space between its parts.
	_end_box.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	_end_box.visible = false  # Hidden until the end.
	column.add_child(_end_box)  # Under the header too.
	_wait = Timer.new()  # The wait while a result shows.
	_wait.one_shot = true  # Runs once each time.
	_wait.timeout.connect(_on_result_shown)  # Then move on.
	add_child(_wait)  # Freed with the screen.
	_build_pause_card()  # The hidden "Paused" card, on top of everything (D-040).
	_show_question()  # Start with the first question.


# Makes an empty space that grows to share the free height of the screen. "share" sets how big a
# part it takes compared with the other gaps, so the parts spread out instead of crowding at the top.
func _gap(share: float) -> Control:
	var gap := Control.new()  # An empty space.
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL  # It grows into the free height ...
	gap.size_flags_stretch_ratio = share  # ... by its share.
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps pass through it.
	return gap  # Hand it back.


# Builds the white card that shows the division (when the question has one) and the question.
func _build_card() -> PanelContainer:
	var card := PanelContainer.new()  # The card.
	card.add_theme_stylebox_override("panel", UiKit.box(Palette.WHITE, 70))  # Rounded and outlined, like the Play screen card.
	card.custom_minimum_size = Vector2(900, 560)  # A tall card with room around a big division and two lines of question.
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	var lines := VBoxContainer.new()  # Division above question.
	lines.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	lines.add_theme_constant_override("separation", 40)  # Clear space between the division and the question.
	_example = MathText.new(150, Palette.INK, true)  # Big division, like the Play screen (with the vinculum when it is on, D-037).
	lines.add_child(_example)  # Add it.
	_question = UiKit.label("", 64, Palette.BLUE)  # The question in blue.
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
	_wait.start(RIGHT_SECONDS if result.correct else WRONG_SECONDS)  # Let the learner see it, then move on.


# Gives a switched-off button one colour, so it keeps that colour instead of the grey "locked" look.
func _colour(button: Button, colour: Color) -> void:
	button.add_theme_stylebox_override("disabled", UiKit.box(colour))  # The colour while it can no longer be tapped.
	button.add_theme_color_override("font_disabled_color", Palette.INK)  # Dark words, easy to read on the colour.


# Runs when a result has shown long enough: the next question, or the end after the 5th.
func _on_result_shown() -> void:
	if not is_inside_tree():  # The learner already left with Back ...
		return  # ... so nothing to do.
	_wait.stop()  # The wait is over (the tests may call this early).
	if _run.is_finished():  # That was the last question ...
		_finish()  # ... so end the play.
	else:  # More questions ...
		_show_question()  # ... show the next one.


# Ends the play: keeps the result, and shows how many were right, any new Trophy, Next Level or
# Next Episode after a pass, Play again and Words. The play that finishes the Words Episode also asks "Are you ready?" (D-038).
func _finish() -> void:
	var saved := Save.record_words(Game.difficulty, _run.correct_count)  # Keep the best and give any Trophies (D-038).
	var passed: bool = saved.passed  # Did the learner pass?
	_play_box.visible = false  # Hide the questions.
	_end_box.visible = true  # Show the end.
	_pause_button.visible = false  # Nothing left to pause ...
	var back := make_back_button()  # ... so Back takes its place, to Words select,
	_pause_button.add_sibling(back)  # ... in the same corner,
	UiKit.pop_in(back)  # ... popping in.
	if passed:  # Passed ...
		Audio.play_music("win", "play_%d" % WORDS_WORLD)  # ... the win jingle, then the play music again.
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
	var trophies: Array = saved.new_trophies  # Trophies this play earned, if any.
	if not trophies.is_empty():  # At least one ...
		var banner := make_trophy_banner(trophies)  # ... gets the gold banner,
		_end_box.add_child(banner)  # ... under the count,
		get_tree().create_timer(0.6).timeout.connect(show_trophy_banner.bind(banner))  # ... popping in a moment later.
	var next := _next_button(passed)  # "Next Level" or "Next Episode", when the next one is open.
	if next != null:  # There is a next step ...
		_end_box.add_child(next)  # ... shown first, like "Next Level" on the Level end screen.
	var again := UiKit.button("Play again", Palette.YELLOW, Vector2(760, 140), 60)  # Replay the Words Level.
	again.pressed.connect(_on_again)  # A new shuffle.
	_end_box.add_child(again)  # Show it.
	var words := UiKit.button("Words", Palette.WHITE, Vector2(760, 140), 60)  # Back to Words select.
	words.pressed.connect(go_back)  # Go there.
	_end_box.add_child(words)  # Show it.
	if saved.all_done:  # This play finished the Words Episode ...
		get_tree().create_timer(1.6).timeout.connect(_show_ready_card)  # ... so ask "Are you ready?" after the cheer.


# Makes the green button that goes on after a pass (D-038), or returns null when there is none.
# After Words Easy or Words Medium it is "Next Level", which starts the next Words Level. After
# Words Hard it is "Next Episode", which opens Episode 2, Easy Facts. It shows only after a pass
# and only when the next one is open, so it never leads to a locked screen.
func _next_button(passed: bool) -> Button:
	if not passed:  # Not passed ...
		return null  # ... so the learner should try again first.
	if Game.difficulty < Difficulty.Kind.HARD:  # Words Easy or Words Medium ...
		if not Save.progress.is_words_open(Game.difficulty + 1):  # ... and the next Words Level is still locked ...
			return null  # ... no button.
		var next_level := UiKit.button("Next Level", Palette.GREEN, Vector2(760, 140), 60)  # The next Words Level.
		next_level.pressed.connect(_on_next_level)  # Start it.
		return next_level  # Hand it back.
	if not Save.progress.is_episode_open(1):  # Words Hard, but Easy Facts is not open yet ...
		return null  # ... no button.
	var next_episode := UiKit.button("Next Episode", Palette.GREEN, Vector2(760, 140), 60)  # Easy Facts.
	next_episode.pressed.connect(_on_ready)  # The same place as "I'm ready!".
	return next_episode  # Hand it back.


# "Next Level": starts the next Words Level, for example Words Medium after Words Easy.
func _on_next_level() -> void:
	Game.difficulty += 1  # The next Difficulty (Easy, then Medium, then Hard).
	Game.go_to("words_screen")  # A fresh Words screen.


# Shows the "Are you ready?" card (D-038): the learner knows all the division words, so the
# adventure goes on to the facts. "I'm ready!" opens Episode 2, Easy Facts; "Not yet" closes the card.
func _show_ready_card() -> void:
	if not is_inside_tree() or _ready_card != null:  # The learner already left, or the card is up ...
		return  # ... so nothing to do.
	var note := UiKit.label("You know all the division words!\nAre you ready to solve divisions?", 52, Palette.BLUE)  # The question.
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # Wrap inside the card.
	note.custom_minimum_size = Vector2(760, 0)  # As wide as the buttons.
	var go := UiKit.button("I'm ready!", Palette.GREEN, Vector2(760, 150))  # The big happy choice.
	go.pressed.connect(_on_ready)  # Go to the facts.
	var later := UiKit.button("Not yet", Palette.WHITE, Vector2(760, 130), 56)  # Stay with the words.
	later.pressed.connect(_hide_ready_card)  # Close the card.
	_ready_card = make_card("Great job!", [note, go, later], 96)  # One card with the question and both choices.
	add_child(_ready_card)  # Added last, so it draws on top of the screen.
	_ready_card.visible = true  # Show it.
	UiKit.pop_in(_ready_card.get_child(1).get_child(0))  # Bounce the white card in.
	Audio.play_sfx("star", 1.2)  # A bright ring.


# "I'm ready!": goes to Episode 2, Easy Facts, which this play has just opened.
func _on_ready() -> void:
	Game.episode = 1  # Easy Facts, saved as Episode 1 and shown as Episode 2 (D-038).
	Game.go_to("difficulty_select")  # Its Easy, Medium and Hard.


# "Not yet": closes the card and stays on the end of the play.
func _hide_ready_card() -> void:
	if _ready_card != null:  # The card is up ...
		_ready_card.visible = false  # ... hide it.


# Returns true while the "Are you ready?" card shows. Used by the tests and the screenshot tool.
func is_ready_card_showing() -> bool:
	return _ready_card != null and _ready_card.visible  # Made and showing.


# Play again: a new play of the same Words Level, with the questions shuffled again.
func _on_again() -> void:
	Game.go_to("words_screen")  # A fresh Words screen.


# Returns true once the end of the play is showing. Used by the tests.
func is_finished() -> bool:
	return _end_box.visible  # The end part is showing.


# Builds the "Paused" card (PauseMenu): Resume, Restart, Levels and Settings with icons (D-040).
func _build_pause_card() -> void:
	_pause_card = PauseMenu.new()  # The hidden card.
	_pause_card.resume_pressed.connect(resume_level)  # Back to the question.
	_pause_card.restart_pressed.connect(_on_again)  # The same Words Level again, newly shuffled.
	_pause_card.levels_pressed.connect(go_back)  # Back to Words select.
	_pause_card.settings_changed.connect(_on_settings_changed)  # A switch changed on the card.
	add_child(_pause_card)  # Added last, so it draws on top of the screen.


# Pauses the Words Level: holds the result wait, hides the question and shows the "Paused" card.
# Runs when the Pause button or Android Back is tapped, or when the app leaves the screen.
func pause_level() -> void:
	if _paused or is_finished():  # Already paused, or the play is over ...
		return  # ... nothing to do.
	_paused = true  # Paused.
	_wait.paused = true  # Hold the wait while a result shows.
	_play_box.visible = false  # Hide the question and answers.
	_pause_card.open()  # Show the card.


# Goes on with the Words Level from where it stopped. Runs when "Resume" is tapped.
func resume_level() -> void:
	if not _paused:  # Not paused ...
		return  # ... nothing to do.
	_paused = false  # Playing again.
	_wait.paused = false  # The wait goes on.
	_play_box.visible = true  # Show the question again.
	_pause_card.close()  # Hide the card.


# Returns true while the Words Level is paused. Used by the tests.
func is_paused() -> bool:
	return _paused  # The pause flag.


# Runs when a switch is changed on the Paused card: a new Vinculum choice redraws the division (D-037).
func _on_settings_changed(key: String, _on: bool) -> void:
	if key == "vinculum" and not _run.is_finished():  # The division look changed, and a question is still showing ...
		_example.set_text(_run.current().example)  # ... so draw it again the new way.


# Runs when Godot or Android sends the screen a notice. Leaving the app pauses the Words Level.
# ScreenBase's own _notification still runs too, so the Android Back button keeps working.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:  # The app left the screen ...
		pause_level()  # ... so pause.


# Android Back (or Escape): closes the "Are you ready?" card, works the "Paused" card, pauses while
# playing (D-040), and goes to Words select once the play is over.
func back_pressed() -> void:
	if is_ready_card_showing():  # The ready card is up ...
		_hide_ready_card()  # ... close it.
	elif _paused:  # The "Paused" card shows ...
		_pause_card.back()  # ... let the card handle it.
	elif not is_finished():  # Still playing ...
		pause_level()  # ... pause.
	else:  # The play is over ...
		go_back()  # ... back to Words select.


# Back leaves the Words Level and returns to Words select. A play left early saves nothing.
# Back while the "Are you ready?" card shows only closes the card.
func go_back() -> void:
	if is_ready_card_showing():  # The card is up ...
		_hide_ready_card()  # ... close it first.
		return  # Stay here.
	Game.go_to("words_select")  # Words select.


# This screen shows Easy Facts' world, the first world the learner sees (D-020, D-038).
func sky_look() -> int:
	return SkyBackground.for_episode(WORDS_WORLD)  # Easy Facts' look.
