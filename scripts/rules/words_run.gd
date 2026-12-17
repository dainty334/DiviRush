# One play of a Words Level (D-036): 5 questions in a shuffled order, no timer and no points.
# It counts the right answers; 4 of 5 right passes. The Words screen shows it; this class only keeps the rules.
class_name WordsRun  # Lets the Words screen and the tests use WordsRun.
extends RefCounted  # A light object that frees itself when no longer used.

var questions: Array = []  # This play's 5 questions, shuffled.
var index := 0  # Which question is showing now, from 0.
var correct_count := 0  # Right answers so far.


# Starts a new play of one Difficulty's Words Level, with its questions in a new order.
func _init(kind: int) -> void:
	questions = WordsQuestions.for_difficulty(kind)  # The 5 questions of this Difficulty.
	questions.shuffle()  # A new order each play.


# Returns the question showing now.
func current() -> Dictionary:
	return questions[index]  # The question at the current place.


# Checks one tapped choice and moves on to the next question.
# Returns { correct, answer } so the screen can turn the right choice green after a wrong tap.
func submit(choice: String) -> Dictionary:
	var answer: String = current().answer  # The right answer of this question.
	var correct := choice == answer  # Was the tap right?
	if correct:  # Right ...
		correct_count += 1  # ... count it.
	index += 1  # Move on to the next question.
	return {"correct": correct, "answer": answer}  # Tell the screen what happened.


# Returns true after the last question has been answered.
func is_finished() -> bool:
	return index >= questions.size()  # Every question answered.


# Returns true when enough answers were right to pass: 4 of 5 (D-036).
func passed() -> bool:
	return correct_count >= WordsQuestions.PASS_MARK  # At least the pass mark.
