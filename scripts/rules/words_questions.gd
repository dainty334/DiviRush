# The questions of the Words Level in Episode 1 (D-036): 5 for each Difficulty, about the words of
# division (quotient, dividend, divisor, shared equally, equal groups). Written in plain words for
# Grade 4 learners. Easy has 3 choices and Medium and Hard have 4, like the bubbles in the other Levels.
# Questions on remainders and word problems are left out, because the game leaves them out (D-007).
class_name WordsQuestions  # Lets the Words screen, the Words run and the tests use WordsQuestions.
extends RefCounted  # Only static data and helpers; never made as an object.

const PASS_MARK := 4  # 4 of 5 right passes a Words Level (D-036).

# Each question: "text" is what is asked, "example" is the division shown on the card ("" for none),
# "answer" is the right choice and "wrong" holds the wrong choices.
const EASY := [  # Easy: 3 choices, with a division on the card for the first three (E1 to E5).
	{"text": "What do we call the 5?", "example": "10 ÷ 2 = 5", "answer": "Quotient", "wrong": ["Dividend", "Divisor"]},  # E1.
	{"text": "What do we call the 10?", "example": "10 ÷ 2 = 5", "answer": "Dividend", "wrong": ["Quotient", "Divisor"]},  # E2.
	{"text": "What do we call the 2?", "example": "10 ÷ 2 = 5", "answer": "Divisor", "wrong": ["Dividend", "Quotient"]},  # E3.
	{"text": "\"Shared equally\" means everyone gets ...", "example": "", "answer": "the same amount", "wrong": ["a different amount", "nothing"]},  # E4.
	{"text": "Equal groups have ...", "example": "", "answer": "the same number of things", "wrong": ["different numbers of things", "no things"]},  # E5.
]  # End of the Easy questions.
const MEDIUM := [  # Medium: 4 word choices, with no division on the card (M1 to M5).
	{"text": "What do we call the answer in a division?", "example": "", "answer": "Quotient", "wrong": ["Dividend", "Divisor", "Product"]},  # M1.
	{"text": "What do we call the number that is divided?", "example": "", "answer": "Dividend", "wrong": ["Quotient", "Divisor", "Product"]},  # M2.
	{"text": "What do we call the number we divide by?", "example": "", "answer": "Divisor", "wrong": ["Dividend", "Quotient", "Sum"]},  # M3.
	{"text": "What does \"divided equally\" mean?", "example": "", "answer": "split into equal parts", "wrong": ["split into different parts", "added together", "multiplied"]},  # M4.
	{"text": "Which sign means divide?", "example": "", "answer": "÷", "wrong": ["×", "+", "-"]},  # M5.
]  # End of the Medium questions.
const HARD := [  # Hard: 4 number choices; the learner finds the number in the division on the card (H1 to H5).
	{"text": "Which number is the divisor?", "example": "20 ÷ 5 = 4", "answer": "5", "wrong": ["20", "4", "1"]},  # H1.
	{"text": "Which number is the dividend?", "example": "18 ÷ 2 = 9", "answer": "18", "wrong": ["2", "9", "16"]},  # H2.
	{"text": "Which number is the quotient?", "example": "30 ÷ 10 = 3", "answer": "3", "wrong": ["30", "10", "13"]},  # H3.
	{"text": "Which number is the divisor?", "example": "50 ÷ 10 = 5", "answer": "10", "wrong": ["50", "5", "1"]},  # H4.
	{"text": "Which number is the quotient?", "example": "40 ÷ 5 = 8", "answer": "8", "wrong": ["40", "5", "45"]},  # H5.
]  # End of the Hard questions.


# Returns the 5 questions of one Difficulty, in the written order. Used by the Words run and the tests.
static func for_difficulty(kind: int) -> Array:
	match kind:  # Each Difficulty has its own list.
		Difficulty.Kind.MEDIUM:  # Medium ...
			return MEDIUM.duplicate(true)  # ... a copy, so nobody changes the list by mistake.
		Difficulty.Kind.HARD:  # Hard ...
			return HARD.duplicate(true)  # ... a copy.
	return EASY.duplicate(true)  # Easy, and any other value, gets the Easy list.


# Returns a question's choices in the written order: the answer first, then the wrong ones.
static func choices_of(question: Dictionary) -> Array[String]:
	var choices: Array[String] = [question.answer]  # The right answer first ...
	for wrong: String in question.wrong:  # ... then each wrong one.
		choices.append(wrong)  # Add it.
	return choices  # Hand back the list.


# Returns a question's choices in a shuffled order, so the answer is not always in the same place.
static func shuffled_choices(question: Dictionary) -> Array[String]:
	var choices := choices_of(question)  # All the choices.
	choices.shuffle()  # Mix them up.
	return choices  # Hand back the mixed list.
