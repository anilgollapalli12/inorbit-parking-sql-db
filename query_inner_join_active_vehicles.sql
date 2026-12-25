SELECT 
    pt.ticket_id,
    v.plate_number,
    v.owner_name,
    vt.type_name,
    ps.slot_code,
    ps.floor_number,
    pt.entry_time,
    pt.status
FROM parking_tickets pt
INNER JOIN vehicles v ON pt.vehicle_id = v.vehicle_id
INNER JOIN vehicle_types vt ON v.type_id = vt.type_id
INNER JOIN parking_slots ps ON pt.slot_id = ps.slot_id
WHERE pt.status = 'ACTIVE'
ORDER BY pt.entry_time ASC;
