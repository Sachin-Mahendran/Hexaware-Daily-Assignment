USE bank_branch_accounts;

INSERT INTO customers (customer_name, address, phone) VALUES
('Arun Kumar', '12 Lake Road, Madurai', '8000000001'),
('Bala Raj', '24 Park Street, Chennai', '8000000002'),
('Charan Das', '8 Temple Road, Coimbatore', '8000000003'),
('Divya S', '15 Main Road, Salem', '8000000004'),
('Ezhil M', '6 Gandhi Street, Trichy', '8000000005'),
('Farah A', '18 Market Road, Erode', '8000000006'),
('Gokul P', '21 River Street, Madurai', '8000000007'),
('Hari V', '4 School Road, Chennai', '8000000008'),
('Indu R', '9 Garden Street, Salem', '8000000009'),
('Jeeva K', '30 Hill Road, Trichy', '8000000010');

INSERT INTO branches (branch_name, branch_city, branch_code) VALUES
('Madurai Main', 'Madurai', 'BR001'),
('Chennai Central', 'Chennai', 'BR002'),
('Coimbatore Main', 'Coimbatore', 'BR003'),
('Salem Main', 'Salem', 'BR004'),
('Trichy Main', 'Trichy', 'BR005'),
('Erode Main', 'Erode', 'BR006'),
('Madurai East', 'Madurai', 'BR007'),
('Chennai South', 'Chennai', 'BR008'),
('Salem East', 'Salem', 'BR009'),
('Trichy West', 'Trichy', 'BR010');

INSERT INTO relationship_managers (manager_name, manager_phone) VALUES
('Manoj R', '8111110001'), ('Nila S', '8111110002'),
('Kavin T', '8111110003'), ('Priya M', '8111110004'),
('Ravi K', '8111110005'), ('Sana A', '8111110006'),
('Vijay P', '8111110007'), ('Meena R', '8111110008'),
('Arun S', '8111110009'), ('Karthik V', '8111110010');

INSERT INTO branch_managers (branch_id, manager_id) VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),(7,7),(8,8),(9,9),(10,10);

INSERT INTO accounts
(account_number, customer_id, branch_id, manager_id, account_type, balance, opened_date) VALUES
('ACC1001',1,1,1,'SAVINGS',25000.00,'2026-07-05'),
('ACC1002',2,2,2,'CURRENT',75000.00,'2026-07-12'),
('ACC1003',3,3,3,'SAVINGS',18000.00,'2026-07-20'),
('ACC1004',4,4,4,'SALARY',32000.00,'2026-08-02'),
('ACC1005',5,5,5,'SAVINGS',54000.00,'2026-08-10'),
('ACC1006',6,6,6,'CURRENT',90000.00,'2026-08-18'),
('ACC1007',7,7,7,'SALARY',28000.00,'2026-09-01'),
('ACC1008',8,8,8,'SAVINGS',41000.00,'2026-09-08'),
('ACC1009',9,9,9,'CURRENT',120000.00,'2026-09-15'),
('ACC1010',10,10,10,'SAVINGS',15000.00,'2026-09-20');
