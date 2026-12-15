extends RefCounted
## Two-finger pinch on a touch screen (2026-12-15). The views feed it their input
## events and zoom by the factor it returns; while two fingers are down, one-finger
## dragging and tapping are suspended. A trackpad pinch (magnify gesture) also works.

var points: Dictionary = {} # finger index -> position
var last_distance: float = 0.0
var used: bool = false # a pinch happened since the first finger went down

func active() -> bool:
	return points.size() >= 2

func feed(event: InputEvent) -> float:
	if event is InputEventMagnifyGesture:
		return event.factor
	if event is InputEventScreenTouch:
		if event.pressed:
			if points.is_empty(): used = false
			points[event.index] = event.position
		else:
			points.erase(event.index)
		last_distance = spread()
		if active(): used = true
		return 1.0
	if event is InputEventScreenDrag and points.has(event.index):
		points[event.index] = event.position
		if active():
			var now := spread()
			var factor: float = now/last_distance if last_distance > 4.0 else 1.0
			last_distance = now
			return clampf(factor,0.8,1.25)
	return 1.0

func spread() -> float:
	if points.size() < 2:
		return 0.0
	var values: Array = points.values()
	return (values[0] as Vector2).distance_to(values[1])
