SELECT pay.payment_id, v.plate_number, pay.amount_paid, pay.payment_method
FROM payments pay
INNER JOIN parking_tickets pt ON pay.ticket_id = pt.ticket_id
INNER JOIN vehicles v ON pt.vehicle_id = v.vehicle_id
WHERE pay.amount_paid > (
    SELECT AVG(amount_paid) FROM payments
);
