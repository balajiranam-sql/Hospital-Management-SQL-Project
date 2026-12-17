# Hospital Management Database System

This SQL Server portfolio project follows a hospital appointment from booking through treatment and billing. It uses sample data to answer three questions. Which patients returned for another visit? How many visits did each doctor complete? How much of each department’s billed amount remains unpaid?

**Tools** — Microsoft SQL Server 2017+, T-SQL and SQL Server Management Studio (SSMS)

[Open the SQL script](Hospital_Management_Database.sql)

## How billing works

The sample data includes 28 appointments. Of these, 20 are completed, 5 are scheduled, 2 are cancelled and 1 is a no-show. The script generates bills for completed appointments only.

The `BillData` CTE adds up treatment costs for each appointment before adding the consultation fee. This keeps the fee from being counted twice when a visit includes two treatments. A completed visit with no treatment still gets a bill for the consultation.

For example, a consultation of 500 and two treatments of 200 and 300 produce a total of 1,000. A payment of 600 leaves a balance of 400 and a status of **Partially Paid**.

## Database structure

| Table | Role and relationships |
| --- | --- |
| Departments | Each department can have multiple doctors. |
| Doctors | Each doctor belongs to one department and has a consultation fee. |
| Patients | Each patient can book multiple appointments. |
| Appointments | Each booking links one patient to one doctor and records the visit status. |
| Treatments | Each treatment belongs to one appointment. An appointment can have several treatments. |
| Billing | A unique appointment ID allows at most one bill per appointment. Computed columns track the total, balance and payment status. |
| PatientAudit | Three triggers record patient inserts, updates and deletes with a timestamp. |

## Reports and SQL techniques

| Question | How the script answers it |
| --- | --- |
| Which patients returned? | A CTE counts completed visits by patient and keeps counts above one. |
| Which doctors completed the most visits? | `DENSE_RANK()` gives doctors with equal visit counts the same rank. |
| How did billing change over time? | A monthly aggregation and `SUM() OVER` calculate the running billed total. |
| Which departments have unpaid balances? | `vw_DepartmentFinancialSummary` compares billed and collected amounts. Left joins keep departments with no bills in the report. |
| Which appointments have no bill yet? | `vw_PatientAppointmentDetails` labels missing bills as `Not Generated`. |

## Run the project

1. Connect to a SQL Server 2017 or later practice instance in SSMS with permission to create a database.
2. Open [Hospital_Management_Database.sql](Hospital_Management_Database.sql) in a new query window.
3. Press **F5** with no text selected to run the entire script. Review **Messages** for errors and **Results** for reports.
4. Refresh **Databases** in Object Explorer and expand `HospitalManagementPortfolioDB`.

If the database already exists, the script skips setup. To explore an existing installation, open a new query window and run the examples below.

## Explore the results

```sql
USE HospitalManagementPortfolioDB;
GO

-- Review one patient's appointments, newest first.
EXEC dbo.usp_GetPatientHistory @PatientID = 1;

-- List unpaid and partially paid bills, largest balance first.
EXEC dbo.usp_GetOutstandingBills;

-- Compare the outstanding balance across departments.
SELECT DepartmentName, TotalBilled, TotalCollected, OutstandingBalance
FROM dbo.vw_DepartmentFinancialSummary
ORDER BY OutstandingBalance DESC, DepartmentName;
```

## Check the sample data

After a fresh setup, this query should return 28 appointments and 20 generated bills. The counts are expected values based on the sample rows.

```sql
SELECT COUNT(*) AS Appointments, COUNT(b.BillID) AS GeneratedBills
FROM dbo.Appointments AS a
LEFT JOIN dbo.Billing AS b ON b.AppointmentID = a.AppointmentID;
```


The script also checks for duplicate bookings, missing relationships and invalid amounts. The transaction demo shows audit entries before rolling back the changes, so those entries disappear when the demo ends.

## Design notes

- The sample loader matches patients and doctors by name. A real import should use stable IDs because different people can share a name.
- The five nonclustered indexes on appointments overlap intentionally for practice. The script includes two date filters to compare in an execution plan.
- Payment amounts are simulated. The reports describe the sample dataset only.
## Project Screenshots

### 1. Database ER Diagram
![Database ERD](screenshots/01_Database_ERD.png)

### 2. Hospital Financial Summary
![Financial Summary](screenshots/02_Hospital_Financial_Summary.png)

### 3. Department Revenue Analysis
![Department Revenue](screenshots/03_Department_Revenue_Analysis.png)

### 4. Doctor Performance Analysis
![Doctor Performance](screenshots/04_Doctor_Performance_Analysis.png)

### 5. Monthly Revenue Analysis
![Monthly Revenue](screenshots/05_Monthly_Revenue_Analysis.png)

### 6. Stored Procedure Execution
![Stored Procedure](screenshots/06_Stored_Procedure_Execution.png)

### 7. Trigger Verification
![Triggers](screenshots/07_Trigger_Verification.png)

### 8. Index Implementation
![Indexes](screenshots/08_Index_Implementation.png)

### 9. Database Validation
![Database Validation](screenshots/09_Database_Validation.png)

