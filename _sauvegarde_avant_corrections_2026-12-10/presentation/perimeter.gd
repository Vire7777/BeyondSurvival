extends RefCounted
## Shared, monotone silhouette for legacy layouts. No navigation or state writes.
static func cells(map: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	var n: int = int(map.get("size",0))
	if n <= 0:
		return result
	var left: Array[int] = []
	var right: Array[int] = []
	for y in range(n):
		var lo: int = n
		var hi: int = -1
		for x in range(n):
			if str(map.tiles[y][x]) != "outside":
				lo = mini(lo,x)
				hi = maxi(hi,x)
		left.append(lo)
		right.append(hi)
	# Close recesses while retaining the actual gate, all parcels and all roads.
	# From top/bottom toward the middle, each side may only extend outward.
	var mid: int = n/2
	for y in range(1,mid+1):
		if right[y] >= 0 and right[y-1] >= 0:
			left[y] = mini(left[y],left[y-1])
			right[y] = maxi(right[y],right[y-1])
	for y in range(n-2,mid-1,-1):
		if right[y] >= 0 and right[y+1] >= 0:
			left[y] = mini(left[y],left[y+1])
			right[y] = maxi(right[y],right[y+1])
	# Long straight flanks at the central six rows, no alternating U shapes.
	var start: int = maxi(1,mid-4)
	var finish: int = mini(n-2,mid+4)
	var min_left: int = n
	var max_right: int = -1
	for y in range(start,finish+1):
		min_left = mini(min_left,left[y])
		max_right = maxi(max_right,right[y])
	for y in range(start,finish+1):
		if right[y] >= 0:
			left[y] = min_left
			right[y] = max_right
	for y in range(n):
		for x in range(left[y],right[y]+1):
			result[Vector2i(x,y)] = true
	return result
