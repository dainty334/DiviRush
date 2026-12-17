# Each Level's best results, and which Episodes, Difficulties and Levels are open (D-008, D-010).
# Openness is worked out from the best Stars, so the save file only needs the bests.
class_name Progress  # Lets the menus, Level end screen and tests use Progress.
extends RefCounted  # A light object that frees itself when no longer used.

const EPISODE_COUNT := 4  # DiviRush has four Episodes (D-008).
const LEVEL_COUNT := 5  # Each Difficulty has five Levels (D-008).
const NO_TIME := -1.0  # Means "no best time yet".
const MAX_STARS := EPISODE_COUNT * 3 * LEVEL_COUNT * 3  # 4 Episodes x 3 Difficulties x 5 Levels x 3 Stars = 180 (D-017).
const LEVEL_TOTAL := EPISODE_COUNT * 3 * LEVEL_COUNT  # 4 Episodes x 3 Difficulties x 5 Levels = 60 Levels (D-022).

var bests: Dictionary = {}  # Level key -> { stars, score, time }.
var words_best: Dictionary = {}  # Difficulty key ("easy", "medium", "hard") -> the most right answers in its Words Level (D-038).
const WORDS_EPISODE := 0  # The Division Words Episode's number inside the game. It is shown as Episode 1 (D-038).


# Returns the Episode number shown on screen. The Division Words Episode comes first, so the fact
# Episodes, saved as 1 to 4 since before it existed, are shown as Episodes 2 to 5 (D-038).
static func shown_number(episode: int) -> int:
	return episode + 1  # Words (0) shows as 1; Easy Facts (1) shows as 2, and so on.


# Returns true when a Words Level can be played: Easy at the start, Medium after Words Easy is
# passed, and Hard after Words Medium is passed (D-038).
func is_words_open(difficulty: int) -> bool:
	match difficulty:  # Each Difficulty has its own rule.
		Difficulty.Kind.EASY:  # Easy ...
			return true  # ... is open from the first play.
		Difficulty.Kind.MEDIUM:  # Medium ...
			return is_words_passed(Difficulty.Kind.EASY)  # ... after Words Easy.
		Difficulty.Kind.HARD:  # Hard ...
			return is_words_passed(Difficulty.Kind.MEDIUM)  # ... after Words Medium.
	return false  # Any other value is not a Difficulty.


# Returns the most right answers in one Difficulty's Words Level (0 if never played).
func words_best_of(difficulty: int) -> int:
	return int(words_best.get(Difficulty.key_of(difficulty), 0))  # 0 until played.


# Returns true once a Difficulty's Words Level has been passed (4 of 5 right).
func is_words_passed(difficulty: int) -> bool:
	return words_best_of(difficulty) >= WordsQuestions.PASS_MARK  # 4 or 5 right.


# Returns how many of the three Words Levels have been passed (0 to 3), for the Episode card.
func words_passed_count() -> int:
	var count := 0  # Passes so far.
	for difficulty: int in Difficulty.Kind.values():  # Easy, Medium and Hard ...
		if is_words_passed(difficulty):  # ... passed?
			count += 1  # Count it.
	return count  # Hand back the count.


# Returns true once all three Words Levels are passed, which opens Easy Facts (D-038).
func all_words_passed() -> bool:
	return words_passed_count() == Difficulty.Kind.size()  # Easy, Medium and Hard all passed.


# Keeps a Words play's right answers when they beat the best. It gives no Stars, so the Star and
# Level counts stay the same (D-038). Called at the end of every Words play.
func record_words(difficulty: int, correct: int) -> void:
	if correct > words_best_of(difficulty):  # A new best ...
		words_best[Difficulty.key_of(difficulty)] = correct  # ... is kept.


# Returns the save key for one Level, for example "e1_easy_l3".
static func level_key(episode: int, difficulty: int, level: int) -> String:
	return "e%d_%s_l%d" % [episode, Difficulty.key_of(difficulty), level]  # Episode, Difficulty, Level.


# Returns a Level's bests. A Level never played gives 0 Stars, 0 points and no time.
func best(episode: int, difficulty: int, level: int) -> Dictionary:
	var empty := {"stars": 0, "score": 0, "time": NO_TIME}  # Values for a Level never played.
	var stored: Dictionary = bests.get(level_key(episode, difficulty, level), empty)  # The saved bests, or the empty ones.
	return stored.duplicate()  # A copy, so a caller cannot change the saved bests by mistake.


# Returns true when the Level has been passed at least once.
func is_passed(episode: int, difficulty: int, level: int) -> bool:
	return best(episode, difficulty, level).stars >= 1  # Passed means at least one Star.


# Returns the best Stars added up over the 5 Levels of one Difficulty (0 to 15).
# Shown on the Episode and Difficulty select cards.
func stars_in(episode: int, difficulty: int) -> int:
	var total := 0  # Running total.
	for level in range(1, LEVEL_COUNT + 1):  # Levels 1 to 5 ...
		total += best(episode, difficulty, level).stars  # ... add each Level's best Stars.
	return total  # Hand back the total.


# Returns the best Stars added up over every Level of every Episode and Difficulty (0 to 180).
# Shown in the Star pill on the Main menu (D-017).
func total_stars() -> int:
	var total := 0  # Running total.
	for episode in range(1, EPISODE_COUNT + 1):  # Episodes 1 to 4 ...
		for difficulty: int in Difficulty.Kind.values():  # ... Easy, Medium and Hard ...
			total += stars_in(episode, difficulty)  # ... add each Difficulty's Stars.
	return total  # Hand back the total.


# Returns how many Levels have been passed, over every Episode and Difficulty (0 to 60).
# Shown on the Main menu progress card and on My Records (D-022, D-023).
func levels_passed() -> int:
	var count := 0  # Running count.
	for episode in range(1, EPISODE_COUNT + 1):  # Episodes 1 to 4 ...
		for difficulty: int in Difficulty.Kind.values():  # ... Easy, Medium and Hard ...
			for level in range(1, LEVEL_COUNT + 1):  # ... Levels 1 to 5 ...
				if is_passed(episode, difficulty, level):  # ... passed?
					count += 1  # Count it.
	return count  # Hand back the count.


# Returns true when an Episode can be chosen: its Easy is open.
func is_episode_open(episode: int) -> bool:
	return is_difficulty_open(episode, Difficulty.Kind.EASY)  # An Episode opens with its Easy.


# Returns true when a Difficulty inside an Episode is open (D-008 unlock rules).
func is_difficulty_open(episode: int, difficulty: int) -> bool:
	if episode < 1 or episode > EPISODE_COUNT:  # No such Episode ...
		return false  # ... is never open.
	match difficulty:  # Each Difficulty has its own rule.
		Difficulty.Kind.EASY:  # Easy opens ...
			if episode == 1:  # ... in Easy Facts, after all three Words Levels (D-038),
				return all_words_passed() or _has_played(1)  # ... or when an older save already played it, so no Level is lost.
			return is_passed(episode - 1, Difficulty.Kind.EASY, LEVEL_COUNT)  # ... and in later Episodes, after the last Episode's Easy Level 5.
		Difficulty.Kind.MEDIUM:  # Medium opens ...
			return is_passed(episode, Difficulty.Kind.EASY, LEVEL_COUNT)  # ... after this Episode's Easy Level 5.
		Difficulty.Kind.HARD:  # Hard opens ...
			return is_passed(episode, Difficulty.Kind.MEDIUM, LEVEL_COUNT)  # ... after this Episode's Medium Level 5.
	return false  # Any other value is not a Difficulty.


# Returns true when any Level of an Episode has a saved best, that is it was played before.
func _has_played(episode: int) -> bool:
	for key: String in bests:  # Each saved Level ...
		if key.begins_with("e%d_" % episode):  # ... of this Episode ...
			return true  # ... means it was played.
	return false  # None played.


# Returns true when a Level can be played (D-008).
func is_level_open(episode: int, difficulty: int, level: int) -> bool:
	if level < 1 or level > LEVEL_COUNT:  # No such Level ...
		return false  # ... is never open.
	if not is_difficulty_open(episode, difficulty):  # A locked Difficulty ...
		return false  # ... keeps all its Levels locked.
	return level == 1 or is_passed(episode, difficulty, level - 1)  # Level 1 is open; others need the one before passed.


# Saves one finished play's results if they beat the bests. Called at Level end.
# Returns { new_stars, new_score, new_time } so the screen can show "New best!".
func record(episode: int, difficulty: int, level: int, stars: int, score: int, time: float) -> Dictionary:
	var old := best(episode, difficulty, level)  # The bests before this play.
	var new_stars: bool = stars > old.stars  # More Stars than before?
	var new_score: bool = score > old.score  # More points than before?
	var new_time: bool = stars >= 1 and (old.time == NO_TIME or time < old.time)  # A faster passed play (D-010)?
	bests[level_key(episode, difficulty, level)] = {  # Store the combined bests.
		"stars": stars if new_stars else old.stars,  # Keep the higher Stars.
		"score": score if new_score else old.score,  # Keep the higher score.
		"time": time if new_time else old.time,  # Keep the shorter passed time.
	}  # End of the list.
	return {"new_stars": new_stars, "new_score": new_score, "new_time": new_time}  # Which bests are new.
