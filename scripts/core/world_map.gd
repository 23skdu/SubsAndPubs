class_name WorldMap
extends RefCounted

var nodes: Dictionary = {}
var edges: Dictionary = {}

func add_node(id: StringName, data: Dictionary = {}) -> void:
	nodes[id] = data

func add_edge(a: StringName, b: StringName, edge_cost: int = 1) -> void:
	if not edges.has(a):
		edges[a] = {}
	edges[a][b] = edge_cost
	if not edges.has(b):
		edges[b] = {}
	edges[b][a] = edge_cost

func neighbors(id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	if edges.has(id):
		for k in edges[id].keys():
			result.append(k)
	return result

func cost(a: StringName, b: StringName) -> int:
	if edges.has(a) and edges[a].has(b):
		return int(edges[a][b])
	return -1

func has_node(id: StringName) -> bool:
	return nodes.has(id)
