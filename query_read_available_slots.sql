SELECT ps.slot_code, ps.floor_number, vt.type_name, vt.hourly_rate, ps.has_ev_charger
FROM parking_slots ps
INNER JOIN vehicle_types vt ON ps.type_id = vt.type_id
WHERE ps.status = 'AVAILABLE'
ORDER BY ps.floor_number, ps.slot_code;
