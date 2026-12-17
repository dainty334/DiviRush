# The "Paused" card (D-015, D-040): a dark veil over the whole screen with a white card, the word
# "Paused" and four icon buttons: Resume, Restart, Levels and Settings. Settings turns the same
# card into the Settings switches with a Back button, so the learner never leaves the Level to
# change them. The Play screen and the Words screen each make one; it starts hidden and blocks
# taps on the screen behind it while it shows.
class_name PauseMenu  # So the Play and Words screens can make one.
extends Control  # Fills the whole screen.

const BUTTON_SIZE := Vector2(660, 140)  # Each icon button: wide enough for its word, big enough for small fingers.

signal resume_pressed  # "Resume" (or Back on the card) was tapped.
signal restart_pressed  # "Restart" was tapped.
signal levels_pressed  # "Levels" was tapped.
signal settings_changed(key: String, on: bool)  # A switch was changed on the Settings part of the card.

var _panel: PanelContainer  # The white card.
var _main: VBoxContainer  # The title "Paused" and the four buttons.
var _settings: VBoxContainer  # The title "Settings", the switches and Back; hidden until Settings is tapped.


# Builds the hidden card. Runs once, when a screen makes it.
func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # Cover the whole screen.
	mouse_filter = Control.MOUSE_FILTER_STOP  # Taps stop here, so nothing behind can be tapped.
	visible = false  # Hidden until the Level is paused.
	var veil := ColorRect.new()  # Dark see-through layer.
	veil.color = Color(Palette.INK, 0.7)  # Dark ink, 70% strong, like the Exit card.
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # Fill the screen.
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE  # This node already stops taps.
	add_child(veil)  # Add it.
	var centre := CenterContainer.new()  # Puts the card in the middle.
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # Fill the screen.
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Taps go to the buttons.
	add_child(centre)  # Add it.
	_panel = PanelContainer.new()  # The white card.
	var style := UiKit.box(Palette.WHITE, 70)  # Rounded and outlined, like the item card.
	style.set_content_margin_all(56)  # Room inside the card.
	_panel.add_theme_stylebox_override("panel", style)  # Use this look.
	centre.add_child(_panel)  # Add it.
	_main = _build_main()  # The four buttons.
	_panel.add_child(_main)  # Shown first.
	_settings = _build_settings()  # The switches.
	_panel.add_child(_settings)  # Shown only after Settings is tapped.


# Makes the main part: "Paused" and the four icon buttons, each with its own colour and icon.
func _build_main() -> VBoxContainer:
	var lines := VBoxContainer.new()  # Title above the buttons.
	lines.add_theme_constant_override("separation", 30)  # Space between them.
	lines.add_child(UiKit.label("Paused", 110, Palette.INK))  # Big dark title.
	var resume := UiKit.icon_button("Resume", UiKit.Icon.PLAY, Palette.GREEN, Vector2(BUTTON_SIZE.x, 160), 68)  # Big green Resume with a play arrow: the first choice.
	resume.pressed.connect(func() -> void: resume_pressed.emit())  # Back to the item.
	lines.add_child(resume)  # Add it.
	var restart := UiKit.icon_button("Restart", UiKit.Icon.RESTART, Palette.YELLOW, BUTTON_SIZE, 60)  # Yellow with a round arrow, like "Play again".
	restart.pressed.connect(func() -> void: restart_pressed.emit())  # Start the Level again.
	lines.add_child(restart)  # Add it.
	var levels := UiKit.icon_button("Levels", UiKit.Icon.LEVELS, Palette.WHITE, BUTTON_SIZE, 60)  # White with four small Level cards.
	levels.pressed.connect(func() -> void: levels_pressed.emit())  # Back to the Level list.
	lines.add_child(levels)  # Add it.
	var settings := UiKit.icon_button("Settings", UiKit.Icon.GEAR, Palette.LOCKED, BUTTON_SIZE, 60)  # Grey-blue with a gear, like a quiet extra choice.
	settings.pressed.connect(show_settings)  # Turn the card into the switches.
	lines.add_child(settings)  # Add it.
	return lines  # Hand back the main part.


# Makes the Settings part: "Settings", the same switches as the Settings screen, and Back.
func _build_settings() -> VBoxContainer:
	var lines := VBoxContainer.new()  # Title, switches and Back.
	lines.add_theme_constant_override("separation", 26)  # Space between them.
	lines.visible = false  # Hidden at first.
	lines.add_child(UiKit.label("Settings", 84, Palette.INK))  # Dark title.
	var switches := SettingsList.new(46, 18)  # The switches, a little smaller to fit on the card.
	switches.custom_minimum_size = Vector2(800, 0)  # Wide enough for "Sound effects" and its switch.
	switches.changed.connect(func(key: String, on: bool) -> void: settings_changed.emit(key, on))  # Pass each change on to the screen.
	lines.add_child(switches)  # Add them.
	var back := UiKit.icon_button("Back", UiKit.Icon.BACK, Palette.GREEN, BUTTON_SIZE, 60)  # Green Back with an arrow.
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Centred under the switches.
	back.pressed.connect(show_main)  # Back to the four buttons.
	lines.add_child(back)  # Add it.
	return lines  # Hand back the Settings part.


# Shows the card with its four buttons, bouncing in. Runs when the Level pauses.
func open() -> void:
	show_main()  # Always open on the four buttons.
	visible = true  # Show the card.
	UiKit.center_pivot(_panel)  # Bounce from its middle.
	UiKit.pop_in(_panel)  # Bounce in.


# Hides the card. Runs when the Level goes on.
func close() -> void:
	visible = false  # Hide it.


# Shows the four buttons. Runs when the card opens and when Back is tapped on the Settings part.
func show_main() -> void:
	_settings.visible = false  # Hide the switches.
	_main.visible = true  # Show the buttons.


# Shows the Settings switches in place of the buttons. Runs when "Settings" is tapped.
func show_settings() -> void:
	_main.visible = false  # Hide the buttons.
	_settings.visible = true  # Show the switches.


# Returns true while the Settings switches show on the card. Used by Android Back and the tests.
func is_settings_showing() -> bool:
	return visible and _settings.visible  # The card shows its Settings part.


# Android Back (or Escape) on the card: from Settings it goes back to the four buttons; from the
# buttons it resumes, as the learner expects Back to close a card.
func back() -> void:
	if is_settings_showing():  # On the switches ...
		show_main()  # ... back to the buttons.
	else:  # On the buttons ...
		resume_pressed.emit()  # ... go on with the Level.


# Returns the words of the four buttons, top to bottom. Used by the tests.
func button_texts() -> Array[String]:
	var texts: Array[String] = []  # The words found.
	for child in _main.get_children():  # Each part of the main view ...
		if child is Button:  # ... that is a button ...
			texts.append((child as Button).text)  # ... gives its word.
	return texts  # Hand them back.


# Taps one of the four buttons by its word, as a learner would. Used by the tests and the screenshot tool.
func press(text: String) -> void:
	for child in _main.get_children():  # Each part of the main view ...
		if child is Button and (child as Button).text == text:  # ... the button with this word ...
			(child as Button).pressed.emit()  # ... is tapped.


# Returns the Settings switches on the card. Used by the tests.
func switches() -> SettingsList:
	return _settings.get_child(1) as SettingsList  # The list under the title.
