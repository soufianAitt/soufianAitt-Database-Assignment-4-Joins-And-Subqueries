-- Task 01
SELECT
    c.Code as Code,
    UPPER(c.Title) as Course,
    d.Name as Department,
    CONCAT(CasT(c.CreditHours as float), ' credit hours') as CreditHours,
    CONCAT(c.Price, ' EGP') as Price
FROM academic.Courses as c
INNER JOIN academic.Departments as d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
ORDER BY c.Price DESC, c.Code asC;


-- Task 02
SELECT
    d.Code AS DeptCode,
    d.Name as Department,
    c.Code as CourseCode,
    ISNULL(c.Title, N'No Courses Available') as Course
FROM academic.Departments AS d
LEFT JOIN academic.Courses as c
    ON c.DepartmentId = d.Id
WHERE d.IsDeleted = 0
ORDER BY d.Name ASC, Course asC;


-- Task 03
SELECT
    sp.StudentNumber as StudentNo,
    CONCAT_WS(' ', u.FirstName, u.LastName) as FullName,
    u.Email AS Email,
    ISNULL(NULLIF(TRIM(u.PhoneNumber), N''), N'Not Provided') as Phone,
    sp.AdmissionDate AS Admitted,
    DATEDIFF(DAY, sp.AdmissionDate, CasT(SYSUTCDATETIME() AS date)) as DaysSinceAdmission,
    sp.CurrentGpa AS Gpa
FROM [identity].StudentProfiles as sp
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
WHERE u.IsDeleted = 0
ORDER BY sp.AdmissionDate DESC, sp.StudentNumber asC;


-- Task 04
SELECT
    c.Code as Code,
    c.Title as Course,
    CasT(c.CreditHours as float) as CreditHours,
    c.Price as Price
FROM academic.Courses as c
WHERE c.IsActive = 1
  AND NOT EXISTS
      (
          SELECT 1
          FROM content.CourseModules AS m
          WHERE m.CourseId = c.Id
      )
ORDER BY c.CreditHours DESC, c.Title asC;


-- Task 05
SELECT
    sp.StudentNumber as StudentNo,
    i.InvoiceNumber AS Invoice,
    i.TotalAmount as Total,
    i.PaidAmount AS Paid,
    i.TotalAmount - i.PaidAmount as Remaining,
    CONVERT(char(16), i.DueAtUtc, 120) AS DueUtc,
    DATEDIFF(DAY, CasT(SYSUTCDATETIME() AS date), i.DueAtUtc) as DaysUntilDue
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
ORDER BY Remaining DESC, i.InvoiceNumber asC;


-- Task 06
SELECT
    i.InvoiceNumber as Invoice,
    i.TotalAmount AS InvoiceTotal,
    ISNULL(p.Amount, 0.00) as Payment,
    CONVERT(char(16), p.PaidAtUtc, 120) AS PaidAtUtc,
    CasE WHEN p.Id IS NULL THEN 'No Qualifying Payment'
         ELSE 'Payment Recorded'
    END AS Status
FROM finance.Invoices as i
LEFT JOIN finance.Payments as p
    ON p.InvoiceId = i.Id
    AND p.Amount >= 500
ORDER BY i.InvoiceNumber asC, p.PaidAtUtc DESC;


-- Task 07
SELECT
    c.Title as Course,
    CONCAT(c.Code, '-', s.SectionCode) AS Section,
    t.Name as Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) as TermLengthDays
FROM delivery.Sections AS s
INNER JOIN academic.Courses as c
    ON c.Id = s.CourseId
INNER JOIN delivery.AcademicTerms AS t
    ON t.Id = s.TermId
WHERE c.IsActive = 1
ORDER BY t.StartDate DESC, Section asC;


-- Task 08
SELECT
    sp.StudentNumber as StudentNo,
    CONCAT_WS(' ', u.FirstName, u.LastName) as FullName,
    s.SectionCode AS Section,
    CONVERT(char(16), e.EnrolledAtUtc, 120) as EnrolledAtUtc,
    e.FinalScore AS FinalScore,
    ISNULL(e.FinalGrade, 'Pending') as Grade
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles as sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users as u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections as s
    ON s.Id = e.SectionId
ORDER BY e.FinalScore DESC, sp.StudentNumber asC;


-- Task 09
SELECT
    c.Title as Course,
    m.Title as Module,
    l.Title as Lesson,
    ISNULL(l.EstimatedMinutes, 0) as Minutes,
    CasE WHEN m.Id IS NULL THEN 'Module Missing'
         WHEN l.Id IS NULL THEN 'Lesson Missing'
         WHEN l.IsPublished = 1 THEN 'Ready'
         ELSE 'Draft'
    END as Status
FROM academic.Courses as c
LEFT JOIN content.CourseModules as m
    ON m.CourseId = c.Id
LEFT JOIN content.Lessons as l
    ON l.ModuleId = m.Id
ORDER BY c.Title asC, c.Id asC, m.SortOrder asC, l.SortOrder ASC;


-- Task 10
SELECT
    ip.EmployeeNumber as EmployeeNo,
    CONCAT_WS(' ', u.FirstName, u.LastName) as Instructor,
    ip.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ip.HireDate, CasT(SYSUTCDATETIME() as date)) AS MonthsOfService,
    CasE si.IsPrimary
        WHEN 1 THEN 'Lead Instructor'
        WHEN 0 THEN 'Supporting Instructor'
    END as Responsibility
FROM [identity].InstructorProfiles as ip
INNER JOIN [identity].Users as u
    ON u.Id = ip.UserId
LEFT JOIN delivery.SectionInstructors as si
    ON si.InstructorId = ip.Id
LEFT JOIN delivery.Sections AS s
    ON s.Id = si.SectionId
LEFT JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY ip.HireDate asC, Instructor ASC, Course asC, Section ASC;


-- Task 11
SELECT
    sp.StudentNumber AS StudentNo,
    CONCAT_WS(' ', u.FirstName, u.LastName) as Name,
    c.Code AS Code,
    c.Title as Course,
    s.SectionCode AS Section,
    c.PassingScore AS PassMark,
    e.FinalScore AS Score,
    e.FinalScore - c.PassingScore AS Difference,
    CasE WHEN e.FinalScore IS NULL THEN 'Pending'
         WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
         ELSE 'Failed'
    END AS Result
FROM delivery.Enrollments as e
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
INNER JOIN academic.Courses as c
    ON c.Id = s.CourseId
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users as u
    ON u.Id = sp.UserId
ORDER BY c.Title ASC, c.Code asC, e.FinalScore DESC;


-- Task 12
SELECT
    c.Title AS Course,
    s.SectionCode as Section,
    s.Capacity as Capacity,
    COUNT(*) AS SeatsTaken,
    s.Capacity - COUNT(*) as SeatsLeft,
    CAST(COUNT(*) * 100.0 / NULLIF(s.Capacity, 0) as decimal(10, 2)) as OccupancyPercent
FROM delivery.Sections AS s
INNER JOIN academic.Courses as c
    ON c.Id = s.CourseId
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
INNER JOIN ref.EnrollmentStatuses as es
    ON es.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
  AND es.Code = 'ENROLLED'
GROUP BY s.Id, c.Title, s.SectionCode, s.Capacity
HAVING COUNT(*) >= 20
ORDER BY OccupancyPercent DESC, s.SectionCode ASC;


-- Task 13
SELECT
    c.Code AS Code,
    c.Title AS Course,
    COUNT(*) AS Graded,
    MAX(e.FinalScore) AS Highest,
    MIN(e.FinalScore) AS Lowest,
    CAST(AVG(e.FinalScore) AS decimal(5, 2)) AS Average,
    SUM(CASE WHEN e.FinalScore >= c.PassingScore THEN 1 ELSE 0 END) AS Passed,
    SUM(CASE WHEN e.FinalScore < c.PassingScore THEN 1 ELSE 0 END) AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s
    ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
WHERE c.IsActive = 1
  AND e.FinalScore IS NOT NULL
GROUP BY c.Id, c.Code, c.Title
HAVING COUNT(*) >= 10
   AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, c.Code ASC;


-- Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
WHERE e.EnrolledAtUtc >= DATEFROMPARTS(YEAR(SYSUTCDATETIME()), 1, 1)
  AND e.EnrolledAtUtc < DATEFROMPARTS(YEAR(SYSUTCDATETIME()) + 1, 1, 1)
GROUP BY YEAR(e.EnrolledAtUtc), MONTH(e.EnrolledAtUtc), DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY [Year] ASC, MonthNumber ASC;


-- Task 15
SELECT
    c.Code AS Code,
    c.Title AS Course,
    CONCAT(c.Price, ' EGP') AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price >
      (
          SELECT AVG(c2.Price)
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
      )
ORDER BY c.Price DESC, c.Code ASC;


-- Task 16
ELECT
    c.Code AS Code,
    c.Title AS Course,
    CAST(c.CreditHours AS float) AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.CreditHours IN
      (
          SELECT DISTINCT TOP (2) c2.CreditHours
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
          ORDER BY c2.CreditHours DESC
      )
ORDER BY c.CreditHours DESC, c.Price DESC, c.Code ASC;


-- Task 17
SELECT
    c.Code AS Code,
    c.Title AS Course,
    CAST(c.CreditHours AS float) AS CreditHours,
    c.Price AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price =
      (
          SELECT MAX(c2.Price)
          FROM academic.Courses AS c2
          WHERE c2.IsActive = 1
            AND c2.Price <
                (
                    SELECT MAX(c3.Price)
                    FROM academic.Courses AS c3
                    WHERE c3.IsActive = 1
                )
      )
ORDER BY c.CreditHours DESC, c.Title ASC, c.Code ASC;


-- Task 18
SELECT
    UPPER(d.Name) AS Department,
    c.Code AS Code,
    c.Title AS Course,
    CONCAT(c.Price, ' EGP') AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
  AND NOT EXISTS
      (
          SELECT 1
          FROM academic.Courses AS c2
          WHERE c2.DepartmentId = c.DepartmentId
            AND c2.IsActive = 1
            AND c2.Price > c.Price
      )
ORDER BY d.Name ASC, c.Title ASC, c.Code ASC;


-- Task 19
SELECT
    d.Name AS Department,
    COUNT(*) AS GradedCourses,
    CAST(AVG(ca.CourseAverage) AS decimal(5, 2)) AS DepartmentAverage
FROM
(
    SELECT
        c.Id AS CourseId,
        c.DepartmentId AS DepartmentId,
        AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e
        ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.Id, c.DepartmentId
) AS ca
INNER JOIN academic.Departments AS d
    ON d.Id = ca.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, d.Name ASC;


-- Task 20
-- Developer A
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- Developer B
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

