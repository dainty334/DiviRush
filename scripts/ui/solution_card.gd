# The worked-solution card (D-039): a white card that shows how to solve one item the notebook way.
# With the Vinculum switch on, an item that hides the quotient is drawn as long division with its
# steps under the dividend (− 56, a line, 0) and "8 × 7 = 56" beside it. With the switch off, the
# steps are text lines ("8 × 7 = 56", "56 − 56 = 0"). A missing-number item shows the multiplication
# that finds the hidden number. The Play screen shows it after a miss with a "Next" button;
# How to Play shows it without one, as a picture.
class_name SolutionCard  # Lets other scripts write SolutionCard.new(item, true).
extends PanelContainer  # A card that holds one column.

signal next_pressed  # Sent when "Next" is tapped, so the Play screen moves on.

const DRAWING_SIZE := 100  # Font size of the long-division drawing on the Play screen, big enough to read at arm's length and still fit with "Next".
const STEP_SIZE := 62  # Font size of the step lines under the drawing on the Play screen.
const TEXT_ONLY_SIZE := 88  # Font size of the step lines when there is no drawing, so they fill the card.
const TITLE_SIZE := 60  # Font size of the "How to solve it" title on the Play screen.
const CARD_WIDTH := 860  # As wide as the item card above it, so the two cards line up.
const PICTURE_SCALE := 0.68  # How big the card is in How to Play, where it is a small picture, compared with the Play screen.
const STRIP := Color("#E8EEFF")  # Pale blue behind the times-table lines, so they read as one block.

var _next: Button = null  # The "Next" button, when the card has one.
var _scale := 1.0  # 1 on the Play screen; smaller in How to Play.
var _margin := 28  # Room inside the card on each side, in pixels.


# Runs when the card is made: builds the title, the steps for this item and, if asked, "Next".
# The Play screen's card (with "Next") is full size; the How to Play picture (without) is smaller.
func _init(item: DivisionItem, with_next: bool) -> void:
	_scale = 1.0 if with_next else PICTURE_SCALE  # Full size in play, smaller as a lesson picture.
	_margin = maxi(_px(28), 24)  # Room inside, never less than 24 so the thick outline never touches the steps.
	var style := UiKit.box(Palette.WHITE, _px(60))  # White, round and outlined, like the item card; the corners shrink with the card.
	style.set_content_margin_all(_margin)  # Room inside.
	add_theme_stylebox_override("panel", style)  # Use this look.
	custom_minimum_size.x = _px(CARD_WIDTH)  # As wide as the item card, so the edges line up.
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	var solution := WorkedSolution.for_item(item)  # The steps for this item.
	var lines := VBoxContainer.new()  # Title, steps and button, top to bottom.
	lines.add_theme_constant_override("separation", _px(16))  # Space between the parts.
	add_child(lines)  # Put the column on the card.
	lines.add_child(UiKit.label("How to solve it", _px(TITLE_SIZE), Palette.PINK))  # The title, in the miss colour.
	var middle := CenterContainer.new()  # Holds the steps in the middle of the card.
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL  # It takes the spare height, so the title stays at the top and "Next" at the bottom.
	middle.add_child(_steps(item, solution))  # The steps.
	lines.add_child(middle)  # Between the title and "Next".
	if with_next:  # On the Play screen ...
		_next = UiKit.button("Next", Palette.GREEN, Vector2(520, 124), 60)  # ... a big green button,
		_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ... centred,
		_next.pressed.connect(func() -> void: next_pressed.emit())  # ... that says the learner is done reading,
		lines.add_child(_next)  # ... under the steps.


# Returns a Play-screen size made smaller for the How to Play picture. Used for every size on the card.
func _px(play_size: float) -> int:
	return roundi(play_size * _scale)  # Full size in play, smaller in How to Play.


# Makes the steps for the item: the notebook drawing with the times-table lines under it, or only
# the lines. They are stacked, not side by side, so every part can be big and stay centred.
func _steps(item: DivisionItem, solution: Dictionary) -> Control:
	var long_look := bool(Save.settings.get("vinculum", true))  # The Vinculum switch (D-037).
	if solution.kind == WorkedSolution.LONG and long_look:  # Quotient item, vinculum on ...
		var stack := VBoxContainer.new()  # ... the drawing on top, the lines under it.
		stack.add_theme_constant_override("separation", _px(16))  # Space between them.
		var drawing := LongDivision.new(PackedStringArray([solution.dividend, solution.divisor, solution.quotient]), _px(DRAWING_SIZE), Palette.INK, Palette.GREEN.darkened(0.2))  # 8)56 with 7 on top, in the right-answer green.
		drawing.show_work(solution.product, solution.rest, Palette.BLUE)  # − 56, a line, and 0 under it.
		stack.add_child(drawing)  # On top, centred.
		stack.add_child(_strip([solution.multiply, solution.result], STEP_SIZE))  # "8 × 7 = 56" and "So 56 ÷ 8 = 7" under it.
		return stack  # Hand back the stack.
	var texts: Array = [item.question_text()] if solution.kind == WorkedSolution.CHECK else []  # A missing-number item shows its question first.
	texts.append(solution.multiply)  # The times-table fact.
	if solution.subtract != "":  # A quotient item ...
		texts.append(solution.subtract)  # ... also shows the take-away step.
	texts.append(solution.result)  # The answer.
	return _strip(texts, TEXT_ONLY_SIZE)  # One step per line, bigger, since there is no drawing.


# Makes the step lines at font_size on a pale blue strip as wide as the card's inside, one centred line each.
# A line with ☐ draws the box, as on the item card. The last line, the answer, is in dark ink.
func _strip(texts: Array, font_size: int) -> PanelContainer:
	var strip := PanelContainer.new()  # The pale blue strip.
	var look := StyleBoxFlat.new()  # Its look:
	look.bg_color = STRIP  # pale blue,
	look.set_corner_radius_all(_px(32))  # round corners,
	look.set_content_margin_all(_px(14))  # room inside,
	look.anti_aliasing = true  # smooth edges.
	strip.add_theme_stylebox_override("panel", look)  # Use this look.
	strip.custom_minimum_size.x = _px(CARD_WIDTH) - 2 * _margin  # As wide as the inside of the card, so its edges line up with the card's.
	var column := VBoxContainer.new()  # Lines top to bottom.
	column.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	column.add_theme_constant_override("separation", _px(10))  # Close together.
	strip.add_child(column)  # The lines go on the strip.
	for i in range(texts.size()):  # Each line ...
		var line := MathText.new(_px(font_size), Palette.INK if i == texts.size() - 1 else Palette.BLUE)  # ... blue steps, then the answer in dark ink,
		line.set_text(texts[i])  # ... with its words,
		column.add_child(line)  # ... in the column.
	return strip  # Hand it back.


# Taps "Next" for the tests and the screenshot tool, as a learner would.
func press_next() -> void:
	if _next != null:  # The card has the button ...
		_next.pressed.emit()  # ... so tap it.
