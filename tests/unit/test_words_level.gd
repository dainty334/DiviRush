# Tests for the Words Level of Episode 1 (D-036): its 15 questions, its pass rule, unlocking and saving.
extends GutTest  # GUT gives this script its assert_* checks.

const EASY := Difficulty.Kind.EASY  # Short name for Easy.
const MEDIUM := Difficulty.Kind.MEDIUM  # Short name for Medium.
const HARD := Difficulty.Kind.HARD  # Short name for Hard.
const TEST_SAVE := "user://test_words_save.cfg"  # A save file only these tests use.


# Runs after every test: removes the test save file, so tests do not affect each other.
func after_each() -> void:
	if FileAccess.file_exists(TEST_SAVE):  # The test wrote a file ...
		DirAccess.remove_absolute(TEST_SAVE)  # ... so delete it.


# Each Difficulty has exactly 5 questions (D-036).
func test_five_questions_in_each_difficulty() -> void:
	for kind: int in Difficulty.Kind.values():  # Easy, Medium and Hard ...
		assert_eq(WordsQuestions.for_difficulty(kind).size(), 5)  # ... have 5 questions each.


# Easy questions have 3 choices; Medium and Hard have 4, like the bubbles in the other Levels (D-036).
func test_choice_count_matches_the_difficulty() -> void:
	for kind: int in Difficulty.Kind.values():  # Each Difficulty ...
		for question: Dictionary in WordsQuestions.for_difficulty(kind):  # ... each question ...
			assert_eq(WordsQuestions.choices_of(question).size(), Difficulty.bubble_count(kind))  # ... has 3 or 4 choices.


# Every question has its answer among its choices, and no choice twice.
func test_choices_hold_the_answer_once() -> void:
	for kind: int in Difficulty.Kind.values():  # Each Difficulty ...
		for question: Dictionary in WordsQuestions.for_difficulty(kind):  # ... each question ...
			var choices := WordsQuestions.choices_of(question)  # ... its choices,
			assert_eq(choices.count(question.answer), 1, question.text)  # ... hold the answer once,
			var unique := {}  # ... and every choice is different.
			for choice: String in choices:  # Each choice ...
				unique[choice] = true  # ... is counted once.
			assert_eq(unique.size(), choices.size(), question.text)  # No choice repeats.


# The game leaves remainders out (D-007), so no question or choice talks about them (D-036).
func test_no_remainder_words() -> void:
	for kind: int in Difficulty.Kind.values():  # Each Difficulty ...
		for question: Dictionary in WordsQuestions.for_difficulty(kind):  # ... each question ...
			assert_false(question.text.to_lower().contains("remainder"))  # ... never asks about remainders,
			for choice: String in WordsQuestions.choices_of(question):  # ... and no choice ...
				assert_false(choice.to_lower().contains("remainder"))  # ... is "Remainder".


# The Hard answers are the number itself, taken from the division shown on the card (D-036).
func test_hard_answers_are_numbers_from_the_card() -> void:
	for question: Dictionary in WordsQuestions.for_difficulty(HARD):  # Each Hard question ...
		assert_true(question.answer.is_valid_int(), question.text)  # ... has a number as its answer,
		assert_true(question.example.contains(question.answer), question.text)  # ... which is on the card.


# A shuffled set keeps the same choices, only in another order.
func test_shuffled_choices_keep_the_same_choices() -> void:
	var question: Dictionary = WordsQuestions.for_difficulty(MEDIUM)[0]  # One question.
	var shuffled := WordsQuestions.shuffled_choices(question)  # Its choices, shuffled.
	var plain := WordsQuestions.choices_of(question)  # Its choices in the written order.
	shuffled.sort()  # Sort both ...
	plain.sort()  # ... so the order does not matter.
	assert_eq(shuffled, plain)  # Same choices.


# A Words run has 5 questions and ends after the 5th answer.
func test_run_ends_after_five_answers() -> void:
	var run := WordsRun.new(EASY)  # A new Easy run.
	for i in range(5):  # Five answers ...
		assert_false(run.is_finished())  # ... not over before each,
		run.submit(run.current().answer)  # ... each one right.
	assert_true(run.is_finished())  # Over after the 5th.
	assert_eq(run.correct_count, 5)  # All 5 right.


# 4 of 5 right passes; 3 of 5 does not (D-036).
func test_four_of_five_passes() -> void:
	var run := WordsRun.new(MEDIUM)  # A new Medium run.
	run.submit("wrong")  # One wrong answer ...
	for i in range(4):  # ... then four right ones.
		run.submit(run.current().answer)  # A right answer.
	assert_true(run.passed())  # 4 of 5 passes.
	var weak := WordsRun.new(MEDIUM)  # Another run.
	weak.submit("wrong")  # Two wrong answers ...
	weak.submit("wrong")  # ...
	for i in range(3):  # ... then three right ones.
		weak.submit(weak.current().answer)  # A right answer.
	assert_false(weak.passed())  # 3 of 5 does not pass.


# A wrong answer tells the screen which choice was right, so it can turn green (D-036).
func test_submit_reports_the_right_answer() -> void:
	var run := WordsRun.new(HARD)  # A new Hard run.
	var answer: String = run.current().answer  # The right answer.
	var result := run.submit("wrong")  # A wrong tap.
	assert_false(result.correct)  # It was wrong.
	assert_eq(result.answer, answer)  # The right answer comes back.


# The Words Level is open only in Episode 1, with its Difficulty (D-036).
func test_words_open_only_in_episode_one() -> void:
	var progress := Progress.new()  # Nothing played.
	assert_true(progress.is_words_open(1, EASY))  # Episode 1 Easy: open at the start.
	assert_false(progress.is_words_open(1, MEDIUM))  # Medium is still locked, so its Words Level is too.
	assert_false(progress.is_words_open(2, EASY))  # No Words Level in Episode 2.


# Passing a Words Level gives no Stars and no Level passed, so the totals stay the same (D-036).
func test_words_pass_does_not_change_stars_or_levels() -> void:
	var progress := Progress.new()  # Nothing played.
	progress.mark_words_passed(EASY)  # Pass Easy's Words Level.
	assert_true(progress.is_words_passed(EASY))  # It shows as passed.
	assert_false(progress.is_words_passed(MEDIUM))  # Medium's is not.
	assert_eq(progress.total_stars(), 0)  # No Stars.
	assert_eq(progress.levels_passed(), 0)  # No Level passed.
	assert_false(progress.is_level_open(1, EASY, 2))  # Level 2 still needs Level 1.


# A passed Words Level is kept in the save file and read back.
func test_words_pass_is_saved() -> void:
	var store := SaveStore.new(TEST_SAVE)  # A store for the test file.
	var progress := Progress.new()  # Nothing played ...
	progress.mark_words_passed(HARD)  # ... except Hard's Words Level.
	store.save(progress, SaveStore.default_settings())  # Write it.
	var loaded := Progress.new()  # A fresh Progress ...
	store.load_into(loaded, SaveStore.default_settings())  # ... read from the file.
	assert_true(loaded.is_words_passed(HARD))  # Hard's Words Level is passed.
	assert_false(loaded.is_words_passed(EASY))  # Easy's is not.
	assert_eq(loaded.bests.size(), 0)  # It is not read as a Level's bests.
