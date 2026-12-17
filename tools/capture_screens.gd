# Opens every screen in a real window and saves a screenshot of each to docs/screenshots/,
# for the manuscript (Chapter III). Progress is changed only in memory; the save file is not written.
# Run from the project folder (not headless, so the screens are drawn) with:
#   godot --path . --resolution 540x960 --script res://tools/capture_screens.gd
extends SceneTree  # A SceneTree script runs on its own, without opening a scene.

const OUT_DIR := "res://docs/screenshots/"  # Where the pictures go.
const SCREEN := "res://scenes/screens/%s.tscn"  # Screen scene paths.


# Runs once after the autoloads exist: starts the capture steps.
# This tool names no game classes in its own code (Progress, AnswerBubble ...), because Godot would
# compile them before the autoloads exist and the screens would break.
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))  # Make the folder if needed.
	_capture_all()  # Runs step by step, waiting between screens.


# Opens each screen, waits for its animations, and saves a picture.
func _capture_all() -> void:
	await process_frame  # Let the Save autoload load the computer's own save first, so it cannot mix into the example data below.
	var save: Node = root.get_node("Save")  # The Save autoload.
	var game: Node = root.get_node("Game")  # The Game autoload.
	save.progress = load("res://scripts/rules/progress.gd").new()  # Fresh progress in memory only (loaded here, after the autoloads exist).
	save.progress.record(1, 0, 1, 3, 245, 48.2)  # Level 1 passed with 3 Stars.
	save.progress.record(1, 0, 2, 2, 198, 61.0)  # Level 2 passed with 2 Stars.
	save.records = load("res://scripts/rules/records.gd").new()  # Fresh game records in memory only (D-023).
	save.records.add_play(8, 4, 48.2)  # Level 1's play: best streak 4.
	save.records.add_play(9, 4, 61.0)  # Level 2's play: best streak 4.
	load("res://scripts/rules/trophies.gd").award(save.progress, save.records)  # The Trophies those bests earn, dated today.
	save.profile = load("res://scripts/rules/profile.gd").new()  # A first-time Profile in memory only, with no Nickname (D-030).
	await _shot("start_screen", "01_start_up_menu")  # Start-up menu.
	await _shot("welcome_screen", "33_welcome", 2.0)  # The Welcome screen; extra time, since it is the first to load the faces.
	current_scene._nickname.text = "Bea"  # As if "Bea" was typed ...
	current_scene._nickname.text_changed.emit("Bea")  # ... so Next turns on.
	await _wait(0.3)  # Let it redraw.
	_save_picture("33_welcome")  # The Welcome screen, filled in.
	save.profile.nickname = "Bea"  # The example Nickname for the other screens.
	save.profile.featured = "first_star"  # The example Featured Trophy, on the Main menu pill and the Profile (D-031).
	await _shot("main_menu", "02_main_menu", 2.5)  # Main menu; extra time, since its first opening loads the mascot and fonts.
	current_scene.show_exit_card()  # As if Exit was tapped (D-021).
	await _wait(0.6)  # Let the card draw.
	_save_picture("29_exit_confirm")  # The "Leave DiviRush?" card.
	await _shot("trophies_screen", "30_trophies")  # Page 1 of the Trophies, two earned (D-023, D-032).
	current_scene._pager.next()  # As if the right arrow was tapped (D-032).
	await _wait(0.8)  # Let the cards pop in.
	_save_picture("38_trophies_page_2")  # Page 2 of 3.
	current_scene._pager.previous()  # Back to page 1.
	current_scene._open_trophy(0)  # As if "First Star" was tapped (D-030).
	await _wait(0.5)  # Let the card draw.
	_save_picture("35_trophy_card")  # Its card with the day it was earned.
	current_scene.close_trophy_card()  # Close it.
	current_scene.show_tab(1)  # As if the Records tab was tapped (D-030).
	await _wait(0.5)  # Let it draw.
	_save_picture("31_records")  # The learner's game records (D-023).
	await _shot("profile_screen", "34_profile")  # The Profile: face, Nickname, Buddy and counts (D-030).
	change_scene_to_file(SCREEN % "main_menu")  # The Main menu again: Migo's turn (D-024).
	await _wait(1.2)  # Let it settle.
	current_scene._mascot.next_line()  # As if Migo was tapped: he talks only when tapped (D-025).
	await _wait(0.7)  # Part way through his greeting, mouth moving.
	_save_picture("32_main_menu_migo")  # Migo talking in his speech bubble.
	await _shot("how_to_play", "03_how_to_play", 1.8)  # Lesson 1 with the Buddy (D-032).
	current_scene._pager.show_page(3)  # As if the arrows reached lesson 4, How to solve it (D-039).
	await _wait(1.0)  # Let the Buddy wave.
	_save_picture("52_how_to_play_solution")  # The worked-solution lesson with the small card.
	current_scene._pager.show_page(4)  # As if the arrows reached lesson 5, Earn Stars.
	await _wait(1.0)  # Let the Buddy wave.
	_save_picture("36_how_to_play_stars")  # The Stars lesson.
	current_scene._pager.show_page(7)  # The "Try it!" page.
	await _wait(0.8)  # Let it settle.
	for bubble in current_scene._try_bubbles:  # Find the right bubble ...
		if bubble.value == 4:  # ... 12 ÷ 3 = 4 ...
			current_scene._on_try_tapped(bubble)  # ... and tap it.
	await _wait(0.6)  # Let it sparkle.
	_save_picture("37_how_to_play_try_it")  # The practice item answered right.
	await _shot("settings_screen", "04_settings")  # Settings.
	await _capture_words(save, game)  # Episode 1, Division Words, played first, as a new learner would (D-038).
	await _shot("episode_select", "05_episode_select")  # Division Words passed, Easy Facts open, Episodes 3-5 locked.
	game.episode = 1  # Episode 1 chosen.
	await _shot("difficulty_select", "06_difficulty_select")  # Medium and Hard locked.
	game.difficulty = 0  # Easy chosen (0 = Difficulty.Kind.EASY).
	await _shot("level_select", "07_level_select")  # Levels 1-3 open, 4-5 locked.
	game.level = 3  # Level 3 chosen.
	await _shot("play_screen", "08_play")  # An item waiting for a tap.
	var play: Node = current_scene  # The Play screen.
	play._on_bubble_tapped(_bubble_with(play, true))  # Tap the correct bubble.
	await _wait(0.35)  # Let the sparkle play.
	_save_picture("09_play_correct")  # Correct-answer feedback.
	await _wait(1.6)  # Next item appears.
	play._on_bubble_tapped(_bubble_with(play, false))  # Tap a wrong bubble.
	await _wait(0.3)  # Let the shake play.
	_save_picture("10_play_wrong")  # Wrong-answer feedback.
	await _wait(1.6)  # The worked solution shows where the bubbles were (D-039).
	_save_picture("48_play_solution")  # The notebook steps after a wrong tap, with "Next".
	play.press_solution_next()  # As if "Next" was tapped.
	await _wait(0.8)  # Next item appears.
	play._time_left = 0.05  # Let the timer run out.
	await _wait(0.4)  # Time-out feedback shows.
	_save_picture("11_play_time_up")  # Time-out with the correct answer shown.
	save.progress.record(1, 0, 3, 2, 214, 58.4)  # Level 3's result, as the Play screen would save it.
	game.last_result = {"correct": 9, "total": 10, "stars": 2, "score": 214, "time": 58.4, "passed": true, "new_best": true, "new_trophies": ["on_a_roll"]}  # A passed play that earned "On a Roll".
	await _shot("level_end", "12_level_end", 3.2)  # Stars filled, "New best!" and the Trophy banner.
	await _capture_medium_and_hard(save, game)  # Medium and Hard screens with 4 bubbles.
	await _capture_episode_two(save, game)  # Episode 2 screens.
	await _capture_episode_three(save, game)  # Episode 3 screens.
	await _capture_episode_four(save, game)  # Episode 4 screens with missing-number items.
	await _capture_division_sign(save, game)  # The ÷ look, with the Vinculum switch off (D-037).
	quit()  # Close when done.


# Saves the item card in the ÷ look and the Settings screen with the Vinculum switch off (D-037).
# Every other picture shows the vinculum, the look a new player starts with. The switch is changed
# only in memory, so the real save file is not written, and it is turned back on at the end.
func _capture_division_sign(save: Node, game: Node) -> void:
	save.settings.vinculum = false  # The ÷ look.
	await _shot("settings_screen", "44_settings_vinculum_off")  # The switch shows OFF.
	game.episode = 1  # Episode 1 chosen.
	game.difficulty = 0  # Easy chosen (0 = Difficulty.Kind.EASY).
	game.level = 3  # Level 3, the same Level as picture 08.
	await _shot("play_screen", "45_play_division_sign")  # "56 ÷ 8" with "= ?" under it.
	var play: Node = current_scene  # The Play screen.
	play._on_bubble_tapped(_bubble_with(play, false))  # Tap a wrong bubble.
	await _wait(1.6)  # The worked solution shows (D-039).
	_save_picture("49_play_solution_text")  # The steps as text lines, with the Vinculum switch off.
	save.settings.vinculum = true  # Back to the vinculum.


# Saves the Episode 2 screens: Episode select with Episode 2 open, its Level select with the
# "Mix 1–5" and "Mix 6–10" cards, and a Play screen of Level 3 (D-011).
# Episode 2 is already open here, because Episode 1 Easy Level 5 was passed for the Medium shots.
func _capture_episode_two(save: Node, game: Node) -> void:
	await _shot("episode_select", "18_episode_select_episode_2_open")  # Episode 2 open, 3 and 4 locked.
	game.episode = 2  # Episode 2 chosen.
	game.difficulty = 0  # Easy chosen (0 = Difficulty.Kind.EASY).
	save.progress.record(2, 0, 1, 3, 240, 47.0)  # Episode 2 Level 1 passed with 3 Stars.
	save.progress.record(2, 0, 2, 2, 205, 58.0)  # Episode 2 Level 2 passed with 2 Stars.
	await _shot("level_select", "19_level_select_episode_2")  # Levels 1-3 open, with their labels.
	game.level = 3  # Level 3 (÷3 and ÷4, answers 1-5) chosen.
	await _shot("play_screen", "20_play_episode_2")  # An Episode 2 item with 3 Easy bubbles.


# Saves the Episode 3 screens (D-012): Episode select with Episode 3 open, its Level select,
# and a Hard Play screen of Level 3 (÷8) with 4 bubbles and look-alike wrong answers.
func _capture_episode_three(save: Node, game: Node) -> void:
	for level: int in range(3, 6):  # Episode 2 Easy Levels 3 to 5 ...
		save.progress.record(2, 0, level, 2, 200, 60.0)  # ... passed (0 = EASY), which opens Episode 3 Easy.
	await _shot("episode_select", "21_episode_select_episode_3_open")  # Episode 3 open, Episode 4 locked.
	game.episode = 3  # Episode 3 chosen.
	game.difficulty = 0  # Easy chosen (0 = Difficulty.Kind.EASY).
	save.progress.record(3, 0, 1, 3, 235, 50.0)  # Episode 3 Level 1 (÷6) passed with 3 Stars.
	save.progress.record(3, 0, 2, 1, 160, 80.0)  # Episode 3 Level 2 (÷7) passed with 1 Star.
	await _shot("level_select", "22_level_select_episode_3")  # Levels 1-3 open: ÷6, ÷7, ÷8; ÷9 and Mix locked.
	for difficulty: int in range(2):  # Easy and then Medium ...
		for level: int in range(1, 6):  # ... Levels 1 to 5 ...
			save.progress.record(3, difficulty, level, 2, 200, 60.0)  # ... passed, which opens Episode 3 Hard.
	save.progress.record(3, 2, 1, 2, 170, 50.0)  # Hard Level 1 passed.
	save.progress.record(3, 2, 2, 2, 170, 50.0)  # Hard Level 2 passed, which opens Hard Level 3.
	game.difficulty = 2  # Hard chosen (2 = Difficulty.Kind.HARD).
	game.level = 3  # Hard Level 3 (÷8) chosen.
	await _shot("play_screen", "23_play_episode_3_hard")  # An Episode 3 item with 4 Hard bubbles and a 7 s timer.


# Saves the Episode 4 screens (D-013): Episode select with every Episode open, its Level select
# with the "÷ ?", "÷ ☐", "☐ ÷", "Mix ☐" and "Mix" cards, an Easy Play screen of Level 2 (missing
# divisor), and a Hard Play screen of Level 3 (missing dividend, with bubbles up to 100).
# Episode 4 is already open here, because every Episode 3 Easy Level was passed for the Hard shot.
func _capture_episode_four(save: Node, game: Node) -> void:
	await _shot("episode_select", "24_episode_select_episode_4_open")  # All four Episodes open.
	game.episode = 4  # Episode 4 chosen.
	game.difficulty = 0  # Easy chosen (0 = Difficulty.Kind.EASY).
	save.progress.record(4, 0, 1, 3, 240, 52.0)  # Episode 4 Level 1 passed with 3 Stars.
	save.progress.record(4, 0, 2, 1, 150, 85.0)  # Episode 4 Level 2 passed with 1 Star.
	await _shot("level_select", "25_level_select_episode_4")  # Levels 1-3 open, with their labels.
	game.level = 2  # Level 2 (missing divisor) chosen.
	await _shot("play_screen", "26_play_episode_4_missing_divisor")  # 56 ÷ ☐ = 7 style item with 3 Easy bubbles.
	for difficulty: int in range(2):  # Easy and then Medium ...
		for level: int in range(1, 6):  # ... Levels 1 to 5 ...
			save.progress.record(4, difficulty, level, 2, 200, 60.0)  # ... passed, which opens Episode 4 Hard.
	save.progress.record(4, 2, 1, 2, 170, 50.0)  # Hard Level 1 passed.
	save.progress.record(4, 2, 2, 2, 170, 50.0)  # Hard Level 2 passed, which opens Hard Level 3.
	game.difficulty = 2  # Hard chosen (2 = Difficulty.Kind.HARD).
	game.level = 3  # Hard Level 3 (missing dividend) chosen.
	await _shot("play_screen", "27_play_episode_4_missing_dividend_hard")  # ☐ ÷ 8 = 7 style item with 4 Hard bubbles.
	current_scene.pause_level()  # As if the learner left the app (D-015).
	await _wait(0.4)  # Let the card draw.
	_save_picture("28_play_paused")  # The "Paused" card covering the item, with its four icon buttons (D-040).
	current_scene._pause_card.press("Settings")  # As if Settings was tapped on the card.
	await _wait(0.3)  # Let the switches draw.
	_save_picture("50_play_pause_settings")  # The Settings switches on the "Paused" card.


# Opens Medium and then Hard, as a learner would by passing Easy and Medium Level 5,
# and saves their Difficulty select, Level select and Play screens (4 bubbles).
func _capture_medium_and_hard(save: Node, game: Node) -> void:
	for level in range(3, 6):  # Easy Levels 3 to 5 ...
		save.progress.record(1, 0, level, 2, 200, 60.0)  # ... passed (0 = EASY), which opens Medium.
	save.progress.record(1, 1, 1, 3, 230, 45.0)  # Medium Level 1 passed with 3 Stars.
	save.progress.record(1, 1, 2, 1, 150, 75.0)  # Medium Level 2 passed with 1 Star.
	await _shot("difficulty_select", "13_difficulty_select_medium_open")  # Medium open, Hard locked.
	game.difficulty = 1  # Medium chosen (1 = Difficulty.Kind.MEDIUM).
	await _shot("level_select", "14_level_select_medium")  # Medium Levels 1-3 open.
	game.level = 3  # Medium Level 3 (÷5) chosen.
	await _shot("play_screen", "15_play_medium")  # 4 bubbles with near wrong answers, 10 s timer.
	for level in range(3, 6):  # Medium Levels 3 to 5 ...
		save.progress.record(1, 1, level, 2, 180, 70.0)  # ... passed (1 = MEDIUM), which opens Hard.
	save.progress.record(1, 2, 1, 2, 170, 50.0)  # Hard Level 1 passed with 2 Stars.
	game.difficulty = 2  # Hard chosen (2 = Difficulty.Kind.HARD).
	await _shot("level_select", "16_level_select_hard")  # Hard Levels 1-2 open.
	game.level = 2  # Hard Level 2 (÷2) chosen.
	await _shot("play_screen", "17_play_hard")  # 4 bubbles with look-alike wrong answers, 7 s timer.


# Saves the Division Words Episode screens (D-036, D-038): Words select with Medium and Hard locked,
# an Easy question, a wrong tap with the right answer shown, the end of a passed play with its Trophy,
# a Hard question, and the "Are you ready?" card after the last Words Level is passed.
# A passed Words play saves at once, so saves go to a scratch file here and the real save is never written.
func _capture_words(save: Node, game: Node) -> void:
	var real_store: RefCounted = save._store  # The real save file, put back at the end.
	var scratch := "user://capture_words.cfg"  # A scratch save file for this part only.
	save._store = load("res://scripts/rules/save_store.gd").new(scratch)  # Saves go to the scratch file.
	game.episode = 0  # The Division Words Episode, saved as 0 and shown as Episode 1 (D-038).
	game.difficulty = 0  # Easy (0 = Difficulty.Kind.EASY).
	await _shot("words_select", "42_words_select")  # Words Easy open; Medium and Hard locked.
	await _shot("words_screen", "39_words_easy")  # The first Easy question with 3 answer buttons.
	current_scene.pause_level()  # As if the Pause button was tapped (D-040).
	await _wait(0.4)  # Let the card draw.
	_save_picture("51_words_paused")  # The "Paused" card on a Words Level.
	current_scene.resume_level()  # Back to the question.
	await _wait(0.2)  # Let it show again.
	var words: Node = current_scene  # The Words screen.
	words._on_answer(_choice_with(words, false))  # Tap a wrong answer.
	await _wait(0.4)  # Let the shake play.
	_save_picture("40_words_wrong")  # Red for the tap, green for the right answer.
	await _wait(1.8)  # The next question appears.
	for i in range(4):  # The other four questions ...
		words._on_answer(_choice_with(words, true))  # ... answered right,
		await _wait(1.3)  # ... each followed by the next.
	await _wait(1.4)  # Let the tick and the Trophy banner pop in.
	_save_picture("41_words_end")  # "Words passed!" with 4 of 5 right and the Word Starter Trophy.
	save.record_words(1, 5)  # Words Medium passed with 5 of 5 (1 = MEDIUM), which opens Words Hard.
	game.difficulty = 2  # Hard (2 = Difficulty.Kind.HARD).
	await _shot("words_screen", "43_words_hard")  # A Hard question with 4 number answers.
	words = current_scene  # The Hard Words screen.
	for i in range(5):  # All five Hard questions ...
		words._on_answer(_choice_with(words, true))  # ... answered right,
		await _wait(1.3)  # ... each followed by the next.
	await _wait(2.4)  # Let the end show, then the "Are you ready?" card pop in.
	_save_picture("46_words_ready")  # The card with "I'm ready!" and "Not yet".
	words._hide_ready_card()  # As if "Not yet" was tapped.
	await _wait(0.5)  # Let it redraw.
	_save_picture("47_words_next_episode")  # The end of Words Hard with "Next Episode".
	game.episode = 1  # Easy Facts, saved as 1 and shown as Episode 2, for the next shots.
	game.difficulty = 0  # Back to Easy for the next shots.
	save._store = real_store  # The real save file again.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch))  # Remove the scratch file.


# Finds an answer button on the Words screen: the right one, or a wrong one.
func _choice_with(words: Node, right: bool) -> Button:
	var answer: String = words._run.current().answer  # The right answer now.
	for button: Button in words._buttons:  # Look at each button ...
		if (button.text == answer) == right:  # ... right or wrong as asked ...
			return button  # ... and return it.
	return null  # Not found (should not happen).


# Opens a screen, waits for it to settle, and saves its picture.
func _shot(screen: String, file_name: String, settle: float = 1.3) -> void:
	change_scene_to_file(SCREEN % screen)  # Open the screen.
	await _wait(settle)  # Let pop-in animations finish.
	_save_picture(file_name)  # Save the picture.


# Waits for some seconds.
func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout  # A one-time timer.


# Saves what the window shows now as a PNG.
func _save_picture(file_name: String) -> void:
	var image := root.get_texture().get_image()  # The drawn window.
	var path := OUT_DIR + file_name + ".png"  # File path.
	image.save_png(path)  # Save it.
	print("saved ", path, " ", image.get_size())  # Report it.


# Finds a bubble on the Play screen: the correct one, or a wrong one.
func _bubble_with(play: Node, correct: bool) -> Node:
	var answer: int = play._item.correct_answer()  # The right number now.
	for bubble in play._bubbles:  # Look at each bubble ...
		if (bubble.value == answer) == correct:  # ... right or wrong as asked ...
			return bubble  # ... and return it.
	return null  # Not found (should not happen).
