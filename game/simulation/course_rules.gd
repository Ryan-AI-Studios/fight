extends RefCounted

enum Boundary { OFF, CHECKPOINT, ELIMINATION }
enum Outcome { CONTINUE, TIME_ONLY, RESPAWN, ELIMINATED }
const RESPAWN_TICKS := 120
const OFFSCREEN_TICKS := 180
const GRAB_PROTECTION_TICKS := 120
const TICKET_TICKS := 60

static func adjusted_ticks(elapsed: int, penalty: int, tickets: int, time_trial: bool) -> int:
	var bonus := 0 if time_trial else tickets * TICKET_TICKS
	return maxi(0, elapsed + penalty - bonus)

static func can_grab(ticks_since_release: int) -> bool:
	return ticks_since_release < 0 or ticks_since_release >= GRAB_PROTECTION_TICKS

static func start() -> Dictionary:
	return {"penalty": 0, "incident": false, "wait": 0, "out": false}

# Resolve one racer at one simulation tick. The course supplies the trailing
# threshold and contact events independently of the camera.
static func step(previous: Dictionary, behind: bool, fell: bool, caught: bool,
		boundary: Boundary) -> Dictionary:
	var state := previous.duplicate()
	var outcome := Outcome.CONTINUE
	var at_boundary := caught and boundary != Boundary.OFF
	var incident := behind or fell or at_boundary
	if state.out:
		return {"next": state, "outcome": outcome}
	if state.wait > 0:
		state.wait -= 1
	elif not state.incident:
		if at_boundary and boundary == Boundary.ELIMINATION:
			state.out = true
			outcome = Outcome.ELIMINATED
		elif behind:
			state.penalty += OFFSCREEN_TICKS
			outcome = Outcome.TIME_ONLY
		elif fell or at_boundary:
			state.wait = RESPAWN_TICKS
			outcome = Outcome.RESPAWN
	state.incident = incident
	return {"next": state, "outcome": outcome}
