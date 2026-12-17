# Tests for the Words screen and the Words card on Level select (D-036).
extends GutTest  # GUT gives this script its assert_* checks.

const SCREEN := "res://scenes/screens/words_screen.tscn"  # The Words screen scene.
const LEVELS := "res://scenes/screens/level_select.tscn"  # The Level select scene.
const EPISODES := "res://scenes/screens/episode_select.tscn"  # The Episode select scene.
const WORDS_SELECT := "res://scenes/screens/words_select.tscn"  # The Words select scene (D-038).
const TEST_PATH := "user://test_words_screen.cfg"  # A save file only these tests use.

var _real_records: Records  # The game's own records and Trophies, put back after each test.
var _real_progress: Progress  # The game's own progress, put back after each test.
var _real_store: SaveStore  # The game's own save file, put back after each test.
var _real_episode := 1  # The game's chosen Episode, put back after each test.
var _real_difficulty := 0  # The game's chosen Difficulty, put back after each test.


# Runs before every test: Episode 1 Easy, nothing played, and saves go to a test file.
func before_each() -> void:
	_real_progress = Save.progress  # Keep the game's progress safe.
	_real_records = Save.records  # Keep the game's records and Trophies safe.
	_real_store = Save._store  # Keep the real save file safe.
	_real_episode = Game.episode  # Keep the chosen Episode.
	_real_difficulty = Game.difficulty  # Keep the chosen Difficulty.
	Save.progress = Progress.new()  # Nothing played.
	Save.records = Records.new()  # No records and no Trophies.
	Save._store = SaveStore.new(TEST_PATH)  # Saves go to the test file.
	Game.episode = Progress.WORDS_EPISODE  # The Division Words Episode.
	Game.difficulty = Difficulty.Kind.EASY  # Easy.


# Runs after every test: puts the game's own data back and removes the test file.
func after_each() -> void:
	Save.progress = _real_progress  # Back to the real progress.
	Save.records = _real_records  # Back to the real records.
	Save._store = _real_store  # Back to the real save file.
	Game.episode = _real_episode  # Back to the chosen Episode.
	Game.difficulty = _real_difficulty  # Back to the chosen Difficulty.
	if FileAccess.file_exists(TEST_PATH):  # The test wrote a file ...
		DirAccess.remove_absolute(TEST_PATH)  # ... so delete it.


# Opens a screen scene and returns it.
func _open(path: String) -> Node:
	var screen: Node = load(path).instantiate()  # A new screen.
	add_child_autofree(screen)  # In the tree (this builds it), freed after the test.
	return screen  # Hand it back.


# Returns every text inside a node, in tree order.
func _texts(node: Node) -> Array[String]:
	var texts: Array[String] = []  # The list to fill.
	for label in node.find_children("*", "Label", true, false):  # Each label ...
		texts.append((label as Label).text)  # ... adds its text.
	return texts  # Hand back the list.


# Answers the question showing now, right or wrong, and moves on without waiting for the timer.
func _answer(screen: Node, right: bool) -> void:
	var answer: String = screen._run.current().answer  # The right answer.
	for button: Button in screen._buttons:  # Look at each button ...
		if (button.text == answer) == right:  # ... the right one, or a wrong one ...
			screen._on_answer(button)  # ... is tapped,
			break  # ... once.
	screen._on_result_shown()  # Skip the wait.


# The first question shows "Question 1 of 5" and 3 answer buttons on Easy.
func test_first_question_has_three_buttons_on_easy() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	assert_has(_texts(screen), "Question 1 of 5")  # The count.
	assert_eq(screen._buttons.size(), 3)  # Three choices on Easy.


# Medium shows 4 answer buttons.
func test_medium_has_four_buttons() -> void:
	Game.difficulty = Difficulty.Kind.MEDIUM  # Medium.
	var screen := _open(SCREEN)  # The Words screen.
	assert_eq(screen._buttons.size(), 4)  # Four choices.


# A wrong tap counts as wrong and only the first tap of a question counts.
func test_only_the_first_tap_counts() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	var answer: String = screen._run.current().answer  # The right answer.
	var wrong: Button = null  # A wrong button.
	var right: Button = null  # The right button.
	for button: Button in screen._buttons:  # Each button ...
		if button.text == answer:  # ... the right one,
			right = button  # ... kept,
		else:  # ... or a wrong one,
			wrong = button  # ... kept.
	screen._on_answer(wrong)  # A wrong tap ...
	screen._on_answer(right)  # ... then a second tap, which is ignored.
	assert_eq(screen._run.correct_count, 0)  # Nothing right.
	assert_eq(screen._run.index, 1)  # Only one answer was taken.


# 5 right answers pass, keep the Words Level as passed with no Stars, and earn Trophies (D-038).
func test_five_right_passes_and_saves() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, true)  # ... all right.
	assert_true(screen.is_finished())  # The end shows.
	assert_has(_texts(screen), "Words passed!")  # Passed.
	assert_has(_texts(screen), "5 of 5 right")  # The count.
	assert_has(_texts(screen), "Trophy earned!")  # The gold banner.
	assert_true(Save.progress.is_words_passed(Difficulty.Kind.EASY))  # Kept as passed.
	assert_true(Save.records.has_trophy("word_starter"))  # Word Starter earned.
	assert_true(Save.records.has_trophy("perfect_words"))  # Perfect Words earned.
	assert_eq(Save.progress.total_stars(), 0)  # No Stars.
	assert_false(screen.is_ready_card_showing())  # Not the last Words Level, so no "Are you ready?".


# Passing the last of the three Words Levels asks "Are you ready?", and "I'm ready!" opens Easy Facts (D-038).
func test_last_words_level_asks_are_you_ready() -> void:
	Save.progress.record_words(Difficulty.Kind.EASY, 4)  # Words Easy passed before.
	Save.progress.record_words(Difficulty.Kind.MEDIUM, 4)  # Words Medium passed before.
	Game.difficulty = Difficulty.Kind.HARD  # Now Words Hard.
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, i < 4)  # ... four right.
	assert_true(Save.progress.is_episode_open(1), "Easy Facts is open now")  # The facts are open.
	screen._show_ready_card()  # Skip the wait before the card.
	assert_true(screen.is_ready_card_showing(), "The card asks")  # The question shows.
	var buttons: Array = screen.find_children("*", "Button", true, false).map(func(n: Node) -> String: return (n as Button).text)  # Every button's text.
	assert_has(buttons, "I'm ready!")  # The go button.
	assert_has(buttons, "Not yet")  # The stay button.
	screen.go_back()  # Back closes the card first ...
	assert_false(screen.is_ready_card_showing(), "Back closes the card")  # ... and stays.


# Returns the text of every button inside a node.
func _button_texts(node: Node) -> Array:
	return node.find_children("*", "Button", true, false).map(func(n: Node) -> String: return (n as Button).text)  # Each button's text.


# Passing Words Easy shows "Next Level", which starts Words Medium (D-038).
func test_pass_shows_next_level() -> void:
	var screen := _open(SCREEN)  # The Words screen, Easy.
	for i in range(5):  # Five questions ...
		_answer(screen, true)  # ... all right.
	assert_has(_button_texts(screen), "Next Level")  # The way on.
	assert_does_not_have(_button_texts(screen), "Next Episode")  # Not the last Words Level.
	screen._on_next_level()  # As if it was tapped.
	assert_eq(Game.difficulty, Difficulty.Kind.MEDIUM)  # Words Medium is next.


# Passing Words Hard shows "Next Episode" in place of "Next Level".
func test_hard_pass_shows_next_episode() -> void:
	Save.progress.record_words(Difficulty.Kind.EASY, 4)  # Words Easy passed before.
	Save.progress.record_words(Difficulty.Kind.MEDIUM, 4)  # Words Medium passed before.
	Game.difficulty = Difficulty.Kind.HARD  # Now Words Hard.
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, true)  # ... all right.
	assert_has(_button_texts(screen), "Next Episode")  # On to Easy Facts.
	assert_does_not_have(_button_texts(screen), "Next Level")  # No next Words Level.


# A play that does not pass shows no next button.
func test_no_next_button_without_a_pass() -> void:
	var screen := _open(SCREEN)  # The Words screen, Easy.
	for i in range(5):  # Five questions ...
		_answer(screen, i < 2)  # ... two right.
	assert_does_not_have(_button_texts(screen), "Next Level")  # Try again first.


# 3 right answers do not pass and keep nothing.
func test_three_right_does_not_pass() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, i < 3)  # ... three right, two wrong.
	assert_has(_texts(screen), "Try again!")  # Not passed.
	assert_has(_texts(screen), "3 of 5 right")  # The count.
	assert_false(Save.progress.is_words_passed(Difficulty.Kind.EASY))  # Not kept.


# Level select has no Words card any more: the Words Levels have their own Episode (D-038).
func test_level_select_has_no_words_card() -> void:
	Game.episode = 1  # Easy Facts.
	var screen := _open(LEVELS)  # Level select.
	assert_does_not_have(_texts(screen), "Words")  # No Words card.


# Episode select shows Division Words first as Episode 1, and the fact Episodes as 2 to 5 (D-038).
func test_episode_select_has_five_episodes() -> void:
	var screen := _open(EPISODES)  # Episode select.
	var texts := _texts(screen)  # Its texts.
	assert_has(texts, "Episode 1 · Division Words")  # The Words Episode first.
	assert_has(texts, "Episode 2 · Easy Facts")  # Easy Facts second.
	assert_has(texts, "Episode 5 · Fact Families")  # Fact Families last.
	assert_lt(texts.find("Episode 1 · Division Words"), texts.find("Episode 2 · Easy Facts"))  # In that order.


# Words select locks Medium and Hard until the Words Level before is passed.
func test_words_select_locks_in_order() -> void:
	var screen := _open(WORDS_SELECT)  # Words select.
	assert_has(_texts(screen), "Words Easy")  # The three cards ...
	assert_has(_texts(screen), "Words Hard")  # ... are there.
	assert_false(Save.progress.is_words_open(Difficulty.Kind.MEDIUM))  # Medium is locked at the start.


# The Words screen has a Pause button instead of Back; it hides the question and shows the
# "Paused" card, and Resume brings the question back (D-040).
func test_pause_and_resume() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	var button: Button = screen.find_child("PauseButton", true, false)  # The Pause button.
	assert_not_null(button, "The header has a Pause button")  # It is there.
	button.pressed.emit()  # Tap it.
	assert_true(screen.is_paused())  # Paused.
	assert_false(screen._play_box.visible)  # The question is hidden.
	assert_eq(screen._pause_card.button_texts(), ["Resume", "Restart", "Levels", "Settings"] as Array[String])  # The four choices.
	screen._pause_card.press("Resume")  # Tap Resume.
	assert_false(screen.is_paused())  # Playing again.
	assert_true(screen._play_box.visible)  # The question is back.


# A pause while a result shows holds the wait, so the next question does not come behind the card.
func test_pause_holds_the_result_wait() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	screen._on_answer(screen._buttons[0])  # Tap an answer; the wait starts.
	screen.pause_level()  # Pause.
	assert_true(screen._wait.paused)  # The wait is held.
	screen.resume_level()  # Resume.
	assert_false(screen._wait.paused)  # The wait goes on.


# Android Back pauses while playing; at the end Back takes the Pause button's place.
func test_back_pauses_and_end_hides_pause() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	screen.back_pressed()  # Android Back.
	assert_true(screen.is_paused())  # Paused, still on the Level.
	screen.resume_level()  # Go on.
	for i in range(5):  # All five questions ...
		_answer(screen, true)  # ... answered right.
	assert_false(screen._pause_button.visible)  # Nothing to pause at the end ...
	assert_eq(screen._pause_button.get_parent().get_child(screen._pause_button.get_index() + 1).get_class(), "Button")  # ... so Back takes its place.
	screen.pause_level()  # A pause now ...
	assert_false(screen.is_paused())  # ... does nothing.
