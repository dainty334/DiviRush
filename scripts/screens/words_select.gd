# Words select (D-038): Easy, Medium and Hard of Episode 1, Division Words. Each Difficulty has one
# Words Level of 5 questions. Easy is open at the start; Medium opens after Words Easy is passed,
# and Hard after Words Medium. A passed Level shows a tick, a locked one a lock.
# Opened from the Division Words card on Episode select.
extends ScreenBase  # Shared background, margins and column.

const LOCK_HINTS := [  # Why each Difficulty is locked, in Kind order. Easy is never locked.
	"",  # Easy is open from the start.
	"Pass Words Easy to open Medium.",  # Medium's lock hint.
	"Pass Words Medium to open Hard.",  # Hard's lock hint.
]  # End of the list.


# Builds the screen. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("select")  # Selection music (D-020).
	add_header("Episode %d" % Progress.shown_number(Progress.WORDS_EPISODE), "Division Words")  # Back button and title.
	add_spacer(0.2)  # A little space.
	for kind in range(3):  # Easy, Medium, Hard ...
		var card := _words_card(kind)  # ... each a card,
		column.add_child(card)  # ... shown in the column,
		UiKit.pop_in(card, 0.08 * (kind + 1))  # ... bouncing in.
	add_spacer(1.0)  # Push the hint line down.
	add_hint_line()  # For "locked" messages.


# Makes one Difficulty card: its name, its choices, and a badge (a tick, a lock, or nothing yet).
func _words_card(kind: int) -> Button:
	var is_open := Save.progress.is_words_open(kind)  # Opened yet?
	var badge: Control = Control.new()  # Nothing on the right while open and not yet passed.
	if not is_open:  # Locked ...
		badge = UiKit.icon(UiKit.Icon.LOCK, 96)  # ... a lock.
	elif Save.progress.is_words_passed(kind):  # Passed ...
		badge = UiKit.icon(UiKit.Icon.TICK, 96)  # ... a tick.
	var choices := 3 if kind == Difficulty.Kind.EASY else 4  # Easy has 3 choices, Medium and Hard have 4 (D-036).
	var details := "5 questions · %d choices · no timer" % choices  # What the Level is like.
	var colour := Palette.WHITE if is_open else Palette.LOCKED  # White when open, grey when locked.
	var card := make_choice_card("Words %s" % Difficulty.name_of(kind), details, colour, badge)  # The card.
	card.pressed.connect(_on_words.bind(kind, card))  # What a tap does.
	return card  # Hand it back.


# Runs when a Difficulty card is tapped: a locked one shakes and says why; an open one starts its Words Level.
func _on_words(kind: int, card: Button) -> void:
	if not Save.progress.is_words_open(kind):  # Still locked ...
		UiKit.shake(card)  # ... shake the card,
		Audio.play_sfx("wrong")  # ... buzz,
		show_hint(LOCK_HINTS[kind])  # ... and say how to open it.
		return  # Stay here.
	Game.episode = Progress.WORDS_EPISODE  # The Division Words Episode.
	Game.difficulty = kind  # Remember the choice.
	Game.go_to("words_screen")  # Start the Words Level.


# Back returns to Episode select.
func go_back() -> void:
	Game.go_to("episode_select")  # Episode select.


# The selection screens have their own teal sky with stars and ÷ signs (D-020).
func sky_look() -> int:
	return SkyBackground.Look.SELECT  # Selection look.
