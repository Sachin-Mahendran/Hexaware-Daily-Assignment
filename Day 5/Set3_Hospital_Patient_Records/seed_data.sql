USE hospital_records;

INSERT INTO patients (patient_name, address, phone) VALUES
('Arun Kumar', '12 Lake Road, Madurai', '8222220001'),
('Bala Raj', '24 Park Street, Chennai', '8222220002'),
('Charan Das', '8 Temple Road, Coimbatore', '8222220003'),
('Divya S', '15 Main Road, Salem', '8222220004'),
('Ezhil M', '6 Gandhi Street, Trichy', '8222220005'),
('Farah A', '18 Market Road, Erode', '8222220006'),
('Gokul P', '21 River Street, Madurai', '8222220007'),
('Hari V', '4 School Road, Chennai', '8222220008'),
('Indu R', '9 Garden Street, Salem', '8222220009'),
('Jeeva K', '30 Hill Road, Trichy', '8222220010');

INSERT INTO departments (department_name) VALUES
('Cardiology'), ('Neurology'), ('Orthopaedics'), ('Paediatrics'), ('Dermatology'),
('ENT'), ('General Medicine'), ('Dental'), ('Ophthalmology'), ('Emergency');

INSERT INTO doctors (doctor_name, department_id) VALUES
('Dr. Anand',1), ('Dr. Banu',2), ('Dr. Charan',3), ('Dr. Deepa',4),
('Dr. Eshwar',5), ('Dr. Farah',6), ('Dr. Gopi',7), ('Dr. Hema',8),
('Dr. Imran',9), ('Dr. Jaya',10);

INSERT INTO visits
(patient_id, doctor_id, visit_date, diagnosis, prescription) VALUES
(1,1,'2026-12-01','Blood pressure check','Regular monitoring'),
(2,2,'2026-12-02','Headache','Rest and review'),
(3,3,'2026-11-10','Knee pain','Basic exercises'),
(4,4,'2026-11-12','Seasonal fever','Fluids and rest'),
(5,5,'2026-10-15','Skin irritation','Apply prescribed cream'),
(6,6,'2026-10-18','Ear discomfort','Follow-up if needed'),
(7,7,'2026-12-05','General check-up','Healthy diet'),
(8,8,'2026-11-20','Tooth pain','Dental review'),
(9,9,'2026-10-25','Eye strain','Eye rest'),
(10,10,'2026-12-10','Minor injury','Wound care');

INSERT INTO billing (visit_id, bill_amount, bill_status) VALUES
(1,500.00,'PAID'), (2,450.00,'OPEN'), (3,700.00,'PAID'),
(4,350.00,'OPEN'), (5,600.00,'PENDING'), (6,400.00,'PAID'),
(7,300.00,'OPEN'), (8,800.00,'PAID'), (9,550.00,'PENDING'),
(10,650.00,'OPEN');
