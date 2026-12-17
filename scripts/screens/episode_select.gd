# Episode select: the five Episodes, with a lock on the ones not opened yet (D-008, D-038).
# Episode 1 is Division Words; the four fact Episodes follow as Episodes 2 to 5.
extends ScreenBase  # Shared background, margins and column.

const WORDS_TITLE := "Division Words"  # The first Episode's name (D-038).
const WORDS_FACTS := "Quotient, dividend, divisor"  # What the first Episode teaches.


# Builds the screen. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("select")  # Selection music (D-020).
	add_header("Episodes", "Choose an Episode")  # Back button and title.
	add_spacer(0.2)  # A little space.
	var words := _words_card()  # The Division Words Episode comes first ...
	column.add_child(words)  # ... at the top,
	UiKit.pop_in(words, 0.0)  # ... bouncing in first.
	for number in range(1, Progress.EPISODE_COUNT + 1):  # The fact Episodes, saved as 1 to 4 ...
		var card := _episode_card(number)  # ... each a card,
		column.add_child(card)  # ... shown in the column,
		UiKit.pop_in(card, 0.07 * number)  # ... bouncing in one after another.
	add_spacer(1.0)  # Push the hint line down.
	add_hint_line()  # For "locked" and "coming soon" messages.


# Makes the Division Words card: always open, with a tick badge for how many of its three Words
# Levels are passed, for example "1/3" (D-038).
func _words_card() -> Button:
	var badge := HBoxContainer.new()  # Tick icon and numbers side by side.
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the card.
	badge.add_child(UiKit.icon(UiKit.Icon.TICK, 64))  # A tick, because Words Levels give ticks, not Stars.
	badge.add_child(UiKit.label("%d/3" % Save.progress.words_passed_count(), 44, Palette.INK))  # How many are passed.
	var title := "Episode %d · %s" % [Progress.shown_number(Progress.WORDS_EPISODE), WORDS_TITLE]  # "Episode 1 · Division Words".
	var card := make_choice_card(title, WORDS_FACTS, Palette.WHITE, badge)  # The card.
	card.pressed.connect(_on_words)  # What a tap does.
	return card  # Hand it back.


# Runs when the Division Words card is tapped: opens its Easy, Medium and Hard.
func _on_words() -> void:
	Game.episode = Progress.WORDS_EPISODE  # Remember the choice.
	Game.go_to("words_select")  # Next screen.


# Makes one Episode card: name, facts, and a badge (Stars, lock or "Soon").
func _episode_card(number: int) -> Button:
	var data := Game.episode_data(number)  # Its item bank.
	var is_open := Save.progress.is_episode_open(number)  # Opened yet?
	var badge: Control  # What shows on the right.
	if not is_open:  # Locked ...
		badge = UiKit.icon(UiKit.Icon.LOCK, 96)  # ... a lock.
	elif not Game.is_playable(number, Difficulty.Kind.EASY):  # Open but not built yet ...
		badge = UiKit.label("Soon", 44, Palette.BLUE)  # ... "Soon".
	else:  # Open and playable ...
		var stars := 0  # ... count its Stars,
		for kind in range(3):  # ... over Easy, Medium and Hard.
			stars += Save.progress.stars_in(number, kind)  # Add this Difficulty's Stars.
		badge = make_stars_badge(stars, 45)  # 3 Difficulties x 5 Levels x 3 Stars = 45.
	var colour := Palette.WHITE if is_open else Palette.LOCKED  # White when open, grey when locked.
	var card := make_choice_card("Episode %d · %s" % [Progress.shown_number(number), data.title], data.facts, colour, badge)  # The card, numbered as shown on screen (2 to 5).
	card.pressed.connect(_on_episode.bind(number, card))  # What a tap does.
	return card  # Hand it back.


# Runs when an Episode card is tapped.
func _on_episode(number: int, card: Button) -> void:
	if not Save.progress.is_episode_open(number):  # Still locked ...
		UiKit.shake(card)  # ... shake the card,
		Audio.play_sfx("wrong")  # ... buzz,
		if number == 1:  # Easy Facts waits for the Words Episode (D-038) ...
			show_hint("Pass all three Words Levels in Episode 1 to open Episode 2.")  # ... so say that.
		else:  # A later Episode waits for the one before ...
			show_hint("Pass Easy Level 5 of Episode %d to open Episode %d." % [Progress.shown_number(number - 1), Progress.shown_number(number)])  # ... and says how to open it.
		return  # Stay here.
	if not Game.is_playable(number, Difficulty.Kind.EASY):  # Open but not built yet ...
		show_hint("Episode %d is coming soon!" % Progress.shown_number(number))  # ... say so.
		return  # Stay here.
	Game.episode = number  # Remember the choice.
	Game.go_to("difficulty_select")  # Next screen.


# Back returns to the Main menu.
func go_back() -> void:
	Game.go_to("main_menu")  # Main menu.


# The selection screens have their own teal sky with stars and ÷ signs (D-020).
func sky_look() -> int:
	return SkyBackground.Look.SELECT  # Selection look.
