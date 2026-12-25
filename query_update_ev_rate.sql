UPDATE vehicle_types
SET hourly_rate = 65.00
WHERE type_id = 4;

SELECT type_id, type_name, hourly_rate FROM vehicle_types WHERE type_id = 4;
