# Tests for the Words screen and the Words card on Level select (D-036).
extends GutTest  # GUT gives this script its assert_* checks.

const SCREEN := "res://scenes/screens/words_screen.tscn"  # The Words screen scene.
const LEVELS := "res://scenes/screens/level_select.tscn"  # The Level select scene.
const TEST_PATH := "user://test_words_screen.cfg"  # A save file only these tests use.

var _real_progress: Progress  # The game's own progress, put back after each test.
var _real_store: SaveStore  # The game's own save file, put back after each test.
var _real_episode := 1  # The game's chosen Episode, put back after each test.
var _real_difficulty := 0  # The game's chosen Difficulty, put back after each test.


# Runs before every test: Episode 1 Easy, nothing played, and saves go to a test file.
func before_each() -> void:
	_real_progress = Save.progress  # Keep the game's progress safe.
	_real_store = Save._store  # Keep the real save file safe.
	_real_episode = Game.episode  # Keep the chosen Episode.
	_real_difficulty = Game.difficulty  # Keep the chosen Difficulty.
	Save.progress = Progress.new()  # Nothing played.
	Save._store = SaveStore.new(TEST_PATH)  # Saves go to the test file.
	Game.episode = 1  # Episode 1.
	Game.difficulty = Difficulty.Kind.EASY  # Easy.


# Runs after every test: puts the game's own data back and removes the test file.
func after_each() -> void:
	Save.progress = _real_progress  # Back to the real progress.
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


# 5 right answers pass and keep the Words Level as passed, with no Stars (D-036).
func test_five_right_passes_and_saves() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, true)  # ... all right.
	assert_true(screen.is_finished())  # The end shows.
	assert_has(_texts(screen), "Words passed!")  # Passed.
	assert_has(_texts(screen), "5 of 5 right")  # The count.
	assert_true(Save.progress.is_words_passed(Difficulty.Kind.EASY))  # Kept as passed.
	assert_eq(Save.progress.total_stars(), 0)  # No Stars.


# 3 right answers do not pass and keep nothing.
func test_three_right_does_not_pass() -> void:
	var screen := _open(SCREEN)  # The Words screen.
	for i in range(5):  # Five questions ...
		_answer(screen, i < 3)  # ... three right, two wrong.
	assert_has(_texts(screen), "Try again!")  # Not passed.
	assert_has(_texts(screen), "3 of 5 right")  # The count.
	assert_false(Save.progress.is_words_passed(Difficulty.Kind.EASY))  # Not kept.


# Episode 1's Level select shows the Words card first, before Level 1.
func test_level_select_shows_words_card_in_episode_one() -> void:
	var screen := _open(LEVELS)  # Level select.
	var texts := _texts(screen)  # Its texts.
	assert_has(texts, "Words")  # The Words card.
	assert_lt(texts.find("Words"), texts.find("1"))  # Before Level 1.


# Other Episodes have no Words card.
func test_no_words_card_in_episode_two() -> void:
	Game.episode = 2  # Episode 2.
	var screen := _open(LEVELS)  # Level select.
	assert_does_not_have(_texts(screen), "Words")  # No Words card.
