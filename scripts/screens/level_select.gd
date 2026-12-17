# Level select: the 5 Levels of the chosen Difficulty, each with its best Stars, locked until opened (D-008).
# In Episode 1 a green "Words" card comes first, for the Words Level (D-036).
extends ScreenBase  # Shared background, margins and column.


# Builds the screen. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("select")  # Selection music (D-020).
	var data := Game.episode_data()  # The chosen Episode.
	add_header("%s Levels" % Difficulty.name_of(Game.difficulty), "Episode %d · %s" % [Game.episode, data.title])  # Back button and title.
	add_spacer(0.3)  # A little space.
	var grid := GridContainer.new()  # Levels in rows of three.
	grid.columns = 3  # Three per row.
	grid.add_theme_constant_override("h_separation", 40)  # Space across.
	grid.add_theme_constant_override("v_separation", 40)  # Space down.
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred.
	column.add_child(grid)  # Show the grid.
	if Game.episode == Progress.WORDS_EPISODE:  # Episode 1 has a Words Level before Level 1 (D-036) ...
		var words := _words_card()  # ... as the first card,
		grid.add_child(words)  # ... in the grid,
		UiKit.pop_in(words)  # ... bouncing in first.
	for number in range(1, Progress.LEVEL_COUNT + 1):  # Levels 1 to 5 ...
		var card := _level_card(number, data.levels[number - 1])  # ... each a card,
		grid.add_child(card)  # ... in the grid,
		UiKit.pop_in(card, 0.06 * number)  # ... bouncing in.
	add_spacer(1.0)  # Push the hint line down.
	add_hint_line()  # For "locked" messages.


# Makes one Level card: its number, its facts, and its best Stars or a lock.
func _level_card(number: int, level: LevelData) -> Button:
	var is_open := Save.progress.is_level_open(Game.episode, Game.difficulty, number)  # Opened yet?
	var card := UiKit.card_button(Palette.YELLOW if is_open else Palette.LOCKED, Vector2(280, 330), 70)  # Yellow when open, grey when locked.
	var stack := VBoxContainer.new()  # Number, facts and Stars stacked.
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # Fill the card.
	stack.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the card.
	stack.add_theme_constant_override("separation", 0)  # Tight stack.
	stack.add_child(UiKit.label(str(number), 120, Palette.INK))  # Big Level number.
	var facts := MathText.new(40, Palette.BLUE)  # Which facts it practises; a ☐ is drawn as a box.
	facts.set_text(_facts_of(level))  # For example "÷2", "Mix" or "☐ ÷".
	stack.add_child(facts)  # Add it.
	if is_open:  # Open ...
		stack.add_child(_star_row(Save.progress.best(Game.episode, Game.difficulty, number).stars))  # ... best Stars.
	else:  # Locked ...
		var lock := UiKit.icon(UiKit.Icon.LOCK, 72)  # ... a lock,
		lock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ... centred.
		stack.add_child(lock)  # Add it.
	card.add_child(stack)  # Put everything on the card.
	card.pressed.connect(_on_level.bind(number, card))  # What a tap does.
	return card  # Hand it back.


# Makes the "Words" card of Episode 1 (D-036): the word "Words", "5 questions", and a tick once passed.
# It is open whenever its Difficulty is open, so it never blocks Level 1, and it shows no Stars.
func _words_card() -> Button:
	var passed := Save.progress.is_words_passed(Game.difficulty)  # Passed before?
	var card := UiKit.card_button(Palette.GREEN, Vector2(280, 330), 70)  # Green, so it stands apart from the yellow Level cards.
	var stack := VBoxContainer.new()  # Name, note and tick stacked.
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # Fill the card.
	stack.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred up and down.
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the card.
	stack.add_theme_constant_override("separation", 6)  # Small gaps.
	stack.add_child(UiKit.label("Words", 66, Palette.INK))  # The card's name.
	stack.add_child(UiKit.label("5 questions", 34, Palette.INK))  # How long it is.
	var mark := UiKit.icon(UiKit.Icon.TICK, 80)  # A tick ...
	mark.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # ... centred,
	mark.modulate.a = 1.0 if passed else 0.0  # ... seen only once passed, but keeping its space so the card does not change size.
	stack.add_child(mark)  # Add it.
	card.add_child(stack)  # Put everything on the card.
	card.pressed.connect(_on_words)  # What a tap does.
	return card  # Hand it back.


# Runs when the Words card is tapped: opens the Words Level of the chosen Difficulty.
func _on_words() -> void:
	Game.go_to("words_screen")  # The Words screen.


# Returns a short label for a Level's facts: the Level's own label if the item bank gives one
# (Episode 2 Levels 3 and 4: "Mix 1–5", "Mix 6–10"), else "÷2" for one divisor, otherwise "Mix".
func _facts_of(level: LevelData) -> String:
	if not level.label.is_empty():  # The item bank names this Level ...
		return level.label  # ... so show that name.
	var divisors := {}  # Divisors found.
	for item in level.items:  # Each item ...
		divisors[item.divisor] = true  # ... adds its divisor.
	if divisors.size() == 1:  # Only one divisor ...
		return "÷%d" % divisors.keys()[0]  # ... show it.
	return "Mix"  # Mixed review Level.


# Makes a row of 3 Star icons on a small white pill: gold for earned, grey for not yet.
# The white pill makes the gold Stars stand out on the yellow card.
func _star_row(earned: int) -> PanelContainer:
	var pill := PanelContainer.new()  # The white pill behind the Stars.
	var style := UiKit.box(Palette.WHITE, 40, 5)  # White, round, with a thin dark outline.
	style.set_content_margin_all(4)  # Little space around the Stars.
	style.content_margin_left = 10  # A bit more at the ends ...
	style.content_margin_right = 10  # ... so the pill looks round.
	pill.add_theme_stylebox_override("panel", style)  # Use this look.
	pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Only as wide as the Stars, centred.
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the card.
	var row := HBoxContainer.new()  # Stars side by side.
	row.alignment = BoxContainer.ALIGNMENT_CENTER  # Centred.
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the card.
	row.add_theme_constant_override("separation", 2)  # Close together.
	for i in range(3):  # Three Stars ...
		row.add_child(UiKit.icon(UiKit.Icon.STAR if i < earned else UiKit.Icon.STAR_EMPTY, 56))  # ... gold or grey, a little smaller to fit the pill.
	pill.add_child(row)  # Put the Stars on the pill.
	return pill  # Hand back the pill.


# Runs when a Level card is tapped.
func _on_level(number: int, card: Button) -> void:
	if not Save.progress.is_level_open(Game.episode, Game.difficulty, number):  # Still locked ...
		UiKit.shake(card)  # ... shake the card,
		Audio.play_sfx("wrong")  # ... buzz,
		show_hint("Pass Level %d to open Level %d." % [number - 1, number])  # ... and say how to open it.
		return  # Stay here.
	Game.level = number  # Remember the choice.
	Game.go_to("play_screen")  # Start playing.


# Back returns to Difficulty select.
func go_back() -> void:
	Game.go_to("difficulty_select")  # Difficulty select.


# This screen shows the chosen Episode's world: day, meadow, sunset or night (D-020).
func sky_look() -> int:
	return SkyBackground.for_episode(Game.episode)  # The chosen Episode's look.
