# Draws all DiviRush art in the flat cartoon style (D-009) and saves it twice:
#   assets/art/<name>_<W>x<H>_<N>f.svg      the editable source drawing (all frames side by side)
#   assets/sprites/<name>_<W>x<H>_<N>f.png  the same drawing as a PNG sprite sheet on a fixed grid
# The PNG sheets can be edited in Piskel or Clip Studio Paint EX: each frame is W x H pixels,
# frames go left to right, and the game cuts them by the size in the file name.
# Run from the project folder with:
#   godot --headless --script res://tools/build_art.gd
extends SceneTree  # A SceneTree script runs on its own, without opening a scene.

const INK := "#1B1B3A"  # Dark outline colour.
const YELLOW := "#FFD166"  # Sunny yellow.
const PINK := "#EF476F"  # Bright pink.
const GREEN := "#06D6A0"  # Correct-answer green.
const RED := "#D62839"  # Deeper red for a wrong answer.
const WHITE := "#FFFFFF"  # Card white.
const SKY := "#4CC9F0"  # Light sky blue.
const BLUE := "#4361EE"  # Deep sky blue.
const GREY := "#B8C0D9"  # Locked / empty grey-blue.
const NAVY := "#2B3A78"  # Navy blue school skirt and shorts (D-026).
const SHOE := "#2A2A33"  # Black school shoes (D-026).
const PENCIL_WOOD := "#F6D7A7"  # Light wood at the pencil's tip (D-030).
const ORANGE := "#FFA94D"  # Warm orange for the Medium Ready rosette (D-031).
const SILVER := "#C9D1E6"  # Silver for the Medium Master rosette (D-031).
const PALE_SKY := "#E3F6FF"  # Pale blue glass for the jar and the magnifier (D-031).
const TROPHY_RINGS := {  # Each Trophy group's ring colour and the pale colour inside the ring (D-031).
	"progress": [YELLOW, "#FFF4D6"],  # Gold ring for progress.
	"accuracy": [BLUE, "#E4E9FF"],  # Blue ring for accuracy.
	"practice": [GREEN, "#D9F7EE"],  # Green ring for practice.
}  # End of the list.
const DIGITS := {  # Each digit as one stroke, in a box 0.6 wide and 1 tall, for numbers on the Trophy pictures.
	"0": "M0.3 0 C0.66 0 0.66 1 0.3 1 C-0.06 1 -0.06 0 0.3 0 Z",  # An oval.
	"1": "M0.1 0.22 L0.34 0 V1",  # A flag and a stem.
	"2": "M0.04 0.24 C0.08 -0.06 0.58 -0.06 0.56 0.27 C0.54 0.5 0.12 0.68 0.02 1 H0.6",  # A hook and a base.
	"3": "M0.04 0.1 C0.25 -0.06 0.58 0 0.55 0.25 C0.53 0.42 0.38 0.47 0.22 0.47 C0.42 0.47 0.6 0.55 0.58 0.75 C0.55 1.04 0.16 1.04 0.02 0.9",  # Two bumps.
	"4": "M0.44 1 V0 L0.02 0.66 H0.6",  # A stem, a slant and a bar.
	"5": "M0.56 0 H0.1 L0.06 0.43 C0.3 0.32 0.6 0.4 0.59 0.68 C0.58 1.02 0.16 1.04 0.02 0.9",  # A top bar and a belly.
}  # End of the list.
const ART_DIR := "res://assets/art/"  # Where the SVG sources go.
const SPRITE_DIR := "res://assets/sprites/"  # Where the PNG sheets go.


# Runs once when the tool starts: draws every sheet, then quits.
func _init() -> void:
	_save_sheet("bubble_yellow", 320, 320, _bubble_frames(YELLOW))  # Answer bubble, yellow.
	_save_sheet("bubble_green", 320, 320, _bubble_frames(GREEN))  # Answer bubble, green (also "correct").
	_save_sheet("bubble_pink", 320, 320, _bubble_frames(PINK))  # Answer bubble, pink.
	_save_sheet("bubble_red", 320, 320, _bubble_frames(RED))  # Answer bubble after a wrong tap.
	_save_sheet("sparkle", 160, 160, _sparkle_frames())  # Sparkle burst for a correct answer.
	_save_sheet("star", 200, 200, _star_frames())  # Level end Star filling up.
	_save_sheet("icons", 96, 96, _icon_frames())  # Small icons: back, Stars, clock, lock, music, sound, vibration, and the Main menu icons.
	_save_sheet("logo", 512, 512, [_logo_frame()])  # Title-screen logo bubble.
	_save_sheet("mascot_ana", 450, 780, _mascot_parts(true))  # Ana from head to toe, in ten parts (D-026 to D-028).
	_save_sheet("mascot_migo", 450, 780, _mascot_parts(false))  # Migo from head to toe, in ten parts (D-026 to D-028).
	_save_sheet("mascot_wave", SpriteSheet.MASCOT_WAVE_SIZE.x, SpriteSheet.MASCOT_WAVE_SIZE.y, _mascot_wave_frames())  # Both students use the same open hand and bent arm.
	_save_sheet("trophies", 200, 200, _trophy_frames())  # A picture for each of the 29 Trophies, in Trophies.ALL order (D-031, D-038).
	_save_icon_svg()  # The app icon (icon.svg in the project folder).
	quit()  # Close the tool when done.


# Puts frames side by side in one SVG, saves it, then rasterizes it to a PNG sheet.
func _save_sheet(name: String, w: int, h: int, frames: Array) -> void:
	var file_stem := "%s_%dx%d_%df" % [name, w, h, frames.size()]  # Example: bubble_yellow_320x320_6f.
	var body := ""  # The drawing of all frames.
	for i in range(frames.size()):  # Each frame ...
		body += "<g transform=\"translate(%d 0)\">%s</g>\n" % [i * w, frames[i]]  # ... moves right by one frame width.
	var svg := _svg(w * frames.size(), h, body)  # Wrap the frames in an SVG document.
	_write_text(ART_DIR + file_stem + ".svg", svg)  # Save the editable source.
	var image := Image.new()  # An empty picture.
	var error := image.load_svg_from_string(svg, 1.0)  # Let Godot draw the SVG at full size.
	if error != OK:  # Drawing failed ...
		push_error("SVG could not be drawn: " + file_stem)  # ... so say which one.
		return  # Stop for this sheet.
	image.save_png(SPRITE_DIR + file_stem + ".png")  # Save the PNG sprite sheet.
	print("saved ", file_stem)  # Report it.


# Wraps drawing commands in an SVG document of the given size.
func _svg(w: int, h: int, body: String) -> String:
	var head := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%d\" height=\"%d\" viewBox=\"0 0 %d %d\">\n" % [w, h, w, h]  # Document start.
	return head + body + "</svg>\n"  # Document start, drawing, document end.


# Writes text to a file inside the project.
func _write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)  # Open the file for writing.
	if file == null:  # It could not be opened ...
		push_error("Could not write " + path)  # ... so say so.
		return  # Stop here.
	file.store_string(text)  # Write the text.


# Six bubble frames: 0 = resting bubble, 1-5 = the bubble popping into droplets.
func _bubble_frames(fill: String) -> Array:
	var c := 160.0  # Centre of the 320 x 320 frame.
	var shine := _bubble_shine(c, 145.0)  # White shine marks on the top left.
	var frames := []  # The finished frames.
	frames.append(_circle(c, c, 145.0, fill, 10.0) + shine)  # 0: resting bubble.
	frames.append(_ellipse(c, c + 4.0, 152.0, 140.0, fill, 10.0) + shine)  # 1: squashed, about to pop.
	frames.append(_circle(c, c, 154.0, fill, 8.0, 0.9) + shine)  # 2: stretched thin.
	frames.append(_broken_ring(c, 150.0, fill))  # 3: skin breaks into pieces.
	frames.append(_droplets(c, 125.0, 16.0, fill, 1.0))  # 4: droplets fly out.
	frames.append(_droplets(c, 150.0, 9.0, fill, 0.5))  # 5: droplets fade away.
	return frames  # Hand back all six.


# White shine marks that make a circle look like a shiny bubble, as in the style sample.
func _bubble_shine(c: float, r: float) -> String:
	var arc := "<path d=\"M%.0f %.0f A%.0f %.0f 0 0 1 %.0f %.0f\" fill=\"none\" stroke=\"%s\" stroke-width=\"20\" stroke-linecap=\"round\" opacity=\"0.8\"/>" % [c - r * 0.55, c - r * 0.45, r * 0.75, r * 0.75, c + r * 0.05, c - r * 0.8, WHITE]  # Curved highlight.
	var dot := "<circle cx=\"%.0f\" cy=\"%.0f\" r=\"11\" fill=\"%s\" opacity=\"0.8\"/>" % [c + r * 0.4, c - r * 0.66, WHITE]  # Small round highlight.
	return arc + dot  # Both marks together.


# A circle with a thick dark outline.
func _circle(cx: float, cy: float, r: float, fill: String, stroke_w: float, opacity: float = 1.0) -> String:
	return "<circle cx=\"%.1f\" cy=\"%.1f\" r=\"%.1f\" fill=\"%s\" stroke=\"%s\" stroke-width=\"%.1f\" opacity=\"%.2f\"/>" % [cx, cy, r, fill, INK, stroke_w, opacity]  # One SVG circle.


# An oval with a thick dark outline.
func _ellipse(cx: float, cy: float, rx: float, ry: float, fill: String, stroke_w: float) -> String:
	return "<ellipse cx=\"%.1f\" cy=\"%.1f\" rx=\"%.1f\" ry=\"%.1f\" fill=\"%s\" stroke=\"%s\" stroke-width=\"%.1f\"/>" % [cx, cy, rx, ry, fill, INK, stroke_w]  # One SVG oval.


# The bubble skin breaking: a faint inside and a dashed outline.
func _broken_ring(c: float, r: float, fill: String) -> String:
	var inside := "<circle cx=\"%.0f\" cy=\"%.0f\" r=\"%.0f\" fill=\"%s\" opacity=\"0.35\"/>" % [c, c, r, fill]  # Faint inside.
	var ring := "<circle cx=\"%.0f\" cy=\"%.0f\" r=\"%.0f\" fill=\"none\" stroke=\"%s\" stroke-width=\"12\" stroke-dasharray=\"60 40\" stroke-linecap=\"round\"/>" % [c, c, r, fill]  # Broken coloured skin.
	var ink := "<circle cx=\"%.0f\" cy=\"%.0f\" r=\"%.0f\" fill=\"none\" stroke=\"%s\" stroke-width=\"6\" stroke-dasharray=\"60 40\" stroke-linecap=\"round\"/>" % [c, c, r + 9.0, INK]  # Broken dark outline.
	return inside + ring + ink  # All three layers.


# Eight droplets on a ring around the centre.
func _droplets(c: float, ring_r: float, drop_r: float, fill: String, opacity: float) -> String:
	var out := ""  # The drawing.
	for i in range(8):  # Eight droplets ...
		var angle := TAU * i / 8.0 + 0.2  # ... spread evenly around the circle.
		var x := c + cos(angle) * ring_r  # Droplet position across.
		var y := c + sin(angle) * ring_r  # Droplet position down.
		out += "<circle cx=\"%.1f\" cy=\"%.1f\" r=\"%.1f\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" opacity=\"%.2f\"/>" % [x, y, drop_r, fill, INK, opacity]  # One droplet.
	return out  # All droplets.


# Six sparkle frames: four-point stars that grow, turn, then fade.
func _sparkle_frames() -> Array:
	var sizes := [20.0, 45.0, 70.0, 62.0, 45.0, 25.0]  # Star size in each frame.
	var fades := [1.0, 1.0, 1.0, 0.85, 0.6, 0.3]  # How solid each frame is.
	var frames := []  # The finished frames.
	for i in range(6):  # Each frame.
		var big := _four_point_star(80.0, 80.0, sizes[i], YELLOW, fades[i], i * 8.0)  # Main sparkle.
		var small := _four_point_star(130.0, 40.0, sizes[i] * 0.35, WHITE, fades[i], -i * 10.0)  # Small helper sparkle.
		var dot := "<circle cx=\"35\" cy=\"125\" r=\"%.1f\" fill=\"%s\" opacity=\"%.2f\"/>" % [4.0 + i * 1.5, WHITE, fades[i]]  # Twinkle dot.
		frames.append(big + small + dot)  # Add the frame.
	return frames  # Hand back all six.


# A four-point sparkle star with a dark outline, turned by `spin` degrees.
func _four_point_star(cx: float, cy: float, r: float, fill: String, opacity: float, spin: float) -> String:
	var points := ""  # The corner list.
	for i in range(8):  # Eight corners: 4 long points and 4 short dips.
		var angle := deg_to_rad(spin) + TAU * i / 8.0 - PI / 2.0  # Angle of this corner.
		var radius := r if i % 2 == 0 else r * 0.3  # Long point or short dip.
		points += "%.1f,%.1f " % [cx + cos(angle) * radius, cy + sin(angle) * radius]  # Add the corner.
	return "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\" opacity=\"%.2f\"/>" % [points, fill, INK, opacity]  # The star shape.


# The corner list of a five-point star centred at (cx, cy).
func _star_points(cx: float, cy: float, outer: float) -> String:
	var points := ""  # The corner list.
	for i in range(10):  # Ten corners: 5 points and 5 dips.
		var angle := TAU * i / 10.0 - PI / 2.0  # Start at the top point.
		var radius := outer if i % 2 == 0 else outer * 0.48  # Point or dip.
		points += "%.1f,%.1f " % [cx + cos(angle) * radius, cy + sin(angle) * radius]  # Add the corner.
	return points  # Hand back the list.


# Six Star frames: 0 = empty, 1-4 = gold filling from the middle, 5 = full and shining.
func _star_frames() -> Array:
	var empty := "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"10\" stroke-linejoin=\"round\" opacity=\"0.9\"/>" % [_star_points(100, 106, 88), GREY, INK]  # Empty grey Star.
	var frames := [empty]  # Frame 0 is the empty Star.
	for scale in [0.3, 0.55, 0.8, 1.0]:  # Frames 1-4: the gold grows ...
		var gold := "<polygon points=\"%s\" fill=\"%s\" stroke-linejoin=\"round\"/>" % [_star_points(100, 106, 80 * scale), YELLOW]  # ... from the middle.
		var outline := "<polygon points=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"10\" stroke-linejoin=\"round\"/>" % [_star_points(100, 106, 88), INK]  # Outline on top.
		frames.append(empty + gold + outline)  # Add the frame.
	var full := "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"10\" stroke-linejoin=\"round\"/>" % [_star_points(100, 106, 88), YELLOW, INK]  # Full gold Star.
	var shine := "<path d=\"M70 80 L86 62\" stroke=\"%s\" stroke-width=\"12\" stroke-linecap=\"round\" opacity=\"0.85\"/>" % WHITE  # Shine stroke.
	frames.append(full + shine)  # Frame 5: full and shining.
	return frames  # Hand back all six.


# Twenty small 96 x 96 icons, in this order (15 tick and 16 flame for the Records tiles, D-032):
# 0 back arrow, 1 gold Star, 2 empty Star, 3 clock, 4 lock, 5 music note, 6 speaker, 7 vibrating phone,
# 8 play arrow, 9 question mark, 10 gear, 11 door (for the Main menu, D-017), 12 Trophy, 13 bar chart (D-022, D-023),
# 14 pencil (D-030), 15 tick, 16 flame, 17 pause, 18 restart, 19 Levels (D-040).
func _icon_frames() -> Array:
	var frames := []  # The finished icons.
	frames.append("<path d=\"M60 20 L30 48 L60 76\" fill=\"none\" stroke=\"%s\" stroke-width=\"14\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK)  # 0: back arrow.
	frames.append("<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\" stroke-linejoin=\"round\"/>" % [_star_points(48, 51, 40), YELLOW, INK])  # 1: gold Star.
	frames.append("<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\" stroke-linejoin=\"round\" opacity=\"0.9\"/>" % [_star_points(48, 51, 40), GREY, INK])  # 2: empty Star.
	var clock := _circle(48, 50, 36, WHITE, 7.0)  # Clock face.
	clock += "<path d=\"M48 50 L48 28 M48 50 L64 58\" stroke=\"%s\" stroke-width=\"7\" stroke-linecap=\"round\"/>" % INK  # Clock hands.
	clock += "<rect x=\"40\" y=\"4\" width=\"16\" height=\"10\" rx=\"4\" fill=\"%s\"/>" % INK  # Clock top button.
	frames.append(clock)  # 3: clock.
	var lock := "<path d=\"M30 44 V32 A18 18 0 0 1 66 32 V44\" fill=\"none\" stroke=\"%s\" stroke-width=\"9\"/>" % INK  # Lock loop.
	lock += "<rect x=\"18\" y=\"42\" width=\"60\" height=\"46\" rx=\"12\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [YELLOW, INK]  # Lock body.
	lock += "<circle cx=\"48\" cy=\"62\" r=\"7\" fill=\"%s\"/>" % INK  # Key hole.
	frames.append(lock)  # 4: lock.
	var note := "<path d=\"M40 70 V18 L74 10 V60\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % INK  # Note stems and bar.
	note += "<ellipse cx=\"30\" cy=\"72\" rx=\"14\" ry=\"11\" fill=\"%s\"/><ellipse cx=\"64\" cy=\"62\" rx=\"14\" ry=\"11\" fill=\"%s\"/>" % [INK, INK]  # Note heads.
	frames.append(note)  # 5: music note.
	var speaker := "<polygon points=\"14,36 32,36 54,18 54,78 32,60 14,60\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # Speaker box.
	speaker += "<path d=\"M64 34 A18 18 0 0 1 64 62 M72 24 A30 30 0 0 1 72 72\" fill=\"none\" stroke=\"%s\" stroke-width=\"7\" stroke-linecap=\"round\"/>" % INK  # Sound waves.
	frames.append(speaker)  # 6: speaker.
	var phone := "<rect x=\"30\" y=\"12\" width=\"36\" height=\"72\" rx=\"9\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [WHITE, INK]  # Phone body.
	phone += "<path d=\"M16 34 L10 42 L16 50 L10 58 M80 34 L86 42 L80 50 L86 58\" fill=\"none\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK  # Shake lines.
	frames.append(phone)  # 7: vibrating phone.
	frames.append_array(_menu_icon_frames())  # 8-11: the Main menu button icons (D-017).
	frames.append_array(_progress_icon_frames())  # 12-13: Trophy and Records icons (D-022, D-023).
	frames.append(_pencil_icon())  # 14: pencil, to change the Nickname (D-030).
	var tick := _circle(48, 48, 40, GREEN, 7.0)  # 15: a green circle ...
	tick += "<path d=\"M28 50 L42 64 L68 34\" fill=\"none\" stroke=\"%s\" stroke-width=\"11\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % WHITE  # ... with a white tick, for right answers (D-032).
	frames.append(tick)  # 15: tick.
	var flame := "<path d=\"M48 8 C64 30 78 42 76 62 C74 80 62 88 48 88 C34 88 22 80 20 62 C18 46 30 36 34 22 C40 34 44 38 48 40 C50 28 50 18 48 8 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [ORANGE, INK]  # 16: an orange flame ...
	flame += "<path d=\"M48 50 C58 60 62 66 60 74 C58 82 52 84 48 84 C44 84 38 82 36 74 C34 66 42 60 48 50 Z\" fill=\"%s\"/>" % YELLOW  # ... with a yellow middle, for the best streak (D-032).
	frames.append(flame)  # 16: flame.
	frames.append_array(_pause_icon_frames())  # 17-19: the Pause button and the Paused card icons (D-040).
	return frames  # Hand back all twenty.


# Three icons for pausing a Level (D-040): 17 pause (two dark bars, like the Back arrow), and, white
# with a dark outline like the Main menu icons, 18 restart (a round arrow), 19 Levels (four small Level cards in a square).
func _pause_icon_frames() -> Array:
	var frames := []  # The finished icons.
	var pause := "<rect x=\"24\" y=\"18\" width=\"17\" height=\"60\" rx=\"6\" fill=\"%s\"/>" % INK  # 17: the left bar ...
	pause += "<rect x=\"55\" y=\"18\" width=\"17\" height=\"60\" rx=\"6\" fill=\"%s\"/>" % INK  # ... and the right bar, solid dark like the Back arrow, so they show on the white button.
	frames.append(pause)  # 17: pause.
	var arc := "M76 52 A28 28 0 1 1 62 27.8"  # Most of a circle, going round from the right side to the top right.
	var restart := "<path d=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"20\" stroke-linecap=\"round\"/>" % [arc, INK]  # 18: a thick dark ring (its outline) ...
	restart += "<path d=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\"/>" % [arc, WHITE]  # ... with a white ring inside it,
	restart += "<polygon points=\"68,13 78,36 54,38\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # ... and the arrow head that turns it round.
	frames.append(restart)  # 18: restart.
	var grid := ""  # 19: Levels.
	for spot: Vector2 in [Vector2(12, 12), Vector2(52, 12), Vector2(12, 52), Vector2(52, 52)]:  # Four small cards in a square ...
		grid += "<rect x=\"%d\" y=\"%d\" width=\"32\" height=\"32\" rx=\"8\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [spot.x, spot.y, WHITE, INK]  # ... each white with a dark outline.
	frames.append(grid)  # 19: Levels.
	return frames  # Hand back all three.


# One 200 x 200 picture for each Trophy (D-031), in Trophies.ALL order: a ring in its group's colour
# (gold progress, blue accuracy, green practice) around its own emblem.
func _trophy_frames() -> Array:
	var frames := []  # The finished pictures.
	for trophy: Dictionary in Trophies.ALL:  # Each Trophy, in screen order ...
		var ring: Array = TROPHY_RINGS[trophy.group]  # ... its ring colours,
		var picture := _circle(100, 100, 90, ring[0], 8.0)  # ... the coloured ring,
		picture += _circle(100, 100, 72, ring[1], 6.0)  # ... the pale middle,
		picture += _trophy_emblem(trophy.id)  # ... and its own emblem.
		frames.append(picture)  # Keep it.
	return frames  # Hand back all 26.


# Returns the emblem drawn inside one Trophy's ring, kept within the middle of the 200 x 200 frame.
func _trophy_emblem(id: String) -> String:
	match id:  # Each Trophy has its own picture.
		"word_starter":  # An open book, for the first Words Level (D-038).
			var book := "<path d=\"M100 64 C84 52 60 52 44 58 V146 C60 140 84 140 100 152 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # The left page ...
			book += "<path d=\"M100 64 C116 52 140 52 156 58 V146 C140 140 116 140 100 152 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # ... the right page,
			for y in [84, 104, 124]:  # ... three lines of words on each page,
				book += "<path d=\"M58 %d H88 M112 %d H142\" stroke=\"%s\" stroke-width=\"5\" stroke-linecap=\"round\"/>" % [y, y, BLUE]  # ... one line on each side,
			book += "<polygon points=\"124,46 140,46 140,80 132,72 124,80\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [PINK, INK]  # ... and a pink bookmark.
			return book  # Open book.
		"word_expert":  # A graduation cap, for all three Words Levels.
			var cap := "<path d=\"M66 104 V132 C66 146 134 146 134 132 V104\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [NAVY, INK]  # The cap's band ...
			cap += "<polygon points=\"100,52 164,84 100,116 36,84\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [NAVY, INK]  # ... the flat top,
			cap += "<path d=\"M100 84 L146 104 V134\" fill=\"none\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % YELLOW  # ... the gold cord,
			cap += _circle(146, 140, 9, YELLOW, 5.0)  # ... its tassel,
			cap += _circle(100, 84, 7, YELLOW, 5.0)  # ... and the button on top.
			return cap  # Graduation cap.
		"perfect_words":  # A speech bubble with a 5, for 5 of 5 in a Words Level.
			var talk := "<path d=\"M58 54 H142 Q156 54 156 68 V118 Q156 132 142 132 H92 L66 154 L72 132 H58 Q44 132 44 118 V68 Q44 54 58 54 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # The bubble ...
			talk += _number("5", 86, 93, 44, BLUE, 10.0)  # ... a big blue 5,
			talk += "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [_star_points(124, 94, 18), YELLOW, INK]  # ... and a gold Star beside it.
			return talk  # Speech bubble.
		"first_star":  # A big gold Star.
			return "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [_star_points(100, 106, 50), YELLOW, INK]  # The Star.
		"perfect_10":  # A gold medal with "10".
			return _medal("10", YELLOW)  # Medal.
		"on_a_roll":  # A rolling ball with a dotted trail.
			var ball := _circle(48, 120, 6, PINK, 0.0) + _circle(64, 116, 8, PINK, 0.0)  # Trail dots, small ...
			ball += _circle(112, 104, 40, PINK, 8.0)  # ... then the ball,
			ball += "<path d=\"M88 92 A28 28 0 0 1 124 76\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\"/>" % WHITE  # ... with a shine.
			ball += "<path d=\"M44 150 H156\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\"/>" % INK  # The ground.
			return ball  # Ball.
		"easy_facts":  # A cup with 2 on a sky-blue base: Easy Facts is shown as Episode 2 (D-038).
			return _cup("2", SKY)  # Cup.
		"middle_facts":  # A cup with 3 on a green base: Middle Facts, Episode 3.
			return _cup("3", GREEN)  # Cup.
		"hard_facts":  # A cup with 4 on an orange base: Hard Facts, Episode 4.
			return _cup("4", ORANGE)  # Cup.
		"fact_families":  # A cup with 5 on a navy base: Fact Families, Episode 5.
			return _cup("5", NAVY)  # Cup.
		"medium_ready":  # An orange rosette.
			return _rosette(ORANGE, YELLOW)  # Rosette.
		"hard_hero":  # A pink shield with a white Star.
			return _shield(PINK, "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [_star_points(100, 102, 24), WHITE, INK])  # Shield.
		"star_collector":  # A glass jar of Stars.
			var jar := "<path d=\"M64 72 H136 V146 Q136 160 122 160 H78 Q64 160 64 146 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [PALE_SKY, INK]  # The jar ...
			jar += "<rect x=\"58\" y=\"48\" width=\"84\" height=\"24\" rx=\"7\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\"/>" % [PINK, INK]  # ... its lid,
			for spot: Vector2 in [Vector2(84, 132), Vector2(116, 136), Vector2(100, 104)]:  # ... and three Stars inside.
				jar += "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [_star_points(spot.x, spot.y, 16), YELLOW, INK]  # One Star.
			return jar  # Jar.
		"practice_pro":  # A blue notebook with rings.
			var book := "<rect x=\"62\" y=\"46\" width=\"80\" height=\"110\" rx=\"10\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\"/>" % [BLUE, INK]  # The cover ...
			book += "<rect x=\"82\" y=\"70\" width=\"44\" height=\"20\" rx=\"5\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\"/>" % [WHITE, INK]  # ... its label,
			for y in [64, 92, 120, 148]:  # ... and four rings down the side.
				book += "<rect x=\"54\" y=\"%d\" width=\"18\" height=\"8\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\"/>" % [y - 8, WHITE, INK]  # One ring.
			return book  # Notebook.
		"division_champion":  # A gold crown with ÷ on it.
			var crown := "<polygon points=\"52,140 52,72 78,102 100,58 122,102 148,72 148,140\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [YELLOW, INK]  # The crown ...
			for tip: Vector2 in [Vector2(52, 72), Vector2(100, 58), Vector2(148, 72)]:  # ... jewels on its points,
				crown += _circle(tip.x, tip.y, 8, PINK, 5.0)  # ... one jewel.
			crown += _circle(100, 104, 6, INK, 0.0) + _circle(100, 130, 6, INK, 0.0)  # ... and the ÷ dots,
			crown += "<path d=\"M84 117 H116\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\"/>" % INK  # ... with its bar.
			return crown  # Crown.
		"easy_explorer":  # A compass.
			var compass := _circle(100, 100, 52, WHITE, 8.0)  # The face ...
			compass += "<polygon points=\"100,56 114,100 86,100\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [PINK, INK]  # ... the pink needle up,
			compass += "<polygon points=\"86,100 114,100 100,144\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [SILVER, INK]  # ... the grey needle down,
			compass += _circle(100, 100, 6, INK, 0.0)  # ... the middle pin,
			compass += "<path d=\"M100 52 V60 M100 140 V148 M52 100 H60 M140 100 H148\" stroke=\"%s\" stroke-width=\"5\" stroke-linecap=\"round\"/>" % INK  # ... and four marks.
			return compass  # Compass.
		"medium_master":  # A silver rosette.
			return _rosette(SILVER, WHITE)  # Rosette.
		"hard_master":  # A gold shield with a chevron.
			return _shield(YELLOW, "<path d=\"M76 92 L100 116 L124 92\" fill=\"none\" stroke=\"%s\" stroke-width=\"10\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK)  # Shield.
		"episode_star":  # A Star with a ring around it.
			var planet := "<ellipse cx=\"100\" cy=\"104\" rx=\"62\" ry=\"20\" fill=\"none\" stroke=\"%s\" stroke-width=\"16\" transform=\"rotate(-18 100 104)\"/>" % INK  # The ring's outline ...
			planet += "<ellipse cx=\"100\" cy=\"104\" rx=\"62\" ry=\"20\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" transform=\"rotate(-18 100 104)\"/>" % SKY  # ... the ring,
			planet += "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [_star_points(100, 102, 40), YELLOW, INK]  # ... and the Star in front.
			return planet  # Star with a ring.
		"perfect_five":  # A sky-blue medal with "5".
			return _medal("5", SKY)  # Medal.
		"perfect_twenty":  # A green medal with "20".
			return _medal("20", GREEN)  # Medal.
		"hard_perfect":  # A diamond.
			var gem := "<polygon points=\"60,84 80,56 120,56 140,84 100,150\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [SKY, INK]  # The diamond ...
			gem += "<path d=\"M60 84 H140 M80 56 L92 84 L100 150 M120 56 L108 84 L100 150\" fill=\"none\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % INK  # ... its cut faces,
			gem += "<path d=\"M86 66 L80 78\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\"/>" % WHITE  # ... and a shine.
			return gem  # Diamond.
		"missing_number":  # A magnifier over an empty box.
			var look := "<rect x=\"50\" y=\"52\" width=\"58\" height=\"58\" rx=\"8\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-dasharray=\"10 7\"/>" % [WHITE, INK]  # The empty box ...
			look += "<path d=\"M134 132 L154 152\" stroke=\"%s\" stroke-width=\"20\" stroke-linecap=\"round\"/>" % INK  # ... the handle's outline,
			look += "<path d=\"M134 132 L154 152\" stroke=\"%s\" stroke-width=\"10\" stroke-linecap=\"round\"/>" % YELLOW  # ... the handle,
			look += "<circle cx=\"114\" cy=\"112\" r=\"30\" fill=\"%s\" fill-opacity=\"0.45\" stroke=\"%s\" stroke-width=\"8\"/>" % [SKY, INK]  # ... and the see-through glass over the box's corner.
			return look  # Magnifier.
		"hundred_right":  # A green tick with "100".
			return _tick("100", GREEN)  # Tick.
		"five_hundred":  # A gold tick with "500".
			return _tick("500", YELLOW)  # Tick.
		"try_again":  # A loop arrow.
			var loop := "<path d=\"M70 104 A34 34 0 1 0 104 70\" fill=\"none\" stroke=\"%s\" stroke-width=\"24\" stroke-linecap=\"round\"/>" % INK  # The loop's outline ...
			loop += "<path d=\"M70 104 A34 34 0 1 0 104 70\" fill=\"none\" stroke=\"%s\" stroke-width=\"12\" stroke-linecap=\"round\"/>" % GREEN  # ... the loop,
			loop += "<polygon points=\"98,46 126,70 98,94\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\" stroke-linejoin=\"round\"/>" % [GREEN, INK]  # ... and its arrow head.
			return loop  # Loop arrow.
		"three_days":  # A calendar with three ticks.
			var calendar := "<rect x=\"54\" y=\"56\" width=\"92\" height=\"92\" rx=\"10\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\"/>" % [WHITE, INK]  # The page ...
			calendar += "<path d=\"M58 82 H142 V66 Q142 60 136 60 H64 Q58 60 58 66 Z\" fill=\"%s\"/>" % PINK  # ... its pink top,
			calendar += "<path d=\"M54 84 H146\" stroke=\"%s\" stroke-width=\"6\"/>" % INK  # ... a line under it,
			calendar += "<rect x=\"74\" y=\"44\" width=\"10\" height=\"24\" rx=\"5\" fill=\"%s\"/><rect x=\"116\" y=\"44\" width=\"10\" height=\"24\" rx=\"5\" fill=\"%s\"/>" % [INK, INK]  # ... two rings,
			for x in [76, 100, 124]:  # ... and three ticked days.
				calendar += "<path d=\"M%d 114 L%d 122 L%d 104\" fill=\"none\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % [x - 9, x - 3, x + 9, GREEN]  # One tick.
			return calendar  # Calendar.
		"super_streak":  # A chain of three links.
			var chain := ""  # The links, drawn left to right.
			for i in range(3):  # Three links ...
				var colour: String = PINK if i == 1 else YELLOW  # ... the middle one pink,
				chain += "<ellipse cx=\"%d\" cy=\"100\" rx=\"26\" ry=\"16\" fill=\"none\" stroke=\"%s\" stroke-width=\"18\"/>" % [64 + i * 36, INK]  # ... an outline,
				chain += "<ellipse cx=\"%d\" cy=\"100\" rx=\"26\" ry=\"16\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\"/>" % [64 + i * 36, colour]  # ... and the link.
			return chain  # Chain.
		"perfect_run":  # A ribbon with five ticks and a Star.
			var ribbon := "<polygon points=\"52,94 38,104 52,114\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [BLUE, INK]  # The left tail ...
			ribbon += "<polygon points=\"148,94 162,104 148,114\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [BLUE, INK]  # ... the right tail,
			ribbon += "<rect x=\"46\" y=\"84\" width=\"108\" height=\"40\" rx=\"8\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [BLUE, INK]  # ... the band,
			for i in range(5):  # ... five ticks on it,
				var x := 62 + i * 19  # ... spread along the band,
				ribbon += "<path d=\"M%d 104 L%d 110 L%d 96\" fill=\"none\" stroke=\"%s\" stroke-width=\"5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % [x - 6, x - 1, x + 7, WHITE]  # ... one tick,
			ribbon += "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [_star_points(100, 62, 20), YELLOW, INK]  # ... and a Star on top.
			return ribbon  # Ribbon.
	return ""  # An unknown Trophy has no emblem.


# A cup with a number on it and a coloured base, for the four Episode Trophies (D-031).
func _cup(number: String, base: String) -> String:
	var cup := "<path d=\"M60 56 A18 18 0 0 0 60 92 M140 56 A18 18 0 0 1 140 92\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\"/>" % INK  # The two handles ...
	cup += "<path d=\"M56 46 H144 V82 A44 44 0 0 1 56 82 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [YELLOW, INK]  # ... the gold cup,
	cup += "<rect x=\"90\" y=\"124\" width=\"20\" height=\"18\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [YELLOW, INK]  # ... its stem,
	cup += "<rect x=\"66\" y=\"140\" width=\"68\" height=\"20\" rx=\"6\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [base, INK]  # ... its coloured base,
	cup += _number(number, 100, 80, 34, INK, 8.0)  # ... and the Episode number.
	return cup  # Hand back the cup.


# A medal on two ribbons with a number on it, for the "10 of 10" Trophies (D-031).
func _medal(number: String, fill: String) -> String:
	var medal := "<polygon points=\"70,36 94,36 108,84 88,88\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [PINK, INK]  # The left ribbon ...
	medal += "<polygon points=\"130,36 106,36 92,84 112,88\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [BLUE, INK]  # ... the right ribbon,
	medal += _circle(100, 118, 40, fill, 8.0)  # ... the medal,
	medal += _number(number, 100, 118, 34, INK, 8.0)  # ... and its number.
	return medal  # Hand back the medal.


# A rosette: ten round petals, a middle with a Star, and two ribbon tails (D-031).
func _rosette(petal: String, middle: String) -> String:
	var rosette := "<polygon points=\"84,110 98,110 92,160 78,148\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [petal, INK]  # The left tail ...
	rosette += "<polygon points=\"116,110 102,110 108,160 122,148\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [petal, INK]  # ... the right tail,
	for i in range(10):  # ... ten petals around the middle,
		var angle := TAU * i / 10.0  # ... spread evenly,
		rosette += _circle(100 + cos(angle) * 30, 88 + sin(angle) * 30, 15, petal, 5.0)  # ... one petal,
	rosette += _circle(100, 88, 28, middle, 6.0)  # ... the middle,
	rosette += "<polygon points=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"5\" stroke-linejoin=\"round\"/>" % [_star_points(100, 90, 16), YELLOW, INK]  # ... with a Star.
	return rosette  # Hand back the rosette.


# A shield in a colour with something drawn on it (D-031).
func _shield(fill: String, inside: String) -> String:
	var shield := "<path d=\"M100 42 L148 58 V100 C148 132 126 152 100 162 C74 152 52 132 52 100 V58 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [fill, INK]  # The shield ...
	return shield + inside  # ... and what is on it.


# A big tick with a number under it, for the right-answer Trophies (D-031).
func _tick(number: String, colour: String) -> String:
	var tick := "<path d=\"M58 82 L86 110 L142 52\" fill=\"none\" stroke=\"%s\" stroke-width=\"28\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK  # The tick's outline ...
	tick += "<path d=\"M58 82 L86 110 L142 52\" fill=\"none\" stroke=\"%s\" stroke-width=\"16\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % colour  # ... the tick,
	tick += _number(number, 100, 142, 30, INK, 8.0)  # ... and the number.
	return tick  # Hand back the tick.


# Draws a number with one stroke per digit (no font needed), centred on (cx, cy), `height` tall.
func _number(text: String, cx: float, cy: float, height: float, colour: String, width: float) -> String:
	var digit_w := height * 0.6  # Each digit's width.
	var gap := height * 0.22  # Space between digits.
	var total := text.length() * digit_w + (text.length() - 1) * gap  # The whole number's width.
	var svg := ""  # The digits.
	for i in range(text.length()):  # Each digit, left to right ...
		var x := cx - total / 2.0 + i * (digit_w + gap)  # ... its left edge,
		svg += "<path d=\"%s\" transform=\"translate(%.1f %.1f) scale(%.1f)\" fill=\"none\" stroke=\"%s\" stroke-width=\"%.3f\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % [DIGITS[text[i]], x, cy - height / 2.0, height, colour, width / height]  # ... drawn to size.
	return svg  # Hand back the digits.


# The pencil icon (D-030), leaning so its tip points down to the left: a yellow body, a pink
# eraser at the top, a light wooden tip and a dark point, all with a dark outline.
func _pencil_icon() -> String:
	var pencil := "<g transform=\"rotate(45 48 48)\">"  # Lean the whole pencil.
	pencil += "<rect x=\"37\" y=\"8\" width=\"22\" height=\"60\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [YELLOW, INK]  # Yellow body.
	pencil += "<rect x=\"37\" y=\"8\" width=\"22\" height=\"14\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [PINK, INK]  # Pink eraser on top.
	pencil += "<polygon points=\"37,68 59,68 48,90\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % [PENCIL_WOOD, INK]  # Wooden tip.
	pencil += "<polygon points=\"44,82 52,82 48,90\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [INK, INK]  # Dark point.
	pencil += "</g>"  # End of the leaning group.
	return pencil  # Hand back the icon.


# Two icons for the progress screens (D-022, D-023): 12 a gold Trophy cup, 13 a bar chart for My Records.
func _progress_icon_frames() -> Array:
	var frames := []  # The finished icons.
	var cup := "<path d=\"M28 20 A12 12 0 0 0 28 46 M68 20 A12 12 0 0 1 68 46\" fill=\"none\" stroke=\"%s\" stroke-width=\"7\" stroke-linecap=\"round\"/>" % INK  # 12: the two handles ...
	cup += "<path d=\"M24 12 H72 V34 A24 24 0 0 1 24 34 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\" stroke-linejoin=\"round\"/>" % [YELLOW, INK]  # ... the gold cup,
	cup += "<rect x=\"42\" y=\"56\" width=\"12\" height=\"14\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [YELLOW, INK]  # ... its stem,
	cup += "<rect x=\"28\" y=\"70\" width=\"40\" height=\"14\" rx=\"5\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [YELLOW, INK]  # ... its base,
	cup += "<path d=\"M36 20 V32\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\" opacity=\"0.85\"/>" % WHITE  # ... and a shine.
	frames.append(cup)  # 12: Trophy.
	var chart := "<rect x=\"14\" y=\"52\" width=\"18\" height=\"30\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [PINK, INK]  # 13: a short bar ...
	chart += "<rect x=\"39\" y=\"34\" width=\"18\" height=\"48\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [YELLOW, INK]  # ... a middle bar,
	chart += "<rect x=\"64\" y=\"14\" width=\"18\" height=\"68\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"6\"/>" % [GREEN, INK]  # ... a tall bar,
	chart += "<path d=\"M8 86 H88\" stroke=\"%s\" stroke-width=\"7\" stroke-linecap=\"round\"/>" % INK  # ... and the ground line.
	frames.append(chart)  # 13: My Records.
	return frames  # Hand back both.


# Four icons for the Main menu buttons (D-017), white with a dark outline so they show on every
# button colour: 8 play arrow, 9 question mark, 10 gear, 11 door with an arrow going out.
func _menu_icon_frames() -> Array:
	var frames := []  # The finished icons.
	frames.append("<polygon points=\"28,14 80,48 28,82\" fill=\"%s\" stroke=\"%s\" stroke-width=\"8\" stroke-linejoin=\"round\"/>" % [WHITE, INK])  # 8: play arrow.
	var help := _circle(48, 48, 40, WHITE, 7.0)  # 9: round white face ...
	help += "<path d=\"M35 36 A13 13 0 0 1 61 36 C61 46 48 46 48 56 V58\" fill=\"none\" stroke=\"%s\" stroke-width=\"9\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK  # ... with the hook of a question mark,
	help += "<circle cx=\"48\" cy=\"72\" r=\"6\" fill=\"%s\"/>" % INK  # ... and its dot.
	frames.append(help)  # 9: question mark.
	var gear := ""  # 10: gear.
	for i in range(8):  # Eight teeth around the middle ...
		var angle := TAU * i / 8.0  # ... spread evenly.
		var tip := Vector2(48, 48) + Vector2(cos(angle), sin(angle)) * 43.0  # Outer end of the tooth.
		gear += "<line x1=\"48\" y1=\"48\" x2=\"%.1f\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"22\"/>" % [tip.x, tip.y, INK]  # Dark tooth (its outline).
	for i in range(8):  # The same eight teeth again ...
		var angle := TAU * i / 8.0  # ... at the same angles,
		var tip := Vector2(48, 48) + Vector2(cos(angle), sin(angle)) * 37.0  # ... a little shorter,
		gear += "<line x1=\"48\" y1=\"48\" x2=\"%.1f\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"8\"/>" % [tip.x, tip.y, WHITE]  # ... and thinner and white, so each tooth has a dark outline.
	gear += _circle(48, 48, 28, WHITE, 7.0)  # Round gear body on top of the teeth.
	gear += _circle(48, 48, 10, WHITE, 7.0)  # Hole in the middle.
	frames.append(gear)  # 10: gear.
	var door := "<rect x=\"10\" y=\"10\" width=\"44\" height=\"76\" rx=\"6\" fill=\"%s\" stroke=\"%s\" stroke-width=\"7\"/>" % [WHITE, INK]  # 11: white door ...
	door += "<circle cx=\"21\" cy=\"50\" r=\"5\" fill=\"%s\"/>" % INK  # ... with a knob,
	door += "<path d=\"M38 48 H84 M72 35 L85 48 L72 61\" fill=\"none\" stroke=\"%s\" stroke-width=\"9\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % INK  # ... and an arrow going out.
	frames.append(door)  # 11: door.
	return frames  # Hand back all four.


const MASCOT_SKIN := "#E0A872"  # Warm brown skin for both mascots.
const MASCOT_HAIR := "#2B1B17"  # Dark brown-black hair for both mascots.
const MASCOT_SCALE := 1.5  # The mascot is drawn 1.5 times bigger than its 300 x 520 plan, so it stays sharp (D-027).
const MASCOT_HEAD_SCALE := 0.82  # The head is drawn smaller than its plan, so the mascot is about 3.5 heads tall (D-028).
const MASCOT_REST_BEND := 8.0  # The elbow stays almost straight when the arm is down.
const MASCOT_MAX_BEND := 36.0  # Keep the elbow gently bent as the arm reaches over the head.


# The ten parts of a student mascot from head to toe (D-026 to D-028), each on its own 450 x 780
# frame at its place in the whole picture, so the game can stack them and move each part on its
# own. The order matches Mascot.Part: 0 body, 1 left arm, 2 right arm, 3 right arm waving with an
# open hand, 4 head, 5 eyes open, 6 eyes closed, 7 eyebrows, 8 mouth smiling, 9 mouth talking.
# Ana is a girl with pigtails, a clip, a blue ribbon and a navy skirt; Migo is a boy with short
# hair, a blue school patch and navy shorts (D-024, D-026).
func _mascot_parts(is_ana: bool) -> Array:
	var head := "translate(150 28) scale(%.2f) translate(-150 -28)" % MASCOT_HEAD_SCALE  # Shrinks the head from the top of the hair, so it sits on the neck.
	var parts := [  # The ten drawings, in the order the game expects.
		_mascot_body(is_ana),  # 0: backpack, body and legs.
		_mascot_arm(false, false),  # 1: left arm (on the viewer's left), fingers together.
		_mascot_arm(true, false),  # 2: right arm (on the viewer's right), fingers together.
		_mascot_arm(true, true),  # 3: right arm with the hand open wide, shown while waving (D-028).
		_in_group(head, _mascot_head(is_ana)),  # 4: hair, ears, face and cheeks, with no eyes, eyebrows or mouth.
		_in_group(head, _mascot_eyes(false)),  # 5: eyes open.
		_in_group(head, _mascot_eyes(true)),  # 6: eyes closed, for blinking.
		_in_group(head, _mascot_brows()),  # 7: eyebrows, which lift while talking.
		_in_group(head, _mascot_mouth(is_ana, false)),  # 8: smiling mouth.
		_in_group(head, _mascot_mouth(is_ana, true)),  # 9: talking mouth.
	]
	var frames := []  # The same drawings, made bigger.
	for part: String in parts:  # Each drawing ...
		frames.append(_in_group("scale(%.2f)" % MASCOT_SCALE, part))  # ... drawn 1.5 times bigger.
	return frames  # Hand back all ten.


# Wraps a drawing in an SVG group that moves or resizes it by `transform`.
func _in_group(transform: String, drawing: String) -> String:
	return "<g transform=\"%s\">%s</g>" % [transform, drawing]  # The wrapped drawing.


# Draws the tapered school uniform, backpack and slim legs for either student (D-026 to D-028).
func _mascot_body(is_ana: bool) -> String:
	var out := "<rect x=\"78\" y=\"191\" width=\"144\" height=\"118\" rx=\"29\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\"/>" % [PINK, INK]  # Start with the backpack behind the shirt.
	var leg := "<path d=\"M112 350 H143 Q143 391 140 420 L140 452 H118 Q119 433 116 416 Q111 384 112 350 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [MASCOT_SKIN, INK]  # Shape the calf and narrow the ankle.
	leg += "<path d=\"M116 439 Q128 442 141 439 L144 483 H114 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # Let the sock follow the ankle.
	leg += "<path d=\"M143 474 L145 499 Q145 513 134 513 H90 Q82 513 85 503 Q88 490 104 483 Q111 480 117 474 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [SHOE, INK]  # Taper the school shoe toward the heel.
	leg += "<path d=\"M92 499 Q99 490 111 488\" fill=\"none\" stroke=\"%s\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.4\"/>" % WHITE  # Add a small highlight over the toe.
	out += leg + _in_group("translate(300 0) scale(-1 1)", leg)  # Mirror the other leg so both feet sit at the same height.
	if is_ana:  # Ana: a navy pleated skirt.
		out += "<path d=\"M104 296 Q150 302 196 296 L223 370 Q150 385 77 370 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [NAVY, INK]  # Let the skirt flare gently from the waist.
		out += "<path d=\"M124 310 L112 375 M150 312 V378 M176 310 L188 375\" fill=\"none\" stroke=\"%s\" stroke-width=\"3\" stroke-linecap=\"round\" opacity=\"0.55\"/>" % INK  # Show the pleats with light seams.
	else:  # Migo: navy shorts.
		out += "<path d=\"M102 297 Q150 303 198 297 Q203 326 199 365 Q178 371 157 366 L150 339 L143 366 Q122 371 101 365 Q97 326 102 297 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [NAVY, INK]  # Round the hems around each thigh.
		out += "<path d=\"M150 315 V336\" fill=\"none\" stroke=\"%s\" stroke-width=\"3\" opacity=\"0.55\"/>" % INK  # Add the center seam.
	out += "<path d=\"M137 162 H163 L165 191 Q150 201 135 191 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [MASCOT_SKIN, INK]  # Narrow the neck into the collar.
	out += "<path d=\"M101 307 Q96 294 95 271 L78 228 Q70 211 80 201 Q92 191 121 192 Q150 186 179 192 Q208 191 220 201 Q230 211 222 228 L205 271 Q204 294 199 307 Q150 316 101 307 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # Carry the shirt across both shoulder joins and taper it toward the loose hem.
	out += "<path d=\"M106 201 Q97 242 108 296 M194 201 Q203 242 192 296\" fill=\"none\" stroke=\"%s\" stroke-width=\"14\" stroke-linecap=\"round\"/>" % PINK  # Curve the backpack straps over the shirt.
	out += "<path d=\"M131 190 L150 212 L120 210 Z M169 190 L150 212 L180 210 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"3\" stroke-linejoin=\"round\"/>" % [WHITE, INK]  # Fold the collar into two small points.
	if is_ana:  # Ana: a blue ribbon at the collar.
		out += "<path d=\"M150 221 L130 211 L130 233 Z M150 221 L170 211 L170 233 Z\" fill=\"%s\" stroke=\"%s\" stroke-width=\"3\" stroke-linejoin=\"round\"/>" % [BLUE, INK]  # Give the bow two small folds.
		out += _circle(150, 221, 6, BLUE, 3.0)  # Tie the folds with a round knot.
	else:  # Migo: a blue school patch on his chest.
		out += "<rect x=\"156\" y=\"234\" width=\"24\" height=\"21\" rx=\"4\" fill=\"%s\" stroke=\"%s\" stroke-width=\"3\"/>" % [BLUE, INK]  # Keep the uniform patch on his chest.
	return out  # Hand back the drawing.


# Draws a row of open-hand poses, cropped around the arm to keep the wave sheet small.
func _mascot_wave_frames() -> Array:
	var origin := SpriteSheet.MASCOT_WAVE_ORIGIN  # The crop starts here in the full-size picture.
	var crop := "translate(-%d -%d) scale(%.2f)" % [origin.x, origin.y, MASCOT_SCALE]  # Scale the drawing and move it into the crop.
	var frames := []  # The wave drawings, in order of elbow bend.
	for i in range(SpriteSheet.MASCOT_WAVE_COUNT):  # From the arm hanging down to its deepest bend ...
		var step := float(i) / (SpriteSheet.MASCOT_WAVE_COUNT - 1)  # ... count how far along the sheet we are.
		var bend := lerpf(MASCOT_REST_BEND, MASCOT_MAX_BEND, step)  # Add the same small amount of elbow bend each time.
		frames.append(_in_group(crop, _mascot_arm(true, true, bend, false)))  # The game draws the moving sleeve over the open arm.
	return frames  # Hand back the wave frames.


# Draws each arm with a continuous outline from the sleeve around the five fingers and back.
func _mascot_arm(right: bool, open: bool, bend: float = MASCOT_REST_BEND, with_sleeve: bool = true) -> String:
	var angle := deg_to_rad(-bend)  # The forearm turns out from the elbow.
	var reach := smoothstep(13.0, 16.0, bend)  # Bring the arm into full view as it swings past the shoulder.
	var elbow := Vector2(222, lerpf(267.0, 276.0, reach))  # Center the elbow under the cuff and closer to the shirt.
	var wrist := elbow + Vector2(0, lerpf(42.0, 67.0, reach)).rotated(angle)  # The forearm is fully visible once the arm reaches up.
	var hand_angle := angle - deg_to_rad(5.0) * reach * clampf((bend - 22.0) / 6.0, -1.0, 1.0)  # Let the wrist tilt slightly with each swing.
	var elbow_edge := Vector2(10.5, 0).rotated(angle * 0.5) / cos(angle * 0.5)  # Keep the elbow slim where the arm edges meet.
	var inside := elbow + elbow_edge  # Round the inner crease around this point.
	var outside := elbow - elbow_edge  # Round the outer tip around this point.
	var cuff_inner := SpriteSheet.MASCOT_CUFF_INNER  # The hem end closest to the shirt.
	var cuff_outer := SpriteSheet.MASCOT_CUFF_OUTER  # The hem end farthest from the shirt.
	var arm_inner := cuff_inner.lerp(cuff_outer, 0.15) - Vector2(0, 2)  # Start just inside and under the hem.
	var arm_outer := cuff_outer.lerp(cuff_inner, 0.15) - Vector2(0, 2)  # Keep the other arm edge inside the same hem.
	var outline := "M%s L%s Q237 243 %s Q%s %s Q%s %s " % [  # Start with the part of the arm hidden inside the sleeve.
		_mascot_point(arm_inner), _mascot_point(arm_outer),  # Match the angle of the cuff.
		_mascot_point(inside + Vector2(0, -8)), _mascot_point(inside),  # Approach the bend from the upper arm.
		_mascot_point(inside + Vector2(0, 8).rotated(angle)),  # Leave the bend along the forearm.
		_mascot_point(elbow + Vector2(11, 31).rotated(angle)), _mascot_point(wrist + Vector2(10, 0).rotated(hand_angle)),  # Taper into the wrist.
	]  # End the first edge at the outer edge of the wrist.
	outline += _mascot_hand(open, wrist, hand_angle, bend)  # Join the fingers to the wrist.
	outline += " Q%s %s Q%s %s Q210 242 %s Z" % [  # Return along the outer elbow to the sleeve.
		_mascot_point(elbow + Vector2(-12, 22).rotated(angle)), _mascot_point(elbow + Vector2(-12, 9).rotated(angle)),  # Approach from the forearm.
		_mascot_point(outside), _mascot_point(elbow + Vector2(-12, -9)),  # Round the wider side of the joint.
		_mascot_point(arm_inner),  # End under the same cuff edge where the outline started.
	]  # Close the shape under the sleeve.
	var arm := "<path d=\"%s\" fill=\"%s\" stroke=\"%s\" stroke-width=\"3.8\" stroke-linejoin=\"round\"/>" % [outline, MASCOT_SKIN, INK]  # Keep the arm and hand joined with the same light outline as the body.
	if not open:  # A resting hand shows the thumb and the edges of overlapping fingers.
		var creases := _mascot_hand_path([  # Small lines inside the profile show which fingers sit in front.
			["M", -13, 20], ["Q", -9, 19, -7, 14],  # The thumb rests across the palm.
			["M", -10, 35], ["Q", -7, 32, -7, 27],  # The index finger curls in front of the middle finger.
			["M", -1, 39], ["Q", 2, 35, 3, 31],  # The next fingers tuck behind it.
		], wrist, angle, 1.0)  # The creases follow the same wrist as the outline.
		arm += "<path d=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"2.5\" stroke-linecap=\"round\" opacity=\"0.7\"/>" % [creases, INK]  # Keep the small details softer than the outline.
	if with_sleeve:  # The arm at rest has its sleeve drawn in the same frame.
		var cuff := "M191 192 C207 192 220 193 228 200 Q237 208 %s L%s" % [_mascot_point(cuff_outer), _mascot_point(cuff_inner)]  # Follow the shoulder over the sleeve and draw the hem.
		arm += "<path d=\"%s Q205 230 203 222 Z\" fill=\"%s\"/>" % [cuff, WHITE]  # Let the same white cloth continue across the shirt.
		arm += "<path d=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"4\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % [cuff, INK]  # Leave the inside edge open where the sleeve overlaps the shirt.
	return arm if right else _in_group("translate(300 0) scale(-1 1)", arm)  # Mirror the other arm across the middle of the body.


# Formats a point for an SVG path without dropping the small changes between frames.
func _mascot_point(point: Vector2) -> String:
	return "%.2f %.2f" % [point.x, point.y]  # Write the x and y coordinates.


# Draws a profile for the resting hand and a partly turned palm for the wave.
func _mascot_hand(open: bool, wrist: Vector2, angle: float, bend: float) -> String:
	var curves: Array[Array]  # Each row starts with an SVG command and lists the points it uses.
	var palm_width := 1.0  # The resting outline is already drawn in profile.
	if open:  # Let the palm turn toward and away from the viewer as the arm waves.
		palm_width = 0.62 + 0.21 * smoothstep(MASCOT_REST_BEND, 22.0, bend) - 0.12 * smoothstep(22.0, MASCOT_MAX_BEND, bend)  # The palm looks narrower when it turns away.
		curves = [  # Start on the thumb side of the open palm, which points toward the face when raised.
			["Q", 13, 6, 22, 10], ["Q", 30, 14, 30, 19], ["Q", 29, 26, 22, 22], ["Q", 17, 19, 16, 23],  # A low thumb and a curved web lead into the index finger.
			["L", 20, 39], ["Q", 22, 45, 17, 47], ["Q", 12, 49, 11, 43], ["L", 8, 29],  # Index finger.
			["L", 7, 48], ["Q", 7, 53, 2, 53], ["Q", -3, 53, -3, 48], ["L", -3, 29],  # Middle finger.
			["L", -5, 44], ["Q", -6, 49, -11, 48], ["Q", -15, 47, -14, 42], ["L", -12, 27],  # Ring finger.
			["L", -17, 36], ["Q", -20, 41, -24, 38], ["Q", -28, 36, -25, 30], ["L", -19, 17],  # Little finger.
			["Q", -15, 6, -10, 0],  # The palm flows back into the little-finger side of the wrist.
		]  # End at the other edge of the wrist.
	else:  # Turn the palm toward the hip so the curled fingers partly overlap.
		curves = [  # Start at the little-finger side of the relaxed wrist.
			["Q", 12, 6, 12, 13], ["Q", 14, 20, 11, 27],  # The narrow back of the hand.
			["Q", 9, 34, 5, 35],  # Little finger sits farthest back.
			["Q", 3, 40, -1, 39],  # Ring finger overlaps the little finger.
			["Q", -4, 44, -8, 42], ["Q", -12, 40, -10, 35],  # Middle finger has the lowest knuckle.
			["Q", -15, 38, -17, 34], ["Q", -18, 31, -13, 20],  # Index finger curls toward the palm.
			["Q", -19, 22, -19, 17], ["Q", -18, 11, -15, 7], ["Q", -12, 3, -10, 0],  # Thumb and inner wrist.
		]  # End at the inner wrist.
	return _mascot_hand_path(curves, wrist, angle, palm_width)  # Set the outline against the wrist.


# Places hand curves on the wrist and narrows the palm without changing the wrist width.
func _mascot_hand_path(curves: Array[Array], wrist: Vector2, angle: float, palm_width: float) -> String:
	var path := ""  # The turned hand path.
	for curve in curves:  # Copy each drawing command ...
		path += curve[0] + " "  # ... then turn its points with the forearm.
		for i in range(1, curve.size(), 2):  # Take each x and y pair in turn.
			var point := Vector2(curve[i], curve[i + 1])  # Start with the point in hand coordinates.
			point.x *= lerpf(1.0, palm_width, smoothstep(0.0, 18.0, point.y))  # Keep the wrist full width and turn the palm and fingers.
			path += _mascot_point(wrist + point.rotated(angle)) + " "  # Place the point next to the wrist.
	return path  # Use the curves for the outline or the creases.


# The head without its eyes, eyebrows or mouth: hair with a shine, ears, face and rosy cheeks (D-027).
func _mascot_head(is_ana: bool) -> String:
	var skin := MASCOT_SKIN  # Warm brown skin.
	var hair := MASCOT_HAIR  # Dark brown-black hair.
	var out := ""  # The drawing, back to front.
	if is_ana:  # Ana's long hair and two pigtails, behind her head.
		out += _circle(150, 120, 92, hair, 8.0)  # Hair behind the head.
		out += _circle(60, 150, 30, hair, 8.0) + _circle(240, 150, 30, hair, 8.0)  # Two pigtails.
	else:  # Migo's short hair, just above his head.
		out += _circle(150, 112, 85, hair, 8.0)  # Hair behind the head.
	out += _circle(68, 135, 16, skin, 7.0) + _circle(232, 135, 16, skin, 7.0)  # Ears.
	out += _circle(150, 125, 82, skin, 8.0)  # Face.
	if is_ana:  # Ana's fringe and a yellow hair clip.
		out += "<path d=\"M70 112 Q80 44 150 42 Q220 44 230 112 Q204 78 150 82 Q96 78 70 112 Z\" fill=\"%s\"/>" % hair  # Fringe.
		out += "<rect x=\"196\" y=\"70\" width=\"30\" height=\"14\" rx=\"7\" fill=\"%s\" stroke=\"%s\" stroke-width=\"4\" transform=\"rotate(-20 211 77)\"/>" % [YELLOW, INK]  # Clip.
	else:  # Migo's spiky fringe.
		out += "<path d=\"M68 112 Q70 40 150 38 Q230 40 232 112 Q214 88 196 96 Q182 74 164 90 Q150 70 136 90 Q118 74 104 96 Q86 88 68 112 Z\" fill=\"%s\"/>" % hair  # Fringe.
	out += "<path d=\"M96 62 Q114 46 138 42\" fill=\"none\" stroke=\"%s\" stroke-width=\"8\" stroke-linecap=\"round\" opacity=\"0.35\"/>" % WHITE  # Shine on the hair.
	out += "<circle cx=\"100\" cy=\"156\" r=\"13\" fill=\"%s\" opacity=\"0.45\"/><circle cx=\"200\" cy=\"156\" r=\"13\" fill=\"%s\" opacity=\"0.45\"/>" % [PINK, PINK]  # Rosy cheeks.
	return out  # Hand back the drawing.


# The eyes: open with a white shine, or `closed` as two happy curves for a blink (D-027).
func _mascot_eyes(closed: bool) -> String:
	if closed:  # Blinking: two curves.
		return "<path d=\"M110 132 Q120 140 130 132 M170 132 Q180 140 190 132\" fill=\"none\" stroke=\"%s\" stroke-width=\"6\" stroke-linecap=\"round\"/>" % INK  # Closed eyes.
	var out := "<ellipse cx=\"120\" cy=\"130\" rx=\"10\" ry=\"13\" fill=\"%s\"/><ellipse cx=\"180\" cy=\"130\" rx=\"10\" ry=\"13\" fill=\"%s\"/>" % [INK, INK]  # Open eyes.
	out += _circle(123, 125, 3.5, WHITE, 0.0) + _circle(183, 125, 3.5, WHITE, 0.0)  # Shine in the eyes.
	return out  # Hand back the drawing.


# The eyebrows, on their own so the game can lift them while the mascot talks (D-027).
func _mascot_brows() -> String:
	return "<path d=\"M106 108 Q120 100 134 108 M166 108 Q180 100 194 108\" fill=\"none\" stroke=\"%s\" stroke-width=\"5\" stroke-linecap=\"round\"/>" % INK  # Eyebrows.


# The mouth: a big smile, or `open` for talking (D-024).
func _mascot_mouth(is_ana: bool, open: bool) -> String:
	if open and is_ana:  # Ana talking: an open mouth with a tongue.
		var out := "<path d=\"M126 156 Q150 196 174 156 Z\" fill=\"#7A2E3B\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % INK  # Open mouth.
		return out + "<path d=\"M138 176 Q150 168 162 176 Q150 188 138 176 Z\" fill=\"%s\"/>" % PINK  # Tongue.
	if open:  # Migo talking: a plain dark open mouth, with no red or pink, so it does not look like lipstick.
		return "<path d=\"M128 156 Q150 190 172 156 Z\" fill=\"#3B2420\" stroke=\"%s\" stroke-width=\"6\" stroke-linejoin=\"round\"/>" % INK  # Open mouth.
	return "<path d=\"M126 158 Q150 182 174 158\" fill=\"none\" stroke=\"%s\" stroke-width=\"7\" stroke-linecap=\"round\"/>" % INK  # Smile.


# The logo: a big yellow bubble with a division sign, for the Start-up menu.
func _logo_frame() -> String:
	var out := _circle(256, 256, 220, YELLOW, 16.0)  # Big bubble.
	out += _bubble_shine(256, 220)  # Shine marks.
	out += "<circle cx=\"256\" cy=\"160\" r=\"34\" fill=\"%s\"/>" % INK  # Top dot of ÷.
	out += "<rect x=\"136\" y=\"232\" width=\"240\" height=\"48\" rx=\"24\" fill=\"%s\"/>" % INK  # Bar of ÷.
	out += "<circle cx=\"256\" cy=\"352\" r=\"34\" fill=\"%s\"/>" % INK  # Bottom dot of ÷.
	return out  # Hand back the logo.


# Saves the app icon (res://icon.svg): the logo bubble on a sky background, 128 x 128.
func _save_icon_svg() -> void:
	var defs := "<defs><linearGradient id=\"sky\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0\" stop-color=\"%s\"/><stop offset=\"1\" stop-color=\"%s\"/></linearGradient></defs>" % [SKY, BLUE]  # Sky colours.
	var bg := "<rect width=\"512\" height=\"512\" rx=\"96\" fill=\"url(#sky)\"/>"  # Rounded sky square.
	var logo := "<g transform=\"translate(40 40) scale(0.84)\">%s</g>" % _logo_frame()  # Logo, a little smaller.
	var svg := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"128\" height=\"128\" viewBox=\"0 0 512 512\">%s%s%s</svg>\n" % [defs, bg, logo]  # The whole icon.
	_write_text("res://icon.svg", svg)  # Replace the default Godot icon.
	print("saved icon.svg")  # Report it.
