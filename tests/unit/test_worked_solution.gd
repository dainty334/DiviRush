# Tests for the worked solution shown after a miss (D-039): the steps for each kind of item, the
# card on the Play screen with its "Next" button, and the "Show solution" switch.
extends GutTest  # GUT gives this script its assert_* checks.

const PLAY_SCREEN := "res://scenes/screens/play_screen.tscn"  # The Play screen scene.

var _real_solution := true  # The game's own "Show solution" switch, put back after each test.


# Runs before every test: remembers the switch and turns it on.
func before_each() -> void:
	_real_solution = Save.settings.get("solution", true)  # Remember the switch.
	Save.settings["solution"] = true  # On, as for a new player.


# Runs after every test: puts the switch back.
func after_each() -> void:
	Save.settings["solution"] = _real_solution  # Back to the player's choice.


# Makes an item with these numbers, hiding the given number.
func _item(dividend: int, divisor: int, quotient: int, hidden: int = DivisionItem.Hidden.QUOTIENT) -> DivisionItem:
	var item := DivisionItem.new()  # A new item ...
	item.dividend = dividend  # ... its dividend,
	item.divisor = divisor  # ... its divisor,
	item.quotient = quotient  # ... its quotient,
	item.hidden = hidden  # ... and which number is hidden.
	return item  # Hand it back.


# Opens a Play screen on Episode 2 (Easy Facts), Easy, Level 1.
func _open_play() -> Node:
	Game.episode = 1  # Easy Facts, saved as 1.
	Game.difficulty = Difficulty.Kind.EASY  # Easy.
	Game.level = 1  # Level 1.
	var screen: Node = load(PLAY_SCREEN).instantiate()  # A new Play screen.
	add_child_autofree(screen)  # In the tree (this builds it), freed after the test.
	return screen  # Hand it back.


# Taps a bubble: the right one, or a wrong one.
func _tap(screen: Node, right: bool) -> void:
	var answer: int = screen._item.correct_answer()  # The right number.
	for bubble: AnswerBubble in screen._bubbles:  # Each bubble ...
		if (bubble.value == answer) == right:  # ... the one wanted ...
			screen._on_bubble_tapped(bubble)  # ... is tapped,
			return  # ... once.


# A quotient item gets both notebook steps: 8 × 7 = 56, then 56 − 56 = 0.
func test_quotient_item_has_both_steps() -> void:
	var solution := WorkedSolution.for_item(_item(56, 8, 7))  # 56 ÷ 8 = ?
	assert_eq(solution.kind, WorkedSolution.LONG)  # Notebook steps.
	assert_eq(solution.multiply, "8 × 7 = 56")  # The times-table step.
	assert_eq(solution.subtract, "56 − 56 = 0")  # The take-away step.
	assert_eq(solution.product, "56")  # Written under the dividend.
	assert_eq(solution.rest, "0")  # Nothing left.
	assert_eq(solution.result, "So 56 ÷ 8 = 7")  # The answer.


# A quotient of 10 is worked in one step too: 7 × 10 = 70.
func test_quotient_ten_is_one_step() -> void:
	var solution := WorkedSolution.for_item(_item(70, 7, 10))  # 70 ÷ 7 = ?
	assert_eq(solution.multiply, "7 × 10 = 70")  # One multiplication.
	assert_eq(solution.subtract, "70 − 70 = 0")  # One take-away.


# A missing-divisor or missing-dividend item gets the multiplication that finds the box (D-013).
func test_missing_number_items_get_the_check() -> void:
	var divisor := WorkedSolution.for_item(_item(56, 8, 7, DivisionItem.Hidden.DIVISOR))  # 56 ÷ ☐ = 7.
	assert_eq(divisor.kind, WorkedSolution.CHECK)  # The check.
	assert_eq(divisor.multiply, "8 × 7 = 56")  # The multiplication.
	assert_eq(divisor.subtract, "")  # No take-away step.
	assert_eq(divisor.result, "So ☐ = 8")  # The box is the divisor.
	var dividend := WorkedSolution.for_item(_item(56, 8, 7, DivisionItem.Hidden.DIVIDEND))  # ☐ ÷ 8 = 7.
	assert_eq(dividend.result, "So ☐ = 56")  # The box is the dividend.


# Every item in every Episode has a worked solution whose product is its dividend.
func test_every_item_works_out() -> void:
	for episode: EpisodeData in Game.episodes:  # Each fact Episode ...
		for level: LevelData in episode.levels:  # ... each Level ...
			for item: DivisionItem in level.items:  # ... each item ...
				var solution := WorkedSolution.for_item(item)  # ... worked out,
				assert_eq(solution.product, str(item.dividend), item.question_text())  # ... multiplies back to the dividend,
				assert_eq(solution.rest, "0", item.question_text())  # ... with nothing left.


# A wrong tap leads to the solution; a right tap does not.
func test_only_a_miss_shows_the_solution() -> void:
	var screen := _open_play()  # The Play screen.
	_tap(screen, true)  # A right tap.
	assert_false(screen.should_show_solution(), "No solution after a right answer")  # Moves straight on.
	screen._wait.stop()  # Skip the feedback wait.
	screen._go_on()  # The next item.
	_tap(screen, false)  # A wrong tap.
	assert_true(screen.should_show_solution(), "A miss shows the solution")  # The solution comes next.


# A time-out counts as a miss, so it shows the solution too.
func test_time_out_shows_the_solution() -> void:
	var screen := _open_play()  # The Play screen.
	screen._on_time_out()  # The timer runs out.
	assert_true(screen.should_show_solution())  # The solution comes next.


# With "Show solution" off, a miss moves straight on, as before.
func test_switch_off_hides_the_solution() -> void:
	Save.settings["solution"] = false  # The switch is off.
	var screen := _open_play()  # The Play screen.
	_tap(screen, false)  # A wrong tap.
	assert_false(screen.should_show_solution())  # No solution.


# The card shows where the bubbles were, with its steps, and "Next" moves on to the next item.
func test_next_moves_on() -> void:
	var screen := _open_play()  # The Play screen.
	_tap(screen, false)  # A wrong tap on item 1.
	screen._wait.stop()  # Skip the feedback wait.
	var time_before: float = screen._run.total_time  # The Level time so far.
	screen._show_solution()  # The card shows.
	assert_true(screen.is_solution_showing())  # It is there.
	var texts: Array = screen._solution.find_children("*", "Label", true, false).map(func(n: Node) -> String: return (n as Label).text)  # Its words.
	assert_has(texts, "How to solve it")  # The title.
	assert_false(screen._bubble_area.visible, "The card takes the bubbles' place")  # No bubbles behind it.
	assert_false(screen._tap_hint.visible, "No bubble hint while the card shows")  # Nothing to tap but Next.
	assert_eq(screen._solution.size_flags_vertical, Control.SIZE_EXPAND_FILL)  # It fills the space under the item card.
	screen._process(30.0)  # 30 seconds of reading ...
	assert_eq(screen._run.total_time, time_before)  # ... are not counted in the Level time.
	screen.press_solution_next()  # Tap "Next".
	assert_false(screen.is_solution_showing())  # The card is gone.
	assert_true(screen._bubble_area.visible and screen._tap_hint.visible, "The bubbles and hint come back")  # Ready for the next item.
	assert_eq(screen._run.index, 1)  # Item 2 shows.
	assert_eq(screen._state, screen.State.ASKING)  # Waiting for a tap again.


# A new player starts with "Show solution" on.
func test_new_player_has_the_switch_on() -> void:
	assert_true(SaveStore.default_settings().solution)  # On at first.


# Pausing while the card shows hides it, and Resume brings back the card, not the bubbles.
func test_pause_keeps_the_card_in_place() -> void:
	var screen := _open_play()  # The Play screen.
	_tap(screen, false)  # A wrong tap on item 1.
	screen._wait.stop()  # Skip the feedback wait.
	screen._show_solution()  # The card shows.
	screen.pause_level()  # Tap Pause.
	assert_false(screen._solution.visible, "The card hides under the Paused card")  # Nothing to read while paused.
	screen.resume_level()  # Tap Resume.
	assert_true(screen._solution.visible, "The card comes back")  # Still reading.
	assert_false(screen._bubble_area.visible, "The bubbles stay hidden")  # The card keeps their place.
