# The worked solution of one division item, shown after a miss (D-039). It is worked the notebook
# way: one multiplication and one subtraction, because every DiviRush fact has a quotient from 1 to
# 10 (D-007). Items that hide the quotient get both steps (56 ÷ 8: 8 × 7 = 56, then 56 − 56 = 0).
# Missing-number items get the multiplication that finds the hidden number (56 ÷ ☐ = 7: 8 × 7 = 56,
# so ☐ = 8). This file only makes the words and numbers; SolutionCard draws them.
class_name WorkedSolution  # Lets other scripts write WorkedSolution.for_item(item).
extends RefCounted  # Only its static function is used.

const LONG := "long"  # The kind for items that hide the quotient: notebook steps under the dividend.
const CHECK := "check"  # The kind for missing-number items: the multiplication that finds the hidden number.


# Returns the worked solution of one item as a dictionary:
#   kind      LONG or CHECK
#   dividend, divisor, quotient, product, rest   the numbers as text, for the notebook drawing
#   multiply  "8 × 7 = 56"
#   subtract  "56 − 56 = 0" (LONG only, else "")
#   result    "So 56 ÷ 8 = 7" or "So ☐ = 8"
# Runs when the Play screen shows the solution after a wrong tap or a time-out.
static func for_item(item: DivisionItem) -> Dictionary:
	var product := item.divisor * item.quotient  # The divisor times the quotient, which is the dividend.
	var solution := {  # The parts every kind has.
		"kind": LONG,  # Notebook steps, unless a number other than the quotient is hidden.
		"dividend": str(item.dividend),  # Under the bar.
		"divisor": str(item.divisor),  # On the left.
		"quotient": str(item.quotient),  # On top.
		"product": str(product),  # Written under the dividend.
		"rest": str(item.dividend - product),  # What is left after taking it away: always 0 here.
		"multiply": "%d × %d = %d" % [item.divisor, item.quotient, product],  # The times-table fact.
		"subtract": "%d − %d = %d" % [item.dividend, product, item.dividend - product],  # The take-away step.
		"result": "So %d ÷ %d = %d" % [item.dividend, item.divisor, item.quotient],  # The answer.
	}  # End of the parts.
	match item.hidden:  # Missing-number items (Episode 5, D-013) get the check instead.
		DivisionItem.Hidden.DIVISOR:  # 56 ÷ ☐ = 7 ...
			solution.kind = CHECK  # ... is found with a multiplication,
			solution.subtract = ""  # ... with no take-away step,
			solution.result = "So ☐ = %d" % item.divisor  # ... and the box is the divisor.
		DivisionItem.Hidden.DIVIDEND:  # ☐ ÷ 8 = 7 ...
			solution.kind = CHECK  # ... is found with a multiplication,
			solution.subtract = ""  # ... with no take-away step,
			solution.result = "So ☐ = %d" % item.dividend  # ... and the box is the dividend.
	return solution  # Hand it back.
