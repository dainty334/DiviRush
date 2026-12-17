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


# Inside the Words Episode, Easy is open at the start, Medium after Words Easy, and Hard after
# Words Medium (D-038).
func test_words_levels_open_in_order() -> void:
	var progress := Progress.new()  # Nothing played.
	assert_true(progress.is_words_open(EASY))  # Easy: open at the start.
	assert_false(progress.is_words_open(MEDIUM))  # Medium: locked.
	assert_false(progress.is_words_open(HARD))  # Hard: locked.
	progress.record_words(EASY, 4)  # Pass Words Easy.
	assert_true(progress.is_words_open(MEDIUM))  # Medium opens.
	assert_false(progress.is_words_open(HARD))  # Hard still waits.
	progress.record_words(MEDIUM, 5)  # Pass Words Medium.
	assert_true(progress.is_words_open(HARD))  # Hard opens.


# Easy Facts (saved as Episode 1, shown as Episode 2) opens only after all three Words Levels (D-038).
func test_easy_facts_waits_for_all_words() -> void:
	var progress := Progress.new()  # Nothing played.
	assert_false(progress.is_episode_open(1))  # Easy Facts is locked at the start.
	progress.record_words(EASY, 5)  # Words Easy passed ...
	progress.record_words(MEDIUM, 4)  # ... and Words Medium ...
	assert_false(progress.is_episode_open(1))  # ... are not enough.
	progress.record_words(HARD, 3)  # Hard with 3 right does not pass ...
	assert_false(progress.is_episode_open(1))  # ... so it is still locked.
	progress.record_words(HARD, 4)  # Hard passed.
	assert_true(progress.all_words_passed())  # All three passed.
	assert_true(progress.is_episode_open(1))  # Easy Facts opens.
	assert_true(progress.is_level_open(1, EASY, 1))  # Its Level 1 is open.


# A save from before the Words Episode that already played Easy Facts keeps it open (D-038).
func test_old_save_keeps_easy_facts_open() -> void:
	var progress := Progress.new()  # No Words played ...
	progress.record(1, EASY, 1, 0, 50, 90.0)  # ... but Easy Facts Level 1 was played once.
	assert_true(progress.is_episode_open(1))  # Easy Facts stays open.


# The shown Episode number is one more than the saved number (D-038).
func test_shown_numbers() -> void:
	assert_eq(Progress.shown_number(Progress.WORDS_EPISODE), 1)  # Division Words is Episode 1.
	assert_eq(Progress.shown_number(1), 2)  # Easy Facts is Episode 2.
	assert_eq(Progress.shown_number(4), 5)  # Fact Families is Episode 5.


# Passing a Words Level gives no Stars and no Level passed, so the totals stay the same (D-038).
func test_words_pass_does_not_change_stars_or_levels() -> void:
	var progress := Progress.new()  # Nothing played.
	progress.record_words(EASY, 5)  # Pass Easy's Words Level.
	assert_true(progress.is_words_passed(EASY))  # It shows as passed.
	assert_false(progress.is_words_passed(MEDIUM))  # Medium's is not.
	assert_eq(progress.words_passed_count(), 1)  # One of three.
	assert_eq(progress.total_stars(), 0)  # No Stars.
	assert_eq(progress.levels_passed(), 0)  # No Level passed.


# Only a better result replaces the best number right.
func test_words_best_keeps_the_most_right() -> void:
	var progress := Progress.new()  # Nothing played.
	progress.record_words(EASY, 5)  # 5 right ...
	progress.record_words(EASY, 2)  # ... then 2 right.
	assert_eq(progress.words_best_of(EASY), 5)  # The 5 is kept.


# The best number right is kept in the save file and read back.
func test_words_best_is_saved() -> void:
	var store := SaveStore.new(TEST_SAVE)  # A store for the test file.
	var progress := Progress.new()  # Nothing played ...
	progress.record_words(HARD, 5)  # ... except Hard's Words Level, 5 right.
	store.save(progress, SaveStore.default_settings())  # Write it.
	var loaded := Progress.new()  # A fresh Progress ...
	store.load_into(loaded, SaveStore.default_settings())  # ... read from the file.
	assert_eq(loaded.words_best_of(HARD), 5)  # Hard's best came back.
	assert_false(loaded.is_words_passed(EASY))  # Easy's is not passed.
	assert_eq(loaded.bests.size(), 0)  # It is not read as a Level's bests.


# A version 5 save kept only "passed"; it loads as 4 right, so the pass is kept.
func test_version_five_pass_loads_as_four() -> void:
	var config := ConfigFile.new()  # An old save file ...
	config.set_value("words", "medium", true)  # ... with Medium's Words Level marked passed.
	config.save(TEST_SAVE)  # Write it.
	var loaded := Progress.new()  # A fresh Progress ...
	SaveStore.new(TEST_SAVE).load_into(loaded, SaveStore.default_settings())  # ... read from the file.
	assert_eq(loaded.words_best_of(MEDIUM), 4)  # A pass counts as 4 right.
	assert_true(loaded.is_words_passed(MEDIUM))  # Still passed.


# The three Words Trophies follow their goals (D-038).
func test_words_trophies() -> void:
	var progress := Progress.new()  # Nothing played.
	var records := Records.new()  # No records.
	assert_true(Trophies.award(progress, records, "2026-12-17").is_empty())  # No Trophy yet.
	progress.record_words(EASY, 4)  # Words Easy passed with 4 right.
	assert_eq(Trophies.award(progress, records, "2026-12-17"), ["word_starter"] as Array[String])  # Word Starter only.
	progress.record_words(MEDIUM, 5)  # Words Medium with 5 right.
	assert_eq(Trophies.award(progress, records, "2026-12-17"), ["perfect_words"] as Array[String])  # Perfect Words.
	assert_eq(Trophies.progress_text("word_expert", progress, records), "2 of 3 Words Levels passed")  # Two of three.
	progress.record_words(HARD, 4)  # Words Hard passed.
	assert_eq(Trophies.award(progress, records, "2026-12-17"), ["word_expert"] as Array[String])  # Word Expert.
