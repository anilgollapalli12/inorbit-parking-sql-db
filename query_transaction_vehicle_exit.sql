START TRANSACTION;

-- 1. Close Rohan Verma's active Bike ticket (ticket_id = 3)
UPDATE parking_tickets
SET exit_time = '2026-12-25 12:30:00',
    status = 'PAID'
WHERE ticket_id = 3 AND status = 'ACTIVE';

-- 2. Free slot F1-B01 (slot_id = 1)
UPDATE parking_slots
SET status = 'AVAILABLE'
WHERE slot_id = 1;

-- 3. Record payment (2 hours * 20.00 = 40.00)
INSERT INTO payments (ticket_id, amount_paid, payment_method, paid_at)
VALUES (3, 40.00, 'UPI', '2026-12-25 12:30:00');

COMMIT;

-- Verify the atomic exit succeeded
SELECT pt.ticket_id, v.plate_number, ps.slot_code, ps.status AS slot_status, pt.status AS ticket_status, pay.amount_paid
FROM parking_tickets pt
JOIN vehicles v ON pt.vehicle_id = v.vehicle_id
JOIN parking_slots ps ON pt.slot_id = ps.slot_id
JOIN payments pay ON pt.ticket_id = pay.ticket_id
WHERE pt.ticket_id = 3;
