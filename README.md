# Inorbit Mall Parking Management System — SQL & Relational Database Design

A normalized relational database (`MySQL 8.0 / InnoDB`) designed to manage multi-floor parking operations at **Inorbit Mall, Hyderabad**. This project demonstrates schema design, 3NF normalization, constraints, indexing, CRUD operations, joins, aggregations, subqueries, and ACID-compliant transactions.

**Author:** Gollapalli Anil Kumar  
**Institution:** Vignan's Institute of Information Technology, Visakhapatnam  
**Email:** anilgollapalli21@gmail.com  
**GitHub:** [anilgollapalli12](https://github.com/anilgollapalli12)  
**Date:** December 25, 2026  

---

## 1. Application Domain & Business Rules

1. Each **vehicle type** (`Bike`, `Car`, `SUV`, `EVCar`) has a unique name and a strictly positive hourly rate.
2. Each **vehicle** is identified by a unique `plate_number` and belongs to one `vehicle_type`.
3. Each **parking slot** is identified by a unique `slot_code` (e.g., `F2-EV1`), sits on a valid floor (`-2` to `5`), supports one primary vehicle type, indicates EV charger availability (`has_ev_charger`), and tracks status (`AVAILABLE`, `OCCUPIED`, `MAINTENANCE`).
4. A **vehicle** can generate multiple **parking tickets** over time, and each **parking slot** can be assigned to multiple tickets historically; each ticket tracks a single entry-to-exit session.
5. Every **parking ticket** begins with status `ACTIVE` and `exit_time = NULL`, then transitions to `PAID` or `CANCELLED`.
6. Each **parking ticket** can have at most one settled **payment** (`1:1` relationship enforced via `UNIQUE` on `payments.ticket_id`).
7. Exiting a vehicle (closing the ticket, freeing the slot, and recording the payment) executes atomically inside a single database transaction.

---

## 2. Entity-Relationship (ER) Diagram

* `vehicle_types` **1 : N** `vehicles`
* `vehicle_types` **1 : N** `parking_slots`
* `vehicles` **1 : N** `parking_tickets`
* `parking_slots` **1 : N** `parking_tickets`
* `parking_tickets` **1 : 1** `payments`

![Inorbit Mall Parking ER Diagram](er_diagram.png)

---

## 3. Normalization (1NF → 2NF → 3NF)

* **First Normal Form (1NF):** All attributes hold atomic values with no repeating groups or comma-separated lists. Historical sessions are stored as separate rows in `parking_tickets`.
* **Second Normal Form (2NF):** All non-key columns depend on the full primary key of their table. Every table uses a single-column surrogate primary key (`type_id`, `vehicle_id`, `slot_id`, `ticket_id`, `payment_id`), eliminating partial dependencies.
* **Third Normal Form (3NF):** All transitive dependencies are removed. Tariff details (`hourly_rate`, `description`) live only in `vehicle_types`, and slot details (`floor_number`, `has_ev_charger`) live only in `parking_slots`, preventing update, insertion, and deletion anomalies.

---

## 4. Schema Summary & Constraints

| Table | Primary Key | Foreign Keys | Key Constraints |
| :--- | :--- | :--- | :--- |
| **`vehicle_types`** | `type_id` | — | `type_name` `UNIQUE NOT NULL`; `CHECK (hourly_rate > 0)` |
| **`vehicles`** | `vehicle_id` | `type_id` → `vehicle_types` | `plate_number` `UNIQUE NOT NULL`; `ON DELETE RESTRICT` |
| **`parking_slots`** | `slot_id` | `type_id` → `vehicle_types` | `slot_code` `UNIQUE NOT NULL`; `CHECK (floor_number BETWEEN -2 AND 5)`; `CHECK` on `status` |
| **`parking_tickets`** | `ticket_id` | `vehicle_id` → `vehicles`, `slot_id` → `parking_slots` | `CHECK` on `status` (`ACTIVE`, `PAID`, `CANCELLED`) |
| **`payments`** | `payment_id` | `ticket_id` → `parking_tickets` (`UNIQUE`) | `CHECK (amount_paid > 0)`; `CHECK` on `payment_method` |

---

## 5. Indexing Strategy

* `idx_slots_type_status` on `parking_slots(type_id, status)` — Speeds up finding available bays by vehicle type on entry.
* `idx_tickets_vehicle_status` on `parking_tickets(vehicle_id, status)` — Optimizes active-ticket and unpaid-vehicle lookups.
* `idx_tickets_slot` on `parking_tickets(slot_id)` — Accelerates slot occupancy history joins.

---

## 6. Repository Structure

```text
inorbit-parking-sql-db/
├── README.md
├── er_diagram.png
├── 01_schema_and_seed.sql
├── 02_query_read_available_slots.sql
├── 03_query_update_ev_rate.sql
├── 04_query_delete_cancelled_tickets.sql
├── 05_query_inner_join_active_vehicles.sql
├── 06_query_left_join_unpaid_vehicles.sql
├── 07_query_aggregation_revenue_by_type.sql
├── 08_query_subquery_above_avg_fee.sql
├── 09_query_transaction_vehicle_exit.sql
└── screenshots/
    ├── query1_available_slots.png
    ├── query2_update_ev_rate.png
    ├── query3_delete_cancelled.png
    ├── query4_active_vehicles.png
    ├── query5_unpaid_vehicles.png
    ├── query6_revenue_by_type.png
    ├── query7_above_avg_fee.png
    └── query8_transaction_exit.png
