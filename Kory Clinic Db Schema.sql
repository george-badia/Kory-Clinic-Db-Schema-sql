-- KORY FAMILY HOSPITAL - Clinic Booking System Schema
-- File: kory_clinic_db_schema.sql
-- Charset and collation chosen for wide Unicode support

DROP DATABASE IF EXISTS kory_clinic_db;
CREATE DATABASE kory_clinic_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE kory_clinic_db;

-- --------------------------------------------------
-- Departments (One department has many doctors) 
-- --------------------------------------------------
CREATE TABLE departments (
  department_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Doctors
-- Each doctor belongs to one department (one-to-many)
-- --------------------------------------------------
CREATE TABLE doctors (
  doctor_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  email VARCHAR(150) UNIQUE,
  phone VARCHAR(30),
  department_id INT,
  hire_date DATE,
  is_active TINYINT(1) DEFAULT 1,
  FOREIGN KEY (department_id) REFERENCES departments(department_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Patients
-- --------------------------------------------------
CREATE TABLE patients (
  patient_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  date_of_birth DATE,
  gender ENUM('Male','Female','Other') DEFAULT 'Other',
  phone VARCHAR(30),
  email VARCHAR(150),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Patient Profiles (One-to-one with patients)
-- Demonstrates a one-to-one relationship: patient_id is both PK and FK
-- --------------------------------------------------
CREATE TABLE patient_profiles (
  patient_id INT PRIMARY KEY,
  medical_record_number VARCHAR(50) NOT NULL UNIQUE,
  address VARCHAR(255),
  emergency_contact_name VARCHAR(100),
  emergency_contact_phone VARCHAR(30),
  allergies TEXT,
  chronic_conditions TEXT,
  FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Specialties (e.g., Pediatrics, Surgery)
-- --------------------------------------------------
CREATE TABLE specialties (
  specialty_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Doctor <-> Specialty (Many-to-Many)
-- A doctor can have many specialties and a specialty can belong to many doctors
-- --------------------------------------------------
CREATE TABLE doctor_specialties (
  doctor_id INT NOT NULL,
  specialty_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialty_id),
  FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Services (treatments or consultation types)
-- --------------------------------------------------
CREATE TABLE services (
  service_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Appointments
-- Each appointment references one patient and (optionally) one doctor
-- This demonstrates one-to-many relationships: patient -> appointments and doctor -> appointments
-- --------------------------------------------------
CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id INT NOT NULL,
  doctor_id INT,
  appointment_datetime DATETIME NOT NULL,
  duration_minutes SMALLINT DEFAULT 30,
  status ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Appointment <-> Service (Many-to-Many)
-- An appointment can include multiple services, and a service can appear in multiple appointments
-- --------------------------------------------------
CREATE TABLE appointment_services (
  appointment_id INT NOT NULL,
  service_id INT NOT NULL,
  quantity SMALLINT DEFAULT 1,
  PRIMARY KEY (appointment_id, service_id),
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (service_id) REFERENCES services(service_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Medications
-- --------------------------------------------------
CREATE TABLE medications (
  medication_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  dosage_form VARCHAR(100),
  notes TEXT
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Prescriptions (one per appointment typically, but system allows many)
-- --------------------------------------------------
CREATE TABLE prescriptions (
  prescription_id INT AUTO_INCREMENT PRIMARY KEY,
  appointment_id INT NOT NULL,
  prescribed_by INT NOT NULL, -- doctor_id
  issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  instructions TEXT,
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (prescribed_by) REFERENCES doctors(doctor_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Prescription <-> Medication (Many-to-Many)
-- --------------------------------------------------
CREATE TABLE prescription_medications (
  prescription_id INT NOT NULL,
  medication_id INT NOT NULL,
  dosage VARCHAR(100),
  frequency VARCHAR(100),
  duration_days INT,
  PRIMARY KEY (prescription_id, medication_id),
  FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (medication_id) REFERENCES medications(medication_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- --------------------------------------------------
-- Audit / Users table (optional)
-- --------------------------------------------------
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(150),
  role ENUM('Admin','Reception','Doctor','Pharmacist','Nurse','Patient') DEFAULT 'Patient',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Link doctors to user accounts optionally (one-to-one)
ALTER TABLE doctors
  ADD COLUMN user_id INT UNIQUE,
  ADD CONSTRAINT fk_doctor_user FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

-- --------------------------------------------------
-- Indexes to speed up common lookups
-- --------------------------------------------------
CREATE INDEX idx_appointments_patient ON appointments(patient_id);
CREATE INDEX idx_appointments_doctor ON appointments(doctor_id);
CREATE INDEX idx_appointments_datetime ON appointments(appointment_datetime);

-- --------------------------------------------------
-- Notes on relationships included in this schema:
--  * One-to-one: patients <-> patient_profiles (patient_id is PK in patient_profiles)
--  * One-to-many: departments -> doctors; patients -> appointments; doctors -> appointments
--  * Many-to-many: doctors <-> specialties via doctor_specialties; appointments <-> services via appointment_services; prescriptions <-> medications via prescription_medications
-- --------------------------------------------------

-- End of schema
