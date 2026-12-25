SELECT 
    vt.type_name,
    COUNT(pay.payment_id) AS total_paid_tickets,
    SUM(pay.amount_paid) AS total_revenue
FROM vehicle_types vt
INNER JOIN vehicles v ON vt.type_id = v.type_id
INNER JOIN parking_tickets pt ON v.vehicle_id = pt.vehicle_id
INNER JOIN payments pay ON pt.ticket_id = pay.ticket_id
GROUP BY vt.type_name
HAVING SUM(pay.amount_paid) >= 100
ORDER BY total_revenue DESC;
