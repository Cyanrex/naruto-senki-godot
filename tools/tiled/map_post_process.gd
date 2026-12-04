@tool
extends RefCounted

const HELPER_NODES := ["object", "meta"]

func _post_process(base_node: Node2D) -> Node2D:
	var out := Node2D.new()
	out.name = base_node.name

	for child in base_node.get_children():
		if child is TileMap:
			var layer := _to_tilemap_layer(child)
			out.add_child(layer)
			layer.owner = out
		elif child is Node2D and HELPER_NODES.has(str(child.name)):
			continue
		else:
			base_node.remove_child(child)
			out.add_child(child)
			_set_owner_recursive(child, out)

	return out

func _to_tilemap_layer(tm: TileMap) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = tm.name
	layer.tile_set = tm.tile_set
	layer.texture_filter = tm.texture_filter
	layer.modulate = tm.modulate
	layer.visible = tm.visible
	layer.position = tm.position
	layer.z_index = tm.z_index
	layer.y_sort_enabled = tm.y_sort_enabled
	for i in tm.get_layers_count():
		for cell in tm.get_used_cells(i):
			layer.set_cell(
				cell,
				tm.get_cell_source_id(i, cell),
				tm.get_cell_atlas_coords(i, cell),
				tm.get_cell_alternative_tile(i, cell))
	return layer

func _set_owner_recursive(node: Node, owner_node: Node) -> void:
	node.owner = owner_node
	for child in node.get_children():
		_set_owner_recursive(child, owner_node)
