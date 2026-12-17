# Reads and writes the save file on the device: Settings switches and each Level's bests (D-010).
# The file is a Godot ConfigFile, plain text in sections, at user://save.cfg. There is no cloud save.
class_name SaveStore  # Lets the Save autoload and tests use SaveStore.
extends RefCounted  # A light object that frees itself when no longer used.

const DEFAULT_PATH := "user://save.cfg"  # The real save file (user:// is the app's own folder).
const SETTINGS_SECTION := "settings"  # Section name for the Settings switches.
const META_SECTION := "meta"  # Section name for facts about the file itself.
const RECORDS_SECTION := "records"  # Section name for the game records and earned Trophies (D-023).
const PROFILE_SECTION := "profile"  # Section name for the Nickname and the Buddy (D-030).
const WORDS_SECTION := "words"  # Section name for the Words Levels of the Division Words Episode (D-036, D-038).
const VERSION := 6  # Save layout version: 2 added the records, 3 the profile and Trophy dates, 4 the facts for the new Trophies and the Featured Trophy, 5 the Words Levels, 6 the most right answers in each Words Level. Older files still load.

var path: String  # Which file this store reads and writes.


# Makes a store for one file. Tests pass their own path so they never touch the real save.
func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path  # Remember the file.


# Returns the Settings a new player starts with: music, sound effects, vibration, the vinculum
# and "Show solution" all on. An older save without "vinculum" or "solution" keeps this default
# when it loads (D-037, D-039).
static func default_settings() -> Dictionary:
	return {"music": true, "sfx": true, "vibration": true, "vinculum": true, "solution": true}  # Everything on at first, "Show solution" too (D-039).


# Writes all bests, Settings and (when given) the game records and the Profile to the file.
# Returns OK, or an error code if writing failed.
func save(progress: Progress, settings: Dictionary, records: Records = null, profile: Profile = null) -> Error:
	var config := ConfigFile.new()  # An empty file in memory.
	config.set_value(META_SECTION, "version", VERSION)  # Mark which save layout this is.
	if profile != null:  # A Profile was given ...
		config.set_value(PROFILE_SECTION, "nickname", profile.nickname)  # ... the Nickname,
		config.set_value(PROFILE_SECTION, "buddy", profile.buddy)  # ... the Buddy,
		config.set_value(PROFILE_SECTION, "featured", profile.featured)  # ... and the Featured Trophy (D-031).
	if records != null:  # Records were given ...
		config.set_value(RECORDS_SECTION, "levels_played", records.levels_played)  # ... Levels played,
		config.set_value(RECORDS_SECTION, "correct_total", records.correct_total)  # ... correct answers,
		config.set_value(RECORDS_SECTION, "best_streak", records.best_streak)  # ... best streak,
		config.set_value(RECORDS_SECTION, "seconds_played", records.seconds_played)  # ... time played,
		config.set_value(RECORDS_SECTION, "trophies", records.trophies)  # ... the Trophies earned,
		config.set_value(RECORDS_SECTION, "trophy_dates", records.trophy_dates)  # ... the day each was earned (D-030),
		config.set_value(RECORDS_SECTION, "failed_levels", records.failed_levels)  # ... Levels not passed yet (D-031),
		config.set_value(RECORDS_SECTION, "comebacks", records.comebacks)  # ... comebacks,
		config.set_value(RECORDS_SECTION, "days_played", records.days_played)  # ... days played,
		config.set_value(RECORDS_SECTION, "last_day", records.last_day)  # ... the last day,
		config.set_value(RECORDS_SECTION, "run_streak", records.run_streak)  # ... the carried streak,
		config.set_value(RECORDS_SECTION, "best_run_streak", records.best_run_streak)  # ... and the longest one.
	for key in settings:  # Each Setting ...
		config.set_value(SETTINGS_SECTION, key, settings[key])  # ... goes into the settings section.
	for words_key in progress.words_best:  # Each played Words Level (D-038) ...
		config.set_value(WORDS_SECTION, words_key, int(progress.words_best[words_key]))  # ... keeps its most right answers.
	for level_key in progress.bests:  # Each played Level ...
		var best: Dictionary = progress.bests[level_key]  # ... has its bests ...
		config.set_value(level_key, "stars", best.stars)  # ... best Stars,
		config.set_value(level_key, "score", best.score)  # ... best score,
		config.set_value(level_key, "time", best.time)  # ... and best time.
	return config.save(path)  # Write the file to the device.


# Reads the file into the given progress, settings and (when given) records and Profile.
# A missing or broken file keeps the defaults.
func load_into(progress: Progress, settings: Dictionary, records: Records = null, profile: Profile = null) -> void:
	var config := ConfigFile.new()  # An empty file in memory.
	if config.load(path) != OK:  # No save yet, or it could not be read ...
		return  # ... so keep the defaults.
	for section in config.get_sections():  # Each section in the file.
		if section == META_SECTION:  # Facts about the file, not game data ...
			continue  # ... so skip it (older versions need no update step).
		if section == PROFILE_SECTION:  # The Nickname and the Buddy, not a Level ...
			if profile != null:  # ... read them when asked,
				profile.nickname = Profile.clean(str(config.get_value(section, "nickname", "")))  # ... the Nickname, with only allowed characters,
				var buddy := str(config.get_value(section, "buddy", Profile.BOTH))  # ... and the Buddy,
				profile.buddy = buddy if Profile.BUDDIES.has(buddy) else Profile.BOTH  # ... or Both if it is not a known Buddy,
				profile.featured = str(config.get_value(section, "featured", ""))  # ... and the Featured Trophy, none in older files (D-031).
			continue  # Never read it as a Level's bests.
		if section == RECORDS_SECTION:  # The game records, not a Level ...
			if records != null:  # ... read them when asked,
				records.levels_played = int(config.get_value(section, "levels_played", 0))  # ... Levels played,
				records.correct_total = int(config.get_value(section, "correct_total", 0))  # ... correct answers,
				records.best_streak = int(config.get_value(section, "best_streak", 0))  # ... best streak,
				records.seconds_played = float(config.get_value(section, "seconds_played", 0.0))  # ... time played,
				records.trophies.assign(config.get_value(section, "trophies", []))  # ... the Trophies earned,
				records.trophy_dates = config.get_value(section, "trophy_dates", {})  # ... their days, none in older files (D-030),
				records.failed_levels.assign(config.get_value(section, "failed_levels", []))  # ... Levels not passed yet (D-031),
				records.comebacks = int(config.get_value(section, "comebacks", 0))  # ... comebacks,
				records.days_played = int(config.get_value(section, "days_played", 0))  # ... days played,
				records.last_day = str(config.get_value(section, "last_day", ""))  # ... the last day,
				records.run_streak = int(config.get_value(section, "run_streak", 0))  # ... the carried streak,
				records.best_run_streak = int(config.get_value(section, "best_run_streak", 0))  # ... and the longest one.
			continue  # Never read it as a Level's bests.
		if section == WORDS_SECTION:  # The Words Levels, not a Level's bests (D-038) ...
			for words_key in config.get_section_keys(section):  # ... each one ...
				var value: Variant = config.get_value(section, words_key, 0)  # ... its saved value:
				if value is bool:  # A version 5 file kept only "passed" ...
					value = WordsQuestions.PASS_MARK if value else 0  # ... so a pass counts as 4 right.
				progress.words_best[words_key] = int(value)  # Keep the most right answers.
			continue  # Never read it as a Level's bests.
		if section == SETTINGS_SECTION:  # The Settings section ...
			for key in settings:  # ... sets each known switch,
				settings[key] = bool(config.get_value(section, key, settings[key]))  # ... keeping the default if missing.
		else:  # Any other section is one Level's bests.
			progress.bests[section] = {  # Store them under the Level key.
				"stars": int(config.get_value(section, "stars", 0)),  # Best Stars, or 0.
				"score": int(config.get_value(section, "score", 0)),  # Best score, or 0.
				"time": float(config.get_value(section, "time", Progress.NO_TIME)),  # Best time, or none.
			}  # End of the list.
