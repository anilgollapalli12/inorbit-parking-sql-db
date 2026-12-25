CREATE TABLE vehicle_types (
    type_id     INT AUTO_INCREMENT PRIMARY KEY,
    type_name   VARCHAR(30) NOT NULL UNIQUE,
    hourly_rate DECIMAL(8, 2) NOT NULL CHECK (hourly_rate > 0),
    description VARCHAR(120)
) ENGINE=InnoDB;

CREATE TABLE vehicles (
    vehicle_id    INT AUTO_INCREMENT PRIMARY KEY,
    plate_number  VARCHAR(20) NOT NULL UNIQUE,
    owner_name    VARCHAR(100) NOT NULL,
    phone         VARCHAR(20),
    type_id       INT NOT NULL,
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (type_id) REFERENCES vehicle_types(type_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE parking_slots (
    slot_id        INT AUTO_INCREMENT PRIMARY KEY,
    floor_number   INT NOT NULL CHECK (floor_number >= -2 AND floor_number <= 5),
    slot_code      VARCHAR(15) NOT NULL UNIQUE,
    type_id        INT NOT NULL,
    has_ev_charger BOOLEAN NOT NULL DEFAULT FALSE,
    status         VARCHAR(15) NOT NULL DEFAULT 'AVAILABLE'
                   CHECK (status IN ('AVAILABLE', 'OCCUPIED', 'MAINTENANCE')),
    FOREIGN KEY (type_id) REFERENCES vehicle_types(type_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE parking_tickets (
    ticket_id  INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    slot_id    INT NOT NULL,
    entry_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    exit_time  TIMESTAMP NULL,
    status     VARCHAR(15) NOT NULL DEFAULT 'ACTIVE'
               CHECK (status IN ('ACTIVE', 'PAID', 'CANCELLED')),
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
        ON DELETE RESTRICT,
    FOREIGN KEY (slot_id) REFERENCES parking_slots(slot_id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    ticket_id      INT NOT NULL UNIQUE,
    amount_paid    DECIMAL(10, 2) NOT NULL CHECK (amount_paid > 0),
    payment_method VARCHAR(20) NOT NULL
                   CHECK (payment_method IN ('UPI', 'CARD', 'FASTAG', 'CASH')),
    paid_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id) REFERENCES parking_tickets(ticket_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_slots_type_status ON parking_slots(type_id, status);
CREATE INDEX idx_tickets_vehicle_status ON parking_tickets(vehicle_id, status);
CREATE INDEX idx_tickets_slot ON parking_tickets(slot_id);

INSERT INTO vehicle_types (type_name, hourly_rate, description) VALUES
('Bike',  20.00, 'Two-wheeler standard slot'),
('Car',   50.00, 'Sedan / Hatchback standard slot'),
('SUV',   70.00, 'Large SUV bay'),
('EVCar', 60.00, 'Electric vehicle bay with charging access');

INSERT INTO vehicles (plate_number, owner_name, phone, type_id) VALUES
('TS09AB1234', 'Anil Kumar',    '9876543210', 2),
('TS09EV9999', 'Priya Reddy',   '9123456780', 4),
('TS07XY4567', 'Rohan Verma',   '9988776655', 1),
('AP31CD7890', 'Suresh Nair',   '9848012345', 3),
('TS08KL5555', 'Meena Rao',     '9000112233', 2);

INSERT INTO parking_slots (floor_number, slot_code, type_id, has_ev_charger, status) VALUES
(1, 'F1-B01', 1, FALSE, 'OCCUPIED'),
(1, 'F1-B02', 1, FALSE, 'AVAILABLE'),
(2, 'F2-C01', 2, FALSE, 'AVAILABLE'),
(2, 'F2-C02', 2, FALSE, 'OCCUPIED'),
(2, 'F2-EV1', 4, TRUE,  'OCCUPIED'),
(3, 'F3-S01', 3, FALSE, 'AVAILABLE');

INSERT INTO parking_tickets (vehicle_id, slot_id, entry_time, exit_time, status) VALUES
(1, 3, '2026-12-25 09:00:00', '2026-12-25 12:00:00', 'PAID'),
(2, 5, '2026-12-25 10:00:00', NULL,                  'ACTIVE'),
(3, 1, '2026-12-25 10:30:00', NULL,                  'ACTIVE'),
(5, 4, '2026-12-25 08:30:00', '2026-12-25 10:30:00', 'PAID'),
(4, 6, '2026-12-25 07:00:00', '2026-12-25 11:00:00', 'PAID');

INSERT INTO payments (ticket_id, amount_paid, payment_method, paid_at) VALUES
(1, 150.00, 'UPI',    '2026-12-25 12:00:00'),
(4, 100.00, 'FASTAG', '2026-12-25 10:30:00'),
(5, 280.00, 'CARD',   '2026-12-25 11:00:00');
