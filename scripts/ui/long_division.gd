# Draws one division the way learners write it on paper, with the vinculum (D-037): the divisor
# on the left, the dividend under a bar, and the quotient on top of the bar. The curved side and
# the bar are drawn as one joined line, like the long division sign in a notebook.
# MathText makes one of these for item cards when the Vinculum switch in Settings is on.
# SolutionCard also adds the notebook steps under the dividend with show_work (D-039).
class_name LongDivision  # Lets other scripts write LongDivision.new(...).
extends Control  # Draws by hand in _draw, so it needs no child nodes.

const BOX_SIGN := "☐"  # The sign that marks the hidden number; drawn as a box, like MathText does.
const CAP := 0.7  # How tall a digit is, as a part of the font size (Fredoka's digits are about 0.7).
const GAP := 0.14  # Space between the parts, as a part of the font size.
const BULGE := 0.2  # How far the curved side bends to the right, as a part of the font size.

var _dividend := ""  # The number under the bar, for example "56", or "☐".
var _divisor := ""  # The number on the left, for example "8", or "☐".
var _quotient := ""  # The number on top, for example "7", or "?"; empty leaves the top empty.
var _size := 40  # Font size of the numbers, in pixels.
var _ink := Palette.INK  # Colour of the divisor, the dividend and the sign.
var _top_colour := Palette.INK  # Colour of the quotient on top (blue while asking, green or pink after).
var _product := ""  # The worked solution's product, written under the dividend with a − sign (D-039); empty shows no steps.
var _rest := ""  # What is left after the take-away, written under a line (always "0" in DiviRush).
var _work_colour := Palette.BLUE  # Colour of the steps, so they stand apart from the question.


# Splits a division sentence into [dividend, divisor, quotient]. Used by MathText before it makes
# a LongDivision. "56 ÷ 8 = ?" gives ["56", "8", "?"]; "56 ÷ 8" gives ["56", "8", ""].
# Returns an empty list when the text is not one division, so MathText can draw it the usual way.
static func parts_of(text: String) -> PackedStringArray:
	var sides := text.split(" = ")  # The division, and the answer after "=" if there is one.
	if sides.size() > 2:  # More than one "=" ...
		return PackedStringArray()  # ... is not one division.
	var numbers := sides[0].split(" ÷ ")  # The dividend and the divisor.
	if numbers.size() != 2:  # Not exactly one ÷ sign ...
		return PackedStringArray()  # ... is not one division.
	var quotient := sides[1] if sides.size() == 2 else ""  # The answer, or nothing.
	return PackedStringArray([numbers[0], numbers[1], quotient])  # Dividend, divisor, quotient.


# Runs when the drawing is made: keeps the numbers, the size and the colours, and works out how
# much room the drawing needs, so containers give it that space.
func _init(parts: PackedStringArray, font_size: int, ink: Color, top_colour: Color) -> void:
	_dividend = parts[0]  # Under the bar.
	_divisor = parts[1]  # On the left.
	_quotient = parts[2]  # On top.
	_size = font_size  # How big the numbers are.
	_ink = ink  # Colour of the numbers and the sign.
	_top_colour = top_colour  # Colour of the quotient.
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go through to what is behind.
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Stay centred in a row.
	size_flags_vertical = Control.SIZE_SHRINK_CENTER  # Stay centred in a column.
	custom_minimum_size = _layout().size  # Ask for exactly the room the drawing needs.


# Adds the notebook steps under the dividend (D-039): the product with a − sign, a line, and what is
# left. For 56 ÷ 8 that is "− 56", a line, and "0". Called by SolutionCard after the drawing is made.
func show_work(product: String, rest: String, colour: Color) -> void:
	_product = product  # The number taken away.
	_rest = rest  # What is left.
	_work_colour = colour  # The colour of the steps.
	custom_minimum_size = _layout().size  # The drawing is taller now, so ask for the new room.
	queue_redraw()  # Draw it again with the steps.


# Works out where every part goes. Returns a dictionary of positions (left x of each number,
# baselines, the sign's corners) and the whole size. Used by _init for the size and by _draw.
func _layout() -> Dictionary:
	var s := float(_size)  # The font size, as a decimal number.
	var line := maxf(3.0, s * 0.07)  # Width of the sign's line: as thick as the font's strokes.
	var q_base := s * (0.1 + CAP)  # Baseline of the quotient: a small margin, then one digit tall.
	var bar_y := q_base + s * 0.2  # The bar sits a little below the quotient.
	var d_base := bar_y + s * (0.22 + CAP)  # Baseline of the dividend: a little below the bar, one digit tall.
	var sign_bottom := d_base + s * 0.12  # The curved side ends just below the dividend.
	var x_sign := _width_of(_divisor) + s * GAP  # The sign starts after the divisor and a gap.
	var x_dividend := x_sign + s * (BULGE + GAP)  # The dividend starts after the curve and a gap.
	var dividend_end := x_dividend + _width_of(_dividend)  # Right edge of the dividend.
	var x_quotient := dividend_end - _width_of(_quotient)  # The quotient lines up with the dividend's right edge, as on paper.
	var bar_end := dividend_end + s * GAP  # The bar reaches a little past the dividend.
	var bottom := sign_bottom  # The lowest point of the drawing, lower when the steps show.
	var p_base := d_base + s * (0.34 + CAP)  # Baseline of the product row, under the dividend (D-039).
	var x_product := dividend_end - _width_of(_product)  # The product lines up with the dividend's right edge.
	var minus_w := _width_of("−")  # How wide the − sign is.
	var x_minus := x_product - minus_w - s * 0.08  # The − sign sits just left of the product.
	var work_line_y := p_base + s * 0.2  # The line under the product.
	var r_base := work_line_y + s * (0.22 + CAP)  # Baseline of what is left, under the line.
	var x_rest := dividend_end - _width_of(_rest)  # What is left lines up with the dividend's right edge too.
	if _product != "":  # The steps show ...
		bottom = r_base + s * 0.12  # ... so the drawing reaches down past what is left.
	return {  # Every position the drawing needs.
		"p_base": p_base,  # Product baseline.
		"x_product": x_product,  # Left of the product.
		"x_minus": x_minus,  # Left of the − sign.
		"work_line_y": work_line_y,  # Height of the line under the product.
		"r_base": r_base,  # Baseline of what is left.
		"x_rest": x_rest,  # Left of what is left.
		"dividend_end": dividend_end,  # Right edge of the dividend.
		"line": line,  # Line width.
		"q_base": q_base,  # Quotient baseline.
		"bar_y": bar_y,  # Bar height.
		"d_base": d_base,  # Dividend and divisor baseline.
		"sign_bottom": sign_bottom,  # Lowest point of the curve.
		"x_sign": x_sign,  # Left of the curve.
		"x_dividend": x_dividend,  # Left of the dividend.
		"x_quotient": x_quotient,  # Left of the quotient.
		"bar_end": bar_end,  # Right end of the bar.
		"size": Vector2(bar_end + line, bottom + line),  # The whole drawing, with room for the line's width.
	}  # End of the positions.


# Returns how wide one number is drawn: a box is as wide as MathText's box, text is measured.
func _width_of(text: String) -> float:
	if text == BOX_SIGN:  # The hidden number ...
		return _size * 0.62  # ... is a box about one digit wide.
	return UiKit.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size).x  # Measure the text in Fredoka.


# Draws the numbers and the joined sign. Godot calls this when the drawing first shows.
func _draw() -> void:
	var at := _layout()  # Where everything goes.
	_draw_number(_divisor, 0.0, at.d_base, _ink)  # The divisor, on the left.
	_draw_number(_dividend, at.x_dividend, at.d_base, _ink)  # The dividend, under the bar.
	_draw_number(_quotient, at.x_quotient, at.q_base, _top_colour)  # The quotient, on top.
	var points := PackedVector2Array()  # The sign as one line: up the curve, then along the bar.
	var top := float(at.bar_y)  # The curve starts at the bar ...
	var bottom := float(at.sign_bottom)  # ... and ends below the dividend.
	var middle := (top + bottom) / 2.0  # The curve bends most at its middle.
	var half := (bottom - top) / 2.0  # Half the curve's height.
	for step in range(17):  # 17 points make a smooth curve.
		var angle := PI / 2.0 - PI * step / 16.0  # From the bottom (90°) round to the top (-90°).
		points.append(Vector2(at.x_sign + _size * BULGE * cos(angle), middle + half * sin(angle)))  # One point on the ")" curve.
	points.append(Vector2(at.bar_end, top))  # Then straight along the bar, joined to the curve's top.
	draw_polyline(points, _ink, at.line, true)  # Draw the whole sign as one smooth line.
	draw_circle(points[0], at.line / 2.0, _ink)  # Round the bottom end of the curve.
	draw_circle(points[points.size() - 1], at.line / 2.0, _ink)  # Round the right end of the bar.
	if _product == "":  # No steps to show ...
		return  # ... so the drawing is done.
	_draw_number("−", at.x_minus, at.p_base, _work_colour)  # The − sign of the take-away step.
	_draw_number(_product, at.x_product, at.p_base, _work_colour)  # The product, under the dividend.
	draw_line(Vector2(at.x_minus, at.work_line_y), Vector2(at.dividend_end, at.work_line_y), _work_colour, at.line, true)  # The line under the product, as in a notebook.
	_draw_number(_rest, at.x_rest, at.r_base, _work_colour)  # What is left, under the line.


# Draws one number with its baseline at y, or a thick rounded box when it is the hidden number.
func _draw_number(text: String, x: float, baseline: float, colour: Color) -> void:
	if text == BOX_SIGN:  # The hidden number ...
		var style := StyleBoxFlat.new()  # ... is an empty box, the same look as MathText's box:
		style.bg_color = Color(0, 0, 0, 0)  # empty inside,
		style.border_color = colour  # outlined in the number's colour,
		style.set_border_width_all(maxi(3, roundi(_size * 0.07)))  # thick like the font's strokes,
		style.set_corner_radius_all(roundi(_size * 0.1))  # softly rounded,
		style.anti_aliasing = true  # with smooth corners,
		style.draw(get_canvas_item(), Rect2(x, baseline - _size * CAP, _size * 0.62, _size * CAP))  # and as tall as a digit, sitting on the baseline.
	elif text != "":  # A number or "?" ...
		draw_string(UiKit.font(), Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, _size, colour)  # ... is written in Fredoka.
