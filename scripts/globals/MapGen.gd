extends Node


func _empty_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for y in size.y:
		map.append([])
		map[y].resize(size.x)
		for x in size.x:
			map[y][x] = 0
	return map

func _random(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	for y in size.y:
		for x in size.x:
			if randf() < 0.8:
				map[y][x] = 1
	return map
	
func _get_random_free_cell(map: Array[Array]) -> Vector2i:
	var free_cells: Array[Vector2i] = []
	for y in map.size():
		for x in map[y].size():
			if map[y][x] == 1: free_cells.append(Vector2i(x, y))
	if free_cells.size(): return free_cells.pick_random()
	else: return Vector2i(-1, -1)


var neighbours: Array[Vector2i] = [
	Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)
]

func _decorate(map: Array[Array], decorate_chance: float) -> Array[Array]:
	for y in range(1, map.size()-1):
		for x in range(1, map[0].size()-1):
			if map[y][x] == 0: continue
			var pos = Vector2i(x, y)
			var count: int = 0
			for nb in neighbours:
				var nb_pos = pos + nb
				if map[nb_pos.x][nb_pos.y] > 0: count += 1
			if count == neighbours.size() and randf() < decorate_chance:
				map[pos.y][pos.x] = 2
	return map

func _find(parent: Array[int], i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i

func _kruskal(size: Vector2i, corridor: int = 1) -> Array[Array]:
	var map: Array[Array] = _empty_map(size)
	var step: int = corridor + 1
	var cells := Vector2i((size.x - 1) / step, (size.y - 1) / step)
	if cells.x <= 0 or cells.y <= 0: return map
	var parent: Array[int] = []
	parent.resize(cells.x * cells.y)
	for i in parent.size():
		parent[i] = i
	var edges: Array[Array] = []
	for cy in cells.y:
		for cx in cells.x:
			var origin := Vector2i(1 + cx * step, 1 + cy * step)
			for dy in corridor:
				for dx in corridor:
					map[origin.y + dy][origin.x + dx] = 1
			if cx + 1 < cells.x: edges.append([Vector2i(cx, cy), Vector2i(cx + 1, cy)])
			if cy + 1 < cells.y: edges.append([Vector2i(cx, cy), Vector2i(cx, cy + 1)])
	edges.shuffle()
	for edge in edges:
		var a: Vector2i = edge[0]
		var b: Vector2i = edge[1]
		var ra := _find(parent, a.y * cells.x + a.x)
		var rb := _find(parent, b.y * cells.x + b.x)
		if ra == rb: continue
		parent[ra] = rb
		var origin := Vector2i(1 + a.x * step, 1 + a.y * step)
		var dir := b - a
		for i in corridor:
			var pos := origin + dir * corridor + Vector2i(dir.y, dir.x) * i
			map[pos.y][pos.x] = 1
	return map
