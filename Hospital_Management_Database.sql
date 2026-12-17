/* Hospital Management & Intelligence System | SQL Server 2017+
   Portfolio rebuild using sample data. Run in a NEW query window in SSMS.
   Creates HospitalManagementPortfolioDB, never drops or overwrites the original.
   If the portfolio database already exists, execution is skipped.
   This is a reproducible demo, not a backup of the live database.
*/
USE master;
GO
IF DB_ID(N'HospitalManagementPortfolioDB') IS NOT NULL
BEGIN
    PRINT 'Portfolio database already exists. No changes will be made.';
    SET NOEXEC ON;
END;
GO
CREATE DATABASE HospitalManagementPortfolioDB;
GO
USE HospitalManagementPortfolioDB;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO

-- PHASE 1: Schema and sample data
CREATE TABLE dbo.Departments
(
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
    IsActive BIT NOT NULL DEFAULT 1
);
CREATE TABLE dbo.Doctors
(
    DoctorID INT PRIMARY KEY IDENTITY(1,1),
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT NOT NULL,
    Specialization VARCHAR(100),
    ConsultationFee DECIMAL(10,2),
    JoiningDate DATE,
    IsActive BIT DEFAULT 1,

    FOREIGN KEY (DepartmentID)
    REFERENCES dbo.Departments(DepartmentID)
);

CREATE TABLE dbo.Patients
(
    PatientID INT PRIMARY KEY IDENTITY(1,1),
    PatientName VARCHAR(100) NOT NULL,
    DateOfBirth DATE,
    Gender VARCHAR(10),
    BloodGroup VARCHAR(5),
    PhoneNumber VARCHAR(15),
    City VARCHAR(100),
    RegistrationDate DATE DEFAULT CAST(GETDATE() AS DATE),
    IsActive BIT DEFAULT 1
);

CREATE TABLE dbo.Appointments
(
    AppointmentID INT PRIMARY KEY IDENTITY(1,1),
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATETIME2 NOT NULL,
    ReasonForVisit VARCHAR(250),
    Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    BookingDate DATETIME2 DEFAULT SYSDATETIME(),

    FOREIGN KEY (PatientID)
    REFERENCES dbo.Patients(PatientID),

    FOREIGN KEY (DoctorID)
    REFERENCES dbo.Doctors(DoctorID),

    CHECK (Status IN
    ('Scheduled', 'Completed', 'Cancelled', 'No Show'))
);

INSERT INTO dbo.Patients
(
    PatientName, DateOfBirth, Gender,
    BloodGroup, PhoneNumber, City,
    RegistrationDate, IsActive
)
VALUES
('Ravi Kumar', '1990-05-12', 'Male', 'O+', NULL, 'Visakhapatnam', '2025-01-05', 1),
('Priya Sharma', '1998-08-21', 'Female', 'A+', NULL, 'Hyderabad', '2025-01-12', 1),
('Suresh Reddy', '1975-03-15', 'Male', 'B+', NULL, 'Vijayawada', '2025-02-08', 1),
('Lakshmi Devi', '1982-11-25', 'Female', 'AB+', NULL, 'Anakapalli', '2025-02-14', 1),
('Arjun Varma', '2000-06-18', 'Male', 'O-', NULL, 'Visakhapatnam', '2025-03-02', 1),
('Anusha Rao', '1996-09-10', 'Female', 'A-', NULL, 'Rajahmundry', '2025-03-15', 1),
('Venkatesh Naidu', '1968-01-20', 'Male', 'B-', NULL, 'Srikakulam', '2025-04-10', 1),
('Swathi Reddy', '1995-04-17', 'Female', 'O+', NULL, 'Visakhapatnam', '2025-04-21', 1),
('Manoj Kumar', '1988-07-13', 'Male', 'AB-', NULL, 'Vizianagaram', '2025-05-05', 1),
('Deepika Rao', '2002-12-08', 'Female', 'B+', NULL, 'Kakinada', '2025-05-16', 1),
('Krishna Prasad', '1972-02-23', 'Male', 'A+', NULL, 'Guntur', '2025-06-11', 1),
('Sandhya Rani', '1985-10-19', 'Female', 'O+', NULL, 'Anakapalli', '2025-06-20', 1),
('Karthik Reddy', '1999-03-28', 'Male', 'B+', NULL, 'Hyderabad', '2025-07-09', 1),
('Meghana Sharma', '2001-05-14', 'Female', 'A+', NULL, 'Visakhapatnam', '2025-07-25', 1),
('Ramesh Babu', '1965-08-30', 'Male', 'O-', NULL, 'Tirupati', '2025-08-12', 1),
('Padma Devi', '1978-06-22', 'Female', 'AB+', NULL, 'Vizianagaram', '2025-09-03', 1),
('Sai Teja', '2003-11-11', 'Male', 'O+', NULL, 'Gajuwaka', '2025-09-18', 1),
('Harika Naidu', '1997-02-16', 'Female', 'B-', NULL, 'Visakhapatnam', '2025-10-07', 1),
('Naveen Kumar', '1992-04-09', 'Male', 'A+', NULL, 'Vijayawada', '2025-11-14', 0),
('Sravani Reddy', '1994-07-27', 'Female', 'B+', NULL, 'Anakapalli', '2025-12-02', 1);

INSERT INTO dbo.Departments (DepartmentName, IsActive) VALUES
('Cardiology', 1),
('Neurology', 1),
('Orthopedics', 1),
('General Medicine', 1),
('Pediatrics', 1),
('Dermatology', 1),
('Gynecology', 1),
('ENT', 1),
('Nephrology', 1),
('Ophthalmology', 1);



INSERT INTO dbo.Doctors
(
    DoctorName,
    DepartmentID,
    Specialization,
    ConsultationFee,
    JoiningDate,
    IsActive
)
SELECT
    V.DoctorName,
    D.DepartmentID,
    V.Specialization,
    V.ConsultationFee,
    V.JoiningDate,
    V.IsActive
FROM
(
    VALUES
    ('Dr. Rajesh Kumar', 'Cardiology', 'Cardiologist', 1200, '2018-05-10', 1),
    ('Dr. Anjali Reddy', 'Cardiology', 'Interventional Cardiologist', 1500, '2019-06-15', 1),
    ('Dr. Suresh Rao', 'Neurology', 'Neurologist', 1100, '2017-03-12', 1),
    ('Dr. Kavitha Sharma', 'Neurology', 'Neurosurgeon', 1800, '2020-08-21', 1),
    ('Dr. Ramesh Naidu', 'Orthopedics', 'Orthopedic Surgeon', 1000, '2016-04-11', 1),
    ('Dr. Priyanka Varma', 'Orthopedics', 'Joint Specialist', 900, '2021-07-14', 1),
    ('Dr. Krishna Prasad', 'General Medicine', 'General Physician', 500, '2015-02-18', 1),
    ('Dr. Sandhya Rao', 'General Medicine', 'Internal Medicine', 600, '2019-09-25', 1),
    ('Dr. Manoj Reddy', 'Pediatrics', 'Pediatrician', 700, '2020-11-09', 1),
    ('Dr. Lakshmi Devi', 'Pediatrics', 'Child Specialist', 800, '2018-12-20', 1),
    ('Dr. Deepak Sharma', 'Dermatology', 'Dermatologist', 800, '2022-05-16', 1),
    ('Dr. Anusha Rani', 'Dermatology', 'Skin Specialist', 900, '2021-06-22', 1),
    ('Dr. Swathi Reddy', 'Gynecology', 'Gynecologist', 1000, '2017-07-19', 1),
    ('Dr. Padma Rao', 'Gynecology', 'Obstetrician', 1200, '2016-09-13', 1),
    ('Dr. Naveen Kumar', 'ENT', 'ENT Specialist', 600, '2020-01-24', 1),
    ('Dr. Harika Naidu', 'ENT', 'ENT Surgeon', 900, '2022-03-10', 1),
    ('Dr. Venkatesh Rao', 'Nephrology', 'Nephrologist', 1400, '2018-08-17', 1),
    ('Dr. Karthik Varma', 'Nephrology', 'Kidney Specialist', 1300, '2021-04-15', 1),
    ('Dr. Meghana Sharma', 'Ophthalmology', 'Ophthalmologist', 700, '2019-10-08', 1),
    ('Dr. Ravi Teja', 'Ophthalmology', 'Eye Surgeon', 1000, '2020-12-12', 0)
) AS V
(
    DoctorName, DepartmentName, Specialization,
    ConsultationFee, JoiningDate, IsActive
)
INNER JOIN dbo.Departments AS D
    ON V.DepartmentName = D.DepartmentName;

SET IDENTITY_INSERT dbo.Appointments ON;

INSERT INTO dbo.Appointments
(
    AppointmentID,
    PatientID,
    DoctorID,
    AppointmentDate,
    ReasonForVisit,
    Status,
    BookingDate
)
SELECT
    V.AppointmentID,
    P.PatientID,
    D.DoctorID,
    V.AppointmentDate,
    V.ReasonForVisit,
    V.Status,
    DATEADD(DAY, -3, CAST(V.AppointmentDate AS DATETIME2))
FROM
(
    VALUES
    (1, 'Ravi Kumar', 'Dr. Rajesh Kumar', '2025-01-15T10:00:00', 'Chest Pain', 'Completed'),
    (2, 'Priya Sharma', 'Dr. Deepak Sharma', '2025-01-25T11:00:00', 'Skin Allergy', 'Completed'),
    (3, 'Suresh Reddy', 'Dr. Ramesh Naidu', '2025-02-18T09:30:00', 'Knee Pain', 'Completed'),
    (4, 'Lakshmi Devi', 'Dr. Krishna Prasad', '2025-02-25T10:30:00', 'Fever', 'Completed'),
    (5, 'Arjun Varma', 'Dr. Suresh Rao', '2025-03-12T12:00:00', 'Headache', 'Completed'),
    (6, 'Anusha Rao', 'Dr. Swathi Reddy', '2025-03-25T11:30:00', 'Routine Checkup', 'Completed'),
    (7, 'Venkatesh Naidu', 'Dr. Venkatesh Rao', '2025-04-20T09:00:00', 'Kidney Checkup', 'Completed'),
    (8, 'Swathi Reddy', 'Dr. Naveen Kumar', '2025-05-02T10:00:00', 'Ear Pain', 'Cancelled'),
    (9, 'Manoj Kumar', 'Dr. Meghana Sharma', '2025-05-15T14:00:00', 'Eye Checkup', 'Completed'),
    (10, 'Deepika Rao', 'Dr. Anusha Rani', '2025-05-26T13:00:00', 'Skin Rash', 'Completed'),
    (11, 'Krishna Prasad', 'Dr. Anjali Reddy', '2025-06-21T10:00:00', 'Cardiac Checkup', 'Completed'),
    (12, 'Sandhya Rani', 'Dr. Sandhya Rao', '2025-06-30T09:30:00', 'Fatigue', 'No Show'),
    (13, 'Karthik Reddy', 'Dr. Priyanka Varma', '2025-07-19T12:30:00', 'Joint Pain', 'Completed'),
    (14, 'Meghana Sharma', 'Dr. Harika Naidu', '2025-08-05T11:00:00', 'Throat Infection', 'Completed'),
    (15, 'Ramesh Babu', 'Dr. Rajesh Kumar', '2025-08-22T10:00:00', 'Blood Pressure Review', 'Completed'),
    (16, 'Padma Devi', 'Dr. Kavitha Sharma', '2025-09-13T14:00:00', 'Neurology Review', 'Completed'),
    (17, 'Sai Teja', 'Dr. Krishna Prasad', '2025-09-28T09:00:00', 'General Checkup', 'Completed'),
    (18, 'Harika Naidu', 'Dr. Deepak Sharma', '2025-10-17T11:00:00', 'Skin Infection', 'Cancelled'),
    (19, 'Naveen Kumar', 'Dr. Karthik Varma', '2025-11-24T10:30:00', 'Kidney Review', 'Completed'),
    (20, 'Sravani Reddy', 'Dr. Swathi Reddy', '2025-12-12T12:00:00', 'Routine Checkup', 'Completed'),
    (21, 'Ravi Kumar', 'Dr. Rajesh Kumar', '2026-02-10T10:00:00', 'Follow-up', 'Completed'),
    (22, 'Priya Sharma', 'Dr. Deepak Sharma', '2026-03-15T11:00:00', 'Follow-up', 'Completed'),
    (23, 'Suresh Reddy', 'Dr. Ramesh Naidu', '2026-04-20T09:00:00', 'Joint Review', 'Completed'),
    (24, 'Lakshmi Devi', 'Dr. Sandhya Rao', '2026-12-20T10:00:00', 'Health Checkup', 'Scheduled'),
    (25, 'Arjun Varma', 'Dr. Suresh Rao', '2026-12-21T11:30:00', 'Follow-up', 'Scheduled'),
    (26, 'Anusha Rao', 'Dr. Padma Rao', '2026-12-22T12:00:00', 'Routine Checkup', 'Scheduled'),
    (27, 'Ramesh Babu', 'Dr. Anjali Reddy', '2026-12-23T10:00:00', 'Cardiac Review', 'Scheduled'),
    (28, 'Swathi Reddy', 'Dr. Naveen Kumar', '2026-12-24T14:00:00', 'ENT Checkup', 'Scheduled')
) AS V
(
    AppointmentID,
    PatientName,
    DoctorName,
    AppointmentDate,
    ReasonForVisit,
    Status
)
INNER JOIN dbo.Patients AS P
    ON V.PatientName = P.PatientName
INNER JOIN dbo.Doctors AS D
    ON V.DoctorName = D.DoctorName;

SET IDENTITY_INSERT dbo.Appointments OFF;

CREATE TABLE dbo.Treatments
(
    TreatmentID INT PRIMARY KEY IDENTITY(1,1),
    AppointmentID INT NOT NULL,
    TreatmentName VARCHAR(150) NOT NULL,
    TreatmentDate DATE NOT NULL,
    TreatmentCost DECIMAL(10,2) NOT NULL,
    Notes VARCHAR(250),

    FOREIGN KEY (AppointmentID)
    REFERENCES dbo.Appointments(AppointmentID),

    CHECK (TreatmentCost >= 0)
);

INSERT INTO dbo.Treatments
(
    AppointmentID,
    TreatmentName,
    TreatmentDate,
    TreatmentCost,
    Notes
)
SELECT
    A.AppointmentID,
    D.Specialization + ' Assessment',
    CAST(A.AppointmentDate AS DATE),

    CASE
        WHEN A.ReasonForVisit = 'Follow-up' THEN 0
        WHEN DP.DepartmentName = 'Cardiology' THEN 2500
        WHEN DP.DepartmentName = 'Neurology' THEN 3000
        WHEN DP.DepartmentName = 'Orthopedics' THEN 1800
        WHEN DP.DepartmentName = 'Nephrology' THEN 3500
        WHEN DP.DepartmentName = 'Dermatology' THEN 1200
        ELSE 500
    END,

    'Sample assessment completed'

FROM dbo.Appointments AS A

INNER JOIN dbo.Doctors AS D
    ON A.DoctorID = D.DoctorID

INNER JOIN dbo.Departments AS DP
    ON D.DepartmentID = DP.DepartmentID

WHERE A.Status = 'Completed';

CREATE TABLE dbo.Billing
(
    BillID INT PRIMARY KEY IDENTITY(1,1),
    AppointmentID INT NOT NULL UNIQUE,
    ConsultationFee DECIMAL(10,2) NOT NULL,
    TreatmentCharges DECIMAL(12,2) NOT NULL,

    TotalAmount AS
        (ConsultationFee + TreatmentCharges) PERSISTED,

    AmountPaid DECIMAL(12,2) NOT NULL DEFAULT 0,

    BalanceAmount AS
        (ConsultationFee + TreatmentCharges - AmountPaid) PERSISTED,

    PaymentStatus AS
    (
        CASE
            WHEN AmountPaid = ConsultationFee + TreatmentCharges
                THEN 'Paid'
            WHEN AmountPaid = 0
                THEN 'Pending'
            ELSE 'Partially Paid'
        END
    ) PERSISTED,

    BillDate DATE NOT NULL,

    FOREIGN KEY (AppointmentID)
        REFERENCES dbo.Appointments(AppointmentID),

    CHECK (ConsultationFee >= 0),
    CHECK (TreatmentCharges >= 0),
    CHECK (AmountPaid >= 0 AND
           AmountPaid <= ConsultationFee + TreatmentCharges)
);

;WITH BillData AS
(
    SELECT
        A.AppointmentID,
        COALESCE(D.ConsultationFee, 0) AS ConsultationFee,
        COALESCE(SUM(T.TreatmentCost), 0) AS TreatmentCharges,
        CAST(A.AppointmentDate AS DATE) AS BillDate

    FROM dbo.Appointments AS A

    INNER JOIN dbo.Doctors AS D
        ON A.DoctorID = D.DoctorID

    LEFT JOIN dbo.Treatments AS T
        ON A.AppointmentID = T.AppointmentID

    WHERE A.Status = 'Completed'

    GROUP BY
        A.AppointmentID,
        D.ConsultationFee,
        A.AppointmentDate
)

INSERT INTO dbo.Billing
(
    AppointmentID,
    ConsultationFee,
    TreatmentCharges,
    AmountPaid,
    BillDate
)
SELECT
    AppointmentID,
    ConsultationFee,
    TreatmentCharges,

    CASE
        WHEN AppointmentID % 5 = 0 THEN 0
        WHEN AppointmentID % 4 = 0
            THEN (ConsultationFee + TreatmentCharges) * 0.5
        ELSE ConsultationFee + TreatmentCharges
    END,

    BillDate

FROM BillData;


GO

/*============================================================
        HOSPITAL MANAGEMENT & INTELLIGENCE SYSTEM
                  Microsoft SQL Server
==============================================================

PHASE 2: ADVANCED SQL ANALYSIS & BUSINESS INTELLIGENCE

Objective:
Transform hospital data into meaningful operational
and financial insights using advanced SQL concepts.

Key Concepts:
    1. Data Validation
    2. Multiple Table Joins
    3. Aggregate Functions
    4. GROUP BY
    5. Common Table Expressions (CTEs)
    6. Window Functions
    7. Doctor Performance Analysis
    8. Financial Analysis and Reporting

============================================================*/

-- 1. Database Record Validation

SELECT 'Departments' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.Departments
UNION ALL
SELECT 'Doctors', COUNT(*) FROM dbo.Doctors
UNION ALL
SELECT 'Patients', COUNT(*) FROM dbo.Patients
UNION ALL
SELECT 'Appointments', COUNT(*) FROM dbo.Appointments
UNION ALL
SELECT 'Treatments', COUNT(*) FROM dbo.Treatments
UNION ALL
SELECT 'Billing', COUNT(*) FROM dbo.Billing;

-- 2. Complete Appointment Report

SELECT
    A.AppointmentID,
    P.PatientName,
    D.DoctorName,
    DP.DepartmentName,
    A.AppointmentDate,
    A.ReasonForVisit,
    A.Status
FROM dbo.Appointments A
INNER JOIN dbo.Patients P
    ON A.PatientID = P.PatientID
INNER JOIN dbo.Doctors D
    ON A.DoctorID = D.DoctorID
INNER JOIN dbo.Departments DP
    ON D.DepartmentID = DP.DepartmentID
ORDER BY A.AppointmentDate;

-- 3. Hospital Financial Summary

SELECT
    COUNT(*) AS TotalBills,
    SUM(TotalAmount) AS TotalBilled,
    SUM(AmountPaid) AS TotalCollected,
    SUM(BalanceAmount) AS OutstandingBalance
FROM dbo.Billing;

-- 4. Department-wise Financial Analysis

SELECT
    DP.DepartmentName,
    COALESCE(SUM(B.TotalAmount), 0) AS TotalBilled,
    COALESCE(SUM(B.AmountPaid), 0) AS TotalCollected
FROM dbo.Departments DP
LEFT JOIN dbo.Doctors D
    ON DP.DepartmentID = D.DepartmentID
LEFT JOIN dbo.Appointments A
    ON D.DoctorID = A.DoctorID
LEFT JOIN dbo.Billing B
    ON A.AppointmentID = B.AppointmentID
GROUP BY DP.DepartmentName
ORDER BY TotalBilled DESC;

-- 5. Repeat Patient Analysis Using CTE

;WITH PatientVisits AS
(
    SELECT
        PatientID,
        COUNT(*) AS TotalVisits
    FROM dbo.Appointments
    WHERE Status = 'Completed'
    GROUP BY PatientID
)
SELECT
    P.PatientName,
    V.TotalVisits
FROM PatientVisits V
INNER JOIN dbo.Patients P
    ON P.PatientID = V.PatientID
WHERE V.TotalVisits > 1
ORDER BY V.TotalVisits DESC;

-- 6. Doctor Performance Using Window Functions

;WITH DoctorPerformance AS
(
    SELECT
        D.DoctorID,
        D.DoctorName,
        COUNT(A.AppointmentID) AS CompletedVisits
    FROM dbo.Doctors D
    LEFT JOIN dbo.Appointments A
        ON D.DoctorID = A.DoctorID
        AND A.Status = 'Completed'
    GROUP BY D.DoctorID, D.DoctorName
)
SELECT
    DoctorName,
    CompletedVisits,
    DENSE_RANK() OVER
    (ORDER BY CompletedVisits DESC) AS DoctorRank
FROM DoctorPerformance
ORDER BY DoctorRank, DoctorName;

-- 7. Monthly Billing and Running Total

;WITH MonthlyBilling AS
(
    SELECT
        DATEFROMPARTS(YEAR(BillDate), MONTH(BillDate), 1)
            AS BillingMonth,
        SUM(TotalAmount) AS MonthlyBilled
    FROM dbo.Billing
    GROUP BY YEAR(BillDate), MONTH(BillDate)
)
SELECT
    BillingMonth,
    MonthlyBilled,
    SUM(MonthlyBilled) OVER
    (
        ORDER BY BillingMonth
        ROWS UNBOUNDED PRECEDING
    ) AS RunningTotal
FROM MonthlyBilling
ORDER BY BillingMonth;
GO

-- PHASE 3: Views and procedures
/* PHASE 3 - NULL HANDLING IN REPORTING VIEW */

CREATE OR ALTER VIEW dbo.vw_PatientAppointmentDetails
AS
SELECT
    A.AppointmentID,
    P.PatientID,
    P.PatientName,
    D.DoctorName,
    DP.DepartmentName,
    A.AppointmentDate,
    A.ReasonForVisit,
    A.Status,

    COALESCE(B.TotalAmount, 0) AS TotalAmount,

    COALESCE(B.AmountPaid, 0) AS AmountPaid,

    COALESCE(B.BalanceAmount, 0) AS BalanceAmount,

    COALESCE(B.PaymentStatus, 'Not Generated')
        AS PaymentStatus

FROM dbo.Appointments A

INNER JOIN dbo.Patients P
    ON A.PatientID = P.PatientID

INNER JOIN dbo.Doctors D
    ON A.DoctorID = D.DoctorID

INNER JOIN dbo.Departments DP
    ON D.DepartmentID = DP.DepartmentID

LEFT JOIN dbo.Billing B
    ON A.AppointmentID = B.AppointmentID;

GO
-- 2. View: Department Financial Summary

CREATE OR ALTER VIEW dbo.vw_DepartmentFinancialSummary
AS
SELECT
    DP.DepartmentID,
    DP.DepartmentName,
    COUNT(B.BillID) AS TotalBills,
    COALESCE(SUM(B.TotalAmount), 0) AS TotalBilled,
    COALESCE(SUM(B.AmountPaid), 0) AS TotalCollected,
    COALESCE(SUM(B.BalanceAmount), 0) AS OutstandingBalance
FROM dbo.Departments DP
LEFT JOIN dbo.Doctors D
    ON DP.DepartmentID = D.DepartmentID
LEFT JOIN dbo.Appointments A
    ON D.DoctorID = A.DoctorID
LEFT JOIN dbo.Billing B
    ON A.AppointmentID = B.AppointmentID
GROUP BY
    DP.DepartmentID,
    DP.DepartmentName;

GO

-- 3. Stored Procedure: Patient History

CREATE OR ALTER PROCEDURE dbo.usp_GetPatientHistory
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM dbo.vw_PatientAppointmentDetails
    WHERE PatientID = @PatientID
    ORDER BY AppointmentDate DESC;
END;

GO

-- 4. Stored Procedure: Outstanding Bills Report

CREATE OR ALTER PROCEDURE dbo.usp_GetOutstandingBills
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        BillID,
        AppointmentID,
        TotalAmount,
        AmountPaid,
        BalanceAmount,
        PaymentStatus
    FROM dbo.Billing
    WHERE BalanceAmount > 0
    ORDER BY BalanceAmount DESC;
END;

GO
-- PHASE 4: Audit triggers and transactions
CREATE TABLE dbo.PatientAudit
(
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT,
    ActionType VARCHAR(20),
    ActionDate DATETIME2 DEFAULT SYSDATETIME(),
    Description VARCHAR(250)
);

GO

CREATE OR ALTER TRIGGER dbo.trg_Patient_Insert
ON dbo.Patients
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.PatientAudit
    (
        PatientID,
        ActionType,
        Description
    )
    SELECT
        PatientID,
        'INSERT',
        'New patient registered'
    FROM inserted;
END;
GO
CREATE OR ALTER TRIGGER dbo.trg_Patient_Update
ON dbo.Patients
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.PatientAudit
    (
        PatientID,
        ActionType,
        Description
    )
    SELECT
        i.PatientID,
        'UPDATE',
        'Patient details updated'
    FROM inserted i;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Patient_Delete
ON dbo.Patients
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.PatientAudit
    (
        PatientID,
        ActionType,
        Description
    )
    SELECT
        PatientID,
        'DELETE',
        'Patient record deleted'
    FROM deleted;
END;
GO

-- Transaction and trigger demonstration: all sample changes rolled back.
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT dbo.Patients (PatientName, City) VALUES ('Demo Patient', 'Visakhapatnam');
    DECLARE @DemoPatientID INT = CONVERT(INT, SCOPE_IDENTITY());
    UPDATE dbo.Patients SET City = 'Hyderabad' WHERE PatientID = @DemoPatientID;
    SAVE TRANSACTION FirstUpdate;
    UPDATE dbo.Patients SET City = 'Vijayawada' WHERE PatientID = @DemoPatientID;
    ROLLBACK TRANSACTION FirstUpdate;
    SELECT * FROM dbo.Patients WHERE PatientID = @DemoPatientID;
    DELETE dbo.Patients WHERE PatientID = @DemoPatientID;
    SELECT * FROM dbo.PatientAudit WHERE PatientID = @DemoPatientID ORDER BY AuditID;
    SELECT XACT_STATE() AS TransactionState;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
-- COMMIT demonstration without changing sample rows.
BEGIN TRANSACTION;
SELECT COUNT(*) AS PatientCount FROM dbo.Patients;
COMMIT TRANSACTION;
GO

-- PHASE 5: Indexes (educational, overlapping indexes retained)
CREATE NONCLUSTERED INDEX IX_Appointments_PatientID
ON dbo.Appointments (PatientID);

CREATE NONCLUSTERED INDEX IX_Appointments_PatientID_Status
ON dbo.Appointments
(
    PatientID,
    Status
);

CREATE NONCLUSTERED INDEX IX_Appointments_Covering
ON dbo.Appointments (PatientID)
INCLUDE (Status, AppointmentDate);

CREATE NONCLUSTERED INDEX IX_Appointments_Completed
ON dbo.Appointments (AppointmentDate)
WHERE Status = 'Completed';

CREATE NONCLUSTERED INDEX IX_Appointments_Status
ON dbo.Appointments (Status)
INCLUDE (PatientID);
GO
SET STATISTICS IO ON;
SELECT AppointmentID, PatientID, Status FROM dbo.Appointments WHERE PatientID = 1;
SET STATISTICS IO OFF;
SELECT * FROM dbo.Appointments WHERE YEAR(AppointmentDate) = 2025;
SELECT * FROM dbo.Appointments WHERE AppointmentDate >= '2025-01-01' AND AppointmentDate < '2026-01-01';
GO
-- PHASE 6: Audit
-- Primary and foreign key health
SELECT OBJECT_NAME(parent_object_id) AS TableName, name, type_desc
FROM sys.key_constraints;
SELECT OBJECT_NAME(parent_object_id) AS ChildTable, name, is_disabled, is_not_trusted
FROM sys.foreign_keys;
SELECT * FROM dbo.vw_PatientAppointmentDetails ORDER BY AppointmentID;
SELECT * FROM dbo.vw_DepartmentFinancialSummary ORDER BY DepartmentID;
EXEC dbo.usp_GetPatientHistory @PatientID = 1;
EXEC dbo.usp_GetPatientHistory @PatientID = 9999;
EXEC dbo.usp_GetOutstandingBills;
SELECT SUM(TotalAmount) AS TotalBilled, SUM(AmountPaid) AS TotalCollected,
       SUM(BalanceAmount) AS OutstandingBalance,
       SUM(TotalAmount)-SUM(AmountPaid)-SUM(BalanceAmount) AS Difference
FROM dbo.Billing;
SELECT AppointmentID, COUNT(*) AS DuplicateCount FROM dbo.vw_PatientAppointmentDetails
GROUP BY AppointmentID HAVING COUNT(*) > 1;
/* PHASE 6 - ORPHAN RECORD AUDIT */

-- 1. Appointments without valid Patients

SELECT A.*
FROM dbo.Appointments A
LEFT JOIN dbo.Patients P
    ON A.PatientID = P.PatientID
WHERE P.PatientID IS NULL;


-- 2. Appointments without valid Doctors

SELECT A.*
FROM dbo.Appointments A
LEFT JOIN dbo.Doctors D
    ON A.DoctorID = D.DoctorID
WHERE D.DoctorID IS NULL;


-- 3. Billing without valid Appointments

SELECT B.*
FROM dbo.Billing B
LEFT JOIN dbo.Appointments A
    ON B.AppointmentID = A.AppointmentID
WHERE A.AppointmentID IS NULL;


-- 4. Treatments without valid Appointments

SELECT T.*
FROM dbo.Treatments T
LEFT JOIN dbo.Appointments A
    ON T.AppointmentID = A.AppointmentID
WHERE A.AppointmentID IS NULL;

/* PHASE 6 - DUPLICATE RECORD AUDIT */

-- 1. Duplicate Patient Names

SELECT
    PatientName,
    COUNT(*) AS DuplicateCount
FROM dbo.Patients
GROUP BY PatientName
HAVING COUNT(*) > 1;


-- 2. Duplicate Doctor Names

SELECT
    DoctorName,
    COUNT(*) AS DuplicateCount
FROM dbo.Doctors
GROUP BY DoctorName
HAVING COUNT(*) > 1;


-- 3. Duplicate Appointment Bookings

SELECT
    PatientID,
    DoctorID,
    AppointmentDate,
    COUNT(*) AS DuplicateCount
FROM dbo.Appointments
GROUP BY
    PatientID,
    DoctorID,
    AppointmentDate
HAVING COUNT(*) > 1;


-- 4. Duplicate Billing Records

SELECT
    AppointmentID,
    COUNT(*) AS DuplicateCount
FROM dbo.Billing
GROUP BY AppointmentID
HAVING COUNT(*) > 1;

/* PHASE 6 - NULL VALUE AUDIT */

SELECT
    'Patients' AS TableName,
    SUM(CASE WHEN PatientName IS NULL THEN 1 ELSE 0 END) AS NullPatientNames,
    SUM(CASE WHEN PhoneNumber IS NULL THEN 1 ELSE 0 END) AS NullPhoneNumbers,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS NullCities
FROM dbo.Patients
;

SELECT
    'Doctors' AS TableName,
    SUM(CASE WHEN DoctorName IS NULL THEN 1 ELSE 0 END) AS NullDoctorNames,
    SUM(CASE WHEN Specialization IS NULL THEN 1 ELSE 0 END) AS NullSpecializations,
    SUM(CASE WHEN ConsultationFee IS NULL THEN 1 ELSE 0 END) AS NullConsultationFees
FROM dbo.Doctors;

/* PHASE 6 - DATA VALIDATION AUDIT */

-- 1. Check invalid appointment statuses

SELECT *
FROM dbo.Appointments
WHERE Status NOT IN
('Scheduled', 'Completed', 'Cancelled', 'No Show');


-- 2. Check negative treatment costs

SELECT *
FROM dbo.Treatments
WHERE TreatmentCost < 0;


-- 3. Check invalid billing amounts

SELECT *
FROM dbo.Billing
WHERE AmountPaid < 0
   OR BalanceAmount < 0
   OR TotalAmount < 0;


-- 4. Check invalid patient genders

SELECT *
FROM dbo.Patients
WHERE Gender NOT IN ('Male', 'Female');


/* PHASE 6 - IDENTITY AUDIT */

SELECT
    OBJECT_NAME(object_id) AS TableName,
    name AS ColumnName,
    seed_value AS SeedValue,
    increment_value AS IncrementValue,
    last_value AS LastGeneratedValue
FROM sys.identity_columns
ORDER BY TableName;
/* PHASE 6 - DEFAULT CONSTRAINT AUDIT */

SELECT
    OBJECT_NAME(parent_object_id) AS TableName,
    name AS DefaultConstraintName,
    OBJECT_NAME(parent_object_id) AS ParentTable,
    COL_NAME(parent_object_id, parent_column_id) AS ColumnName,
    definition AS DefaultValue
FROM sys.default_constraints
WHERE OBJECT_NAME(parent_object_id) IN
(
    'Departments',
    'Doctors',
    'Patients',
    'Appointments',
    'Treatments',
    'Billing',
    'PatientAudit'
)
ORDER BY TableName;

/* PHASE 6 - UNIQUE CONSTRAINT AUDIT */

SELECT
    OBJECT_NAME(uc.parent_object_id) AS TableName,
    uc.name AS UniqueConstraintName,
    COL_NAME(
        uic.object_id,
        uic.column_id
    ) AS ColumnName
FROM sys.key_constraints uc
INNER JOIN sys.index_columns uic
    ON uc.parent_object_id = uic.object_id
    AND uc.unique_index_id = uic.index_id
WHERE uc.type = 'UQ'
AND OBJECT_NAME(uc.parent_object_id) IN
(
    'Departments',
    'Doctors',
    'Patients',
    'Appointments',
    'Treatments',
    'Billing',
    'PatientAudit'
)
AND uic.key_ordinal > 0
ORDER BY TableName;

/* PHASE 6 - CHECK CONSTRAINT AUDIT */

SELECT
    OBJECT_NAME(parent_object_id) AS TableName,
    name AS ConstraintName,
    definition AS BusinessRule,
    is_disabled AS IsDisabled,
    is_not_trusted AS IsNotTrusted
FROM sys.check_constraints
WHERE OBJECT_NAME(parent_object_id) IN
(
    'Departments',
    'Doctors',
    'Patients',
    'Appointments',
    'Treatments',
    'Billing',
    'PatientAudit'
)
ORDER BY TableName;


/* PHASE 6 - COMPLETE INDEX AUDIT */

SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    i.is_unique AS IsUnique,
    i.is_primary_key AS IsPrimaryKey,
    i.is_disabled AS IsDisabled,
    i.has_filter AS HasFilter
FROM sys.indexes i
WHERE i.object_id IN
(
    OBJECT_ID('dbo.Departments'),
    OBJECT_ID('dbo.Doctors'),
    OBJECT_ID('dbo.Patients'),
    OBJECT_ID('dbo.Appointments'),
    OBJECT_ID('dbo.Treatments'),
    OBJECT_ID('dbo.Billing')
)
AND i.name IS NOT NULL
ORDER BY TableName, IndexName;

/* PHASE 6 - DETAILED INDEX STRUCTURE */

SELECT
    t.name AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    c.name AS ColumnName,
    ic.key_ordinal AS KeyOrdinal,
    ic.is_included_column AS IsIncludedColumn
FROM sys.indexes i

INNER JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id

INNER JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id

INNER JOIN sys.tables t
    ON i.object_id = t.object_id

WHERE t.name = 'Appointments'
AND i.name IS NOT NULL

ORDER BY
    i.name,
    ic.key_ordinal,
    ic.index_column_id;

    
-- Optional diagnostic (requires appropriate server/database permissions):
-- /* PHASE 6 - INDEX USAGE AUDIT */
-- 
-- SELECT
--     OBJECT_NAME(i.object_id) AS TableName,
--     i.name AS IndexName,
--     COALESCE(s.user_seeks, 0) AS UserSeeks,
--     COALESCE(s.user_scans, 0) AS UserScans,
--     COALESCE(s.user_lookups, 0) AS UserLookups,
--     COALESCE(s.user_updates, 0) AS UserUpdates
-- FROM sys.indexes i
-- 
-- LEFT JOIN sys.dm_db_index_usage_stats s
--     ON i.object_id = s.object_id
--     AND i.index_id = s.index_id
--     AND s.database_id = DB_ID()
-- 
-- WHERE i.object_id = OBJECT_ID('dbo.Appointments')
-- AND i.index_id > 0
-- 
-- ORDER BY i.name;
-- 
-- 
/* PHASE 6 - FILTERED INDEX VERIFICATION */

SELECT
    name AS IndexName,
    type_desc AS IndexType,
    has_filter AS HasFilter,
    filter_definition AS FilterCondition
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.Appointments')
AND name = 'IX_Appointments_Completed';

/* PHASE 6 - INDEX REDUNDANCY ANALYSIS */

SELECT
    i.name AS IndexName,
    STRING_AGG(
        CASE
            WHEN ic.is_included_column = 0
            THEN c.name
        END, ', '
    ) AS KeyColumns,

    STRING_AGG(
        CASE
            WHEN ic.is_included_column = 1
            THEN c.name
        END, ', '
    ) AS IncludedColumns

FROM sys.indexes i

INNER JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id

INNER JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id

WHERE i.object_id = OBJECT_ID('dbo.Appointments')
AND i.index_id > 0

GROUP BY i.name
ORDER BY i.name;


-- Optional diagnostic (requires appropriate server/database permissions):
-- /* PHASE 6 - INDEX STORAGE AUDIT */
-- 
-- SELECT
--     OBJECT_NAME(ips.object_id) AS TableName,
--     i.name AS IndexName,
--     ips.index_type_desc AS IndexType,
--     ips.page_count AS PageCount,
--     ips.avg_fragmentation_in_percent AS FragmentationPercent
-- FROM sys.dm_db_index_physical_stats
-- (
--     DB_ID(),
--     OBJECT_ID('dbo.Appointments'),
--     NULL,
--     NULL,
--     'LIMITED'
-- ) ips
-- 
-- INNER JOIN sys.indexes i
--     ON ips.object_id = i.object_id
--     AND ips.index_id = i.index_id
-- 
-- ORDER BY i.name;
/* PHASE 6 - STORED PROCEDURE AUDIT */

SELECT
    name AS ProcedureName,
    create_date AS CreatedDate,
    modify_date AS ModifiedDate
FROM sys.procedures
WHERE is_ms_shipped = 0
ORDER BY name;



/* PHASE 6 - STORED PROCEDURE DEFINITION AUDIT */

SELECT
    name AS ProcedureName,
    OBJECT_DEFINITION(object_id) AS ProcedureDefinition
FROM sys.procedures
WHERE name IN
(
    'usp_GetOutstandingBills',
    'usp_GetPatientHistory'
);
SELECT
    OBJECT_NAME(referencing_id) AS ProcedureName,
    referenced_schema_name AS ReferencedSchema,
    referenced_entity_name AS ReferencedObject
FROM sys.sql_expression_dependencies
WHERE referencing_id IN
(
    OBJECT_ID('dbo.usp_GetOutstandingBills'),
    OBJECT_ID('dbo.usp_GetPatientHistory')
)
ORDER BY ProcedureName;

SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS TableName,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE parent_id = OBJECT_ID('dbo.Patients')
ORDER BY name;

SELECT
    @@TRANCOUNT AS OpenTransactions,
    XACT_STATE() AS TransactionState;

    SELECT 'Tables' AS ObjectType, COUNT(*) AS Total
FROM sys.tables
WHERE is_ms_shipped = 0

UNION ALL

SELECT 'Views', COUNT(*)
FROM sys.views
WHERE is_ms_shipped = 0

UNION ALL

SELECT 'Stored Procedures', COUNT(*)
FROM sys.procedures
WHERE is_ms_shipped = 0

UNION ALL

SELECT 'Triggers', COUNT(*)
FROM sys.triggers
WHERE is_ms_shipped = 0

UNION ALL

SELECT 'Foreign Keys', COUNT(*)
FROM sys.foreign_keys;



SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS TableName,
    is_disabled AS IsDisabled,
    CASE
        WHEN is_disabled = 0 THEN 'Enabled'
        ELSE 'Disabled'
    END AS TriggerStatus
FROM sys.triggers
WHERE parent_id = OBJECT_ID('dbo.Patients')
ORDER BY name;
GO
SET NOEXEC OFF;
GO
