extends RefCounted
static func value(p: Dictionary, faith: int) -> float:
	if not p.has("beliefs"):
		p.beliefs = [0.0,0.0,0.0,0.0,0.0]
		var old: int = int(p.get("faith",-1))
		if old >= 0 and old < 5: p.beliefs[old] = float(p.get("faith_strength",1.0))
	return float(p.beliefs[faith]) if faith >= 0 and faith < 5 else 0.0

static func change(p: Dictionary, faith: int, delta: float) -> void:
	var before: float = value(p,faith)
	p.beliefs[faith] = clampf(before+delta,0.0,1.0)

static func employer(p: Dictionary) -> int:
	return int(p.get("religious_employer",p.get("faith",-1)))
