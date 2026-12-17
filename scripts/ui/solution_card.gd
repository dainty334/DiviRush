# The worked-solution card (D-039): a white card that shows how to solve one item the notebook way.
# With the Vinculum switch on, an item that hides the quotient is drawn as long division with its
# steps under the dividend (− 56, a line, 0) and "8 × 7 = 56" beside it. With the switch off, the
# steps are text lines ("8 × 7 = 56", "56 − 56 = 0"). A missing-number item shows the multiplication
# that finds the hidden number. The Play screen shows it after a miss with a "Next" button;
# How to Play shows it without one, as a picture.
class_name SolutionCard  # Lets other scripts write SolutionCard.new(item, true).
extends PanelContainer  # A card that holds one column.

signal next_pressed  # Sent when "Next" is tapped, so the Play screen moves on.

const DRAWING_SIZE := 80  # Font size of the long-division drawing; it fits the Easy bubble area with the button.
const STEP_SIZE := 58  # Font size of the step lines.

var _next: Button = null  # The "Next" button, when the card has one.


# Runs when the card is made: builds the title, the steps for this item and, if asked, "Next".
func _init(item: DivisionItem, with_next: bool) -> void:
	var style := UiKit.box(Palette.WHITE, 56)  # White, round and outlined, like the item card.
	style.set_content_margin_all(24)  # Room inside.
	add_theme_stylebox_override("panel", style)  # Use this look.
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	var solution := WorkedSolution.for_item(item)  # The steps for this item.
	var lines := VBoxContainer.new()  # Title, steps and button, top to bottom.
	lines.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	lines.add_theme_constant_override("separation", 14)  # A little space between them.
	add_child(lines)  # Put the column on the card.
	lines.add_child(UiKit.label("How to solve it", 46, Palette.PINK))  # The title, in the miss colour.
	lines.add_child(_steps(item, solution))  # The steps.
	if with_next:  # On the Play screen ...
		_next = UiKit.button("Next", Palette.GREEN, Vector2(420, 116), 56)  # ... a green button,
		_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ... centred,
		_next.pressed.connect(func() -> void: next_pressed.emit())  # ... that says the learner is done reading,
		lines.add_child(_next)  # ... under the steps.


# Makes the steps for the item: the notebook drawing beside "8 × 7 = 56", or text lines.
func _steps(item: DivisionItem, solution: Dictionary) -> Control:
	var long_look := bool(Save.settings.get("vinculum", true))  # The Vinculum switch (D-037).
	if solution.kind == WorkedSolution.LONG and long_look:  # Quotient item, vinculum on ...
		var row := HBoxContainer.new()  # ... the drawing and the times-table fact side by side.
		row.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred across.
		row.add_theme_constant_override("separation", 60)  # Clear space between them.
		var drawing := LongDivision.new(PackedStringArray([solution.dividend, solution.divisor, solution.quotient]), DRAWING_SIZE, Palette.INK, Palette.GREEN.darkened(0.2))  # 8)56 with 7 on top, in the right-answer green.
		drawing.show_work(solution.product, solution.rest, Palette.BLUE)  # − 56, a line, and 0 under it.
		row.add_child(drawing)  # On the left.
		var side := _text_column([solution.multiply, solution.result])  # "8 × 7 = 56" and "So 56 ÷ 8 = 7".
		row.add_child(side)  # On the right.
		return row  # Hand back the row.
	var texts: Array = [item.question_text()] if solution.kind == WorkedSolution.CHECK else []  # A missing-number item shows its question first.
	texts.append(solution.multiply)  # The times-table fact.
	if solution.subtract != "":  # A quotient item ...
		texts.append(solution.subtract)  # ... also shows the take-away step.
	texts.append(solution.result)  # The answer.
	return _text_column(texts)  # One step per line.


# Makes a column of step lines. A line with ☐ draws the box, as on the item card.
func _text_column(texts: Array) -> VBoxContainer:
	var column := VBoxContainer.new()  # Lines top to bottom.
	column.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	column.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # Centred beside the drawing.
	column.add_theme_constant_override("separation", 8)  # Close together.
	for i in range(texts.size()):  # Each line ...
		var line := MathText.new(STEP_SIZE, Palette.INK if i == texts.size() - 1 else Palette.BLUE)  # ... blue steps, then the answer in dark ink,
		line.set_text(texts[i])  # ... with its words,
		column.add_child(line)  # ... in the column.
	return column  # Hand it back.


# Taps "Next" for the tests and the screenshot tool, as a learner would.
func press_next() -> void:
	if _next != null:  # The card has the button ...
		_next.pressed.emit()  # ... so tap it.
