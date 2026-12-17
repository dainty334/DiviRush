# Tests for the vinculum look of item cards and its Settings switch (D-037).
extends GutTest  # GUT gives this script its assert_* checks.

const TEST_PATH := "user://test_vinculum.cfg"  # A save file only these tests use.

var _real_vinculum := true  # The game's own Vinculum switch, put back after each test.


# Runs before every test: keeps the player's Vinculum switch safe.
func before_each() -> void:
	_real_vinculum = Save.settings.get("vinculum", true)  # Remember the switch.


# Runs after every test: puts the switch back and removes the test file.
func after_each() -> void:
	Save.settings["vinculum"] = _real_vinculum  # Back to the player's choice.
	if FileAccess.file_exists(TEST_PATH):  # A test wrote a file ...
		DirAccess.remove_absolute(TEST_PATH)  # ... so delete it.


# A new player starts with the vinculum on.
func test_new_player_has_vinculum_on() -> void:
	assert_true(SaveStore.default_settings().vinculum, "Item cards start with the vinculum")  # On at first.


# A save from before the switch has no "vinculum" key, so it loads as on.
func test_old_save_loads_vinculum_on() -> void:
	var config := ConfigFile.new()  # An old save file ...
	config.set_value("settings", "music", false)  # ... with only the older switches.
	config.save(TEST_PATH)  # Write it.
	var settings := SaveStore.default_settings()  # Start from the defaults.
	SaveStore.new(TEST_PATH).load_into(Progress.new(), settings)  # Read the old file.
	assert_true(settings.vinculum, "A missing key keeps the vinculum on")  # Default kept.
	assert_false(settings.music, "The saved switches still load")  # The file was read.


# Switching it off is saved and read back.
func test_vinculum_off_is_saved() -> void:
	var store := SaveStore.new(TEST_PATH)  # The test file.
	var settings := SaveStore.default_settings()  # All on ...
	settings.vinculum = false  # ... except the vinculum.
	store.save(Progress.new(), settings)  # Write it.
	var loaded := SaveStore.default_settings()  # Fresh defaults ...
	store.load_into(Progress.new(), loaded)  # ... filled from the file.
	assert_false(loaded.vinculum, "Off is remembered")  # Still off.


# The item text splits into dividend, divisor and quotient, boxes included.
func test_parts_of_divisions() -> void:
	assert_eq(LongDivision.parts_of("56 ÷ 8 = ?"), PackedStringArray(["56", "8", "?"]))  # Missing quotient.
	assert_eq(LongDivision.parts_of("56 ÷ ☐ = 7"), PackedStringArray(["56", "☐", "7"]))  # Missing divisor.
	assert_eq(LongDivision.parts_of("☐ ÷ 8 = 7"), PackedStringArray(["☐", "8", "7"]))  # Missing dividend.
	assert_eq(LongDivision.parts_of("12 ÷ 3"), PackedStringArray(["12", "3", ""]))  # No answer part.
	assert_true(LongDivision.parts_of("÷2").is_empty(), "A Level card label is not one division")  # Short label.


# An item card draws one LongDivision when the switch is on, and words in a row when it is off.
func test_item_card_follows_switch() -> void:
	Save.settings["vinculum"] = true  # Switch on.
	var on := MathText.new(170, Palette.INK, true)  # An item card line.
	add_child_autofree(on)  # In the tree.
	on.set_text("56 ÷ 8 = ?")  # A question.
	assert_eq(on.get_child_count(), 1, "One drawing")  # Only the long division.
	assert_true(on.get_child(0) is LongDivision, "Drawn with the vinculum")  # The vinculum look.
	Save.settings["vinculum"] = false  # Switch off.
	var off := MathText.new(170, Palette.INK, true)  # Another item card line.
	add_child_autofree(off)  # In the tree.
	off.set_text("56 ÷ 8")  # A question.
	assert_false(off.get_child(0) is LongDivision, "Drawn with ÷")  # The old look.


# Short labels such as the Level cards' "÷2" never use the vinculum.
func test_short_labels_ignore_switch() -> void:
	Save.settings["vinculum"] = true  # Switch on.
	var label := MathText.new(40, Palette.INK)  # A Level card label (no opt-in).
	add_child_autofree(label)  # In the tree.
	label.set_text("56 ÷ 8")  # Even a division ...
	assert_false(label.shows_long(), "Only item cards use the vinculum")  # ... stays in the ÷ look.


# The drawing is two rows tall and wider when the divisor has more digits.
func test_drawing_size() -> void:
	var small := LongDivision.new(PackedStringArray(["56", "8", "?"]), 100, Palette.INK, Palette.BLUE)  # One-digit divisor.
	var wide := LongDivision.new(PackedStringArray(["90", "10", "9"]), 100, Palette.INK, Palette.BLUE)  # Two-digit divisor.
	assert_gt(small.custom_minimum_size.y, 180.0, "Room for the quotient row and the dividend row")  # Two rows.
	assert_gt(wide.custom_minimum_size.x, small.custom_minimum_size.x, "A wider divisor makes a wider drawing")  # Measured text.
	small.free()  # Not in the tree, so free it here.
	wide.free()  # Same.


# With the vinculum on, the Play screen hides the small "= ?" line.
func test_play_screen_hides_small_line() -> void:
	Save.settings["vinculum"] = true  # Switch on.
	var screen: Node = load("res://scenes/screens/play_screen.tscn").instantiate()  # The Play screen.
	add_child_autofree(screen)  # In the tree (this builds it and shows the first item).
	assert_false(screen._answer_label.visible, "The answer sits on top instead")  # Small line hidden.
	assert_true(screen._question_label.get_child(0) is LongDivision, "The item is drawn with the vinculum")  # Vinculum look.
