extends RefCounted

# Only apply confirmed game results. The session routes them to the correct set.
enum Result { FIRST, SECOND, DRAW }
enum Phase { SELECT, REPLAY, FIRST_WINS, SECOND_WINS, DRAW }
enum Connection { PAUSE, RESUME, FORFEIT }
const RECONNECT_MS := 30000
const DAY_SECONDS := 86400
const RESTRICTIONS := [0, 300, 900, 3600, 21600, DAY_SECONDS]

static func matchmaking_rating(account: int, fighter: int) -> float:
	return (7 * account + 3 * fighter) / 10.0

static func placement_target(returning: bool) -> int:
	return 5 if returning else 10

static func counts_for_placement(state: Dictionary, verified_failure: bool) -> bool:
	return complete(state) and not verified_failure

# Issue once per confirmed disconnect forfeit. The account history maps
# unique set IDs to eligible forfeit times, excluding verified outages.
static func restriction_seconds(prior: Dictionary, now: int, outage: bool) -> int:
	if outage:
		return 0
	var recent := 0
	for timestamp in prior.values():
		if timestamp > now - DAY_SECONDS and timestamp <= now:
			recent += 1
	return RESTRICTIONS[mini(recent, RESTRICTIONS.size() - 1)]

static func start() -> Dictionary:
	return {"first": 0, "second": 0, "game": 1, "phase": Phase.SELECT,
			"reconnects": [false, false], "paused_player": -1, "rematch": false}

static func complete(state: Dictionary) -> bool:
	return state.phase in [Phase.FIRST_WINS, Phase.SECOND_WINS, Phase.DRAW]

# A replay advances the game number for deduplication. The caller keeps the
# existing stage and fighters for REPLAY, and reopens selection for SELECT.
static func confirm(state: Dictionary, game: int, result: Result) -> Dictionary:
	if complete(state) or state.game != game or state.paused_player != -1:
		return state
	var updated := state.duplicate()
	if result == Result.DRAW:
		updated.phase = Phase.DRAW if state.phase == Phase.REPLAY else Phase.REPLAY
	elif result == Result.FIRST:
		updated.first += 1
		updated.phase = Phase.FIRST_WINS if updated.first == 2 else Phase.SELECT
	else:
		updated.second += 1
		updated.phase = Phase.SECOND_WINS if updated.second == 2 else Phase.SELECT
	if not complete(updated):
		updated.game += 1
	return updated

static func can_rematch(state: Dictionary) -> bool:
	return complete(state) and not state.rematch

static func rematch(state: Dictionary) -> Dictionary:
	assert(can_rematch(state))
	return start().merged({"rematch": true}, true)

# Only confirmed, single-player disconnects enter this flow. The session
# separately handles outages and loss of both connections.
static func disconnect_player(state: Dictionary, player: int) -> Dictionary:
	assert(player in [0, 1])
	if complete(state) or state.paused_player != -1:
		return state
	var updated := state.duplicate(true)
	if state.reconnects[player]:
		updated.phase = Phase.SECOND_WINS if player == 0 else Phase.FIRST_WINS
	else:
		updated.reconnects[player] = true
		updated.paused_player = player
	return updated

static func resolve_pause(state: Dictionary, elapsed_ms: int, returned: bool) -> Dictionary:
	if state.paused_player == -1:
		return state
	var status := reconnect_status(elapsed_ms, returned)
	if status == Connection.PAUSE:
		return state
	var updated := state.duplicate()
	if status == Connection.FORFEIT:
		updated.phase = Phase.SECOND_WINS if state.paused_player == 0 else Phase.FIRST_WINS
	updated.paused_player = -1
	return updated

# Elapsed time continues during the pause, independently of the match clock.
static func reconnect_status(elapsed_ms: int, returned: bool) -> Connection:
	assert(elapsed_ms >= 0)
	if elapsed_ms >= RECONNECT_MS:
		return Connection.FORFEIT
	return Connection.RESUME if returned else Connection.PAUSE
