SHOW TABLES;

-- Check departments table structure
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'DEPARTMENTS';

-- Check employees table structure  
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'EMPLOYEES';

-- Check payments table structure
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'PAYMENTS';

-- Check if data exists
SELECT * FROM departments;
SELECT * FROM employees;
SELECT * FROM payments;

SELECT 
    e.EMP_ID, 
    e.FIRST_NAME, 
    e.LAST_NAME, 
    d.DEPARTMENT_NAME, 
    (SELECT COUNT(*) 
     FROM employees e2 
     WHERE e2.DEPARTMENT = e.DEPARTMENT 
     AND e2.DOB > e.DOB) AS YOUNGER_EMPLOYEES_COUNT 
FROM employees e 
JOIN departments d ON e.DEPARTMENT = d.DEPARTMENT_ID 
ORDER BY e.EMP_ID DESC;