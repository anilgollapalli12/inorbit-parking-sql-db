SELECT v.plate_number, v.owner_name, vt.type_name
FROM vehicles v
INNER JOIN vehicle_types vt ON v.type_id = vt.type_id
LEFT JOIN parking_tickets pt ON v.vehicle_id = pt.vehicle_id AND pt.status = 'PAID'
WHERE pt.ticket_id IS NULL;
