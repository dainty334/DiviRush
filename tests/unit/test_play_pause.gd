# Tests for pausing a Level when the app leaves the screen (D-015): the timer keeps its time,
# a "Paused" card covers the item, and "Go on" brings the item back.
extends GutTest  # GUT gives this script its assert_* checks.

const PLAY_SCREEN := "res://scenes/screens/play_screen.tscn"  # The Play screen scene.

var screen: Node  # A fresh Play screen for each test.


# Runs before every test: opens Episode 1, Easy, Level 1 on a new Play screen.
func before_each() -> void:
	Game.episode = 1  # Episode 1.
	Game.difficulty = Difficulty.Kind.EASY  # Easy.
	Game.level = 1  # Level 1.
	screen = load(PLAY_SCREEN).instantiate()  # A new Play screen.
	add_child_autofree(screen)  # In the tree (this builds it), freed after the test.


# Leaving the app stops the timer: time passing while paused does not count.
func test_pause_keeps_the_time_left() -> void:
	screen._time_left = 9.0  # 9 seconds left on the item.
	screen.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)  # The app leaves the screen.
	screen._process(5.0)  # 5 seconds pass while away.
	assert_almost_eq(screen._time_left, 9.0, 0.001)  # Still 9 seconds.
	assert_true(screen.is_paused())  # The Level is paused.


# While paused, the "Paused" card shows and the item and bubbles are hidden, so there is no free thinking time.
func test_pause_card_covers_the_item() -> void:
	screen.pause_level()  # Pause.
	assert_true(screen._pause_card.visible)  # The card shows.
	assert_false(screen._card.visible)  # The item card is hidden.
	assert_false(screen._bubble_area.visible)  # The bubbles are hidden.


# "Go on" hides the card, shows the item again, and the timer runs on from where it stopped.
func test_go_on_resumes_with_the_time_left() -> void:
	screen._time_left = 6.0  # 6 seconds left.
	screen.pause_level()  # Pause.
	screen.resume_level()  # Tap "Go on".
	assert_false(screen.is_paused())  # Not paused now.
	assert_false(screen._pause_card.visible)  # The card is gone.
	assert_true(screen._card.visible)  # The item is back.
	assert_true(screen._bubble_area.visible)  # The bubbles are back.
	screen._process(1.0)  # 1 second passes.
	assert_almost_eq(screen._time_left, 5.0, 0.001)  # The timer runs on: 5 seconds left.


# The feedback wait between items also stops while the app is away (D-015 working value).
func test_pause_stops_the_feedback_wait() -> void:
	screen._wait.start(0.9)  # A feedback pause is running.
	screen.pause_level()  # The app leaves the screen.
	assert_true(screen._wait.paused)  # The wait is held.
	screen.resume_level()  # Back again.
	assert_false(screen._wait.paused)  # The wait goes on.


# Android's "app paused" signal pauses the Level too, and a second pause changes nothing.
func test_app_paused_signal_also_pauses() -> void:
	screen.notification(Node.NOTIFICATION_APPLICATION_PAUSED)  # Android sends the app to the background.
	screen.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)  # Focus is lost as well.
	assert_true(screen.is_paused())  # Paused once.
	screen.resume_level()  # One "Go on" is enough.
	assert_false(screen.is_paused())  # Playing again.


# A finished Level does not pause, so the Level end is never covered by the card.
func test_finished_level_does_not_pause() -> void:
	screen._state = screen.State.FINISHED  # The Level has ended.
	screen.pause_level()  # The app leaves the screen.
	assert_false(screen.is_paused())  # Nothing to pause.


# The "Paused" card offers Resume, Restart, Levels and Settings, in that order (D-015, D-040).
func test_pause_card_has_four_choices() -> void:
	assert_eq(screen._pause_card.button_texts(), ["Resume", "Restart", "Levels", "Settings"] as Array[String])  # The four choices.


# The top-left button is Pause, not Back: tapping it pauses the Level and keeps the time (D-040).
func test_pause_button_pauses() -> void:
	var button: Button = screen.find_child("PauseButton", true, false)  # The Pause button.
	assert_not_null(button, "The top bar has a Pause button")  # It is there.
	screen._time_left = 8.0  # 8 seconds left.
	button.pressed.emit()  # Tap it.
	assert_true(screen.is_paused())  # The Level is paused.
	assert_true(screen._pause_card.visible)  # The card shows.
	screen._process(3.0)  # 3 seconds pass.
	assert_almost_eq(screen._time_left, 8.0, 0.001)  # Still 8 seconds.


# Android Back pauses instead of leaving; Back again on the card resumes (D-040).
func test_android_back_pauses_then_resumes() -> void:
	screen.back_pressed()  # Android Back.
	assert_true(screen.is_paused())  # Paused, still on the Level.
	screen.back_pressed()  # Android Back again.
	assert_false(screen.is_paused())  # Playing again.


# Settings turns the card into the switches; Back returns to the four buttons, still paused.
func test_settings_on_the_card() -> void:
	screen.pause_level()  # Pause.
	screen._pause_card.press("Settings")  # Tap Settings.
	assert_true(screen._pause_card.is_settings_showing())  # The switches show.
	screen.back_pressed()  # Android Back.
	assert_false(screen._pause_card.is_settings_showing())  # The four buttons again.
	assert_true(screen.is_paused())  # Still paused.


# Turning the Vinculum off on the card redraws the item as "56 ÷ 8" straight away (D-037, D-040).
func test_vinculum_switch_on_the_card_redraws_the_item() -> void:
	var real: bool = Save.settings.vinculum  # The player's own choice.
	Save.settings["vinculum"] = true  # Start with the vinculum.
	screen._set_card_text(screen._item.question_text(), Palette.BLUE)  # Draw the item that way.
	screen.pause_level()  # Pause.
	screen._pause_card.press("Settings")  # Open the switches.
	var toggle: Button = screen._pause_card.switches().toggle_for("vinculum")  # The Vinculum switch.
	toggle.button_pressed = false  # Tap it off.
	assert_false(screen._question_label.shows_long())  # The item now uses the ÷ look.
	assert_true(screen._answer_label.visible)  # With "= ?" under it.
	Save.set_setting("vinculum", real)  # Put the player's choice back.


# Restart and Levels stop this play at once, so no timer or feedback wait runs while the screen changes.
# Game's screen change is held for the test, so the test runner's scene stays in place.
func test_restart_and_levels_stop_the_play() -> void:
	for choice: String in ["restart_level", "leave_level"]:  # Each way out.
		screen._state = screen.State.ASKING  # An item is waiting.
		screen.pause_level()  # The card shows.
		screen._wait.start(0.9)  # A wait is running.
		Game._changing = true  # Hold Game.go_to(), so no real screen change happens.
		screen.call(choice)  # Tap the button.
		Game._changing = false  # Let screen changes happen again.
		assert_eq(screen._state, screen.State.FINISHED, choice)  # The play has stopped.
		assert_true(screen._wait.is_stopped(), choice)  # No next item will start.
		screen.resume_level()  # Clear the pause for the next round of the loop.
