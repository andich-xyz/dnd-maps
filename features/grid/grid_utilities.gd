class_name GridUtilities


static  func position_to_addres_2d(position: Vector2, cell_size: float) -> Vector2i:
 return Vector2i(position / cell_size)


static func addres_to_position_2d(addres: Vector2i, cell_size: float) -> Vector2:
 return addres * cell_size



static  func position_to_addres_3d(position: Vector3, cell_size: float) -> Vector2i:
 return Vector2i(floori(position.x / cell_size), floori(position.z / cell_size))


static func addres_to_position_3d(addres: Vector2, cell_size: float) -> Vector3:
 return Vector3(addres.x, 0.0, addres.y) * cell_size
