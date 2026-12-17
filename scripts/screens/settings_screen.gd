# Settings: Music, Sound effects, Vibration, Vinculum and Show solution on/off, saved on the device
# (D-008, D-009, D-010, D-037, D-039). The rows are a SettingsList, which the Paused card shows too (D-040).
extends ScreenBase  # Shared background, margins and column.

# Builds the screen. Called once by ScreenBase when the screen opens.
func _build() -> void:
	Audio.play_music("menu")  # Main menu area music (D-020), so the Music switch can be heard working.
	add_header("Settings")  # Back button and title.
	add_spacer(0.2)  # A little space.
	var switches := SettingsList.new()  # The switch rows, the same ones the Paused card shows (D-040).
	column.add_child(switches)  # Shown in the column.
	var delay := 0.05  # Pop-in delay, growing per row.
	for card: Control in switches.get_children():  # Each row card ...
		UiKit.pop_in(card, delay)  # ... bounces in,
		delay += 0.1  # ... a little after the one above.
	add_spacer(1.0)  # Push the button down.
	var done := UiKit.button("Done", Palette.GREEN)  # Leave Settings.
	done.pressed.connect(go_back)  # Back to the Main menu.
	column.add_child(done)  # Show it.


# Back returns to the Main menu.
func go_back() -> void:
	Game.go_to("main_menu")  # Main menu.
