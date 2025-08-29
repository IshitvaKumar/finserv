# Project Overview

The application automatically:
1. Generates a webhook on startup
2. Solves a SQL problem based on the registration number
3. Submits the solution to the webhook URL using JWT authentication

## How It Works

### 1. Application Startup
- The `WebhookService` listens for `ApplicationReadyEvent`
- Automatically triggers the webhook flow

### 2. Webhook Generation
- Sends POST request to: `https://bfhldevapigw.healthrx.co.in/hiring/generateWebhook/JAVA`
- Request body includes name, registration number, and email
- Receives webhook URL and access token

### 3. Problem Determination
- Extracts last two digits from registration number (REG12347 → 47)
- 47 is odd, so it solves Question 1 (Employee age analysis)
- If even, it would solve Question 2 (Order analysis)

### 4. SQL Problem Solving
- **Question 1 (Odd)**: Employee age comparison by department
- **Question 2 (Even)**: Order analysis with date range and value filtering
- Populates sample data and generates appropriate SQL queries

### 5. Solution Submission
- Sends POST request to the webhook URL
- Includes JWT token in Authorization header
- Submits the final SQL query

## Database Schema

### Department Table (Question 1)
- DEPARTMENT_ID (Primary Key)
- DEPARTMENT_NAME

### Employee Table (Question 1)
- EMP_ID (Primary Key)
- FIRST_NAME
- LAST_NAME
- DOB (Date of Birth)
- GENDER
- DEPARTMENT (Foreign Key referencing DEPARTMENT_ID)

### Payment Table (Question 1)
- PAYMENT_ID (Primary Key)
- EMP_ID (Foreign Key referencing EMP_ID)
- AMOUNT (Salary credited)
- PAYMENT_TIME (Date and time of transaction)

### Order Table (Question 2)
- id (Primary Key)
- customer_name
- product_name
- quantity
- unit_price
- order_date
- status

## Configuration

The application uses the following configuration:
- **Port**: 8080
- **Database**: H2 in-memory database
- **H2 Console**: Available at `/h2-console`
- **Logging**: DEBUG level for detailed information

## Running the Application

### Prerequisites
- Java 17 or higher
- Maven 3.6 or higher

### Build and Run
```bash
# Clone the repository
git clone <repository-url>
cd demo

# Build the project
mvn clean install

# Run the application
mvn spring-boot:run
```

### Alternative: Run JAR file
```bash
# Build JAR
mvn clean package -DskipTests

# Run JAR
java -jar target/demo-0.0.1-SNAPSHOT.jar
```

## Database Connection & Testing

### H2 Console Access
- **URL**: `http://localhost:8080/h2-console`
- **JDBC URL**: `jdbc:h2:mem:testdb`
- **Username**: `sa`
- **Password**: `password`

### Database Testing Steps

1. **Start the application**: `mvn spring-boot:run`
2. **Wait for startup**: Look for "Started DemoApplication" in logs
3. **Open H2 Console**: Navigate to `http://localhost:8080/h2-console`
4. **Connect**: Use the credentials above
5. **Verify Tables**: Run `SHOW TABLES;` to see created tables
6. **Check Data**: Verify sample data is populated
7. **Test Query**: Execute the main SQL query

### Verify Data Population
```sql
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
```

## API Endpoints

- **H2 Console**: `http://localhost:8080/h2-console`
  - JDBC URL: `jdbc:h2:mem:testdb`
  - Username: `sa`
  - Password: `password`

## Sample Data

The application automatically populates sample data for both scenarios:

### Department Data (Question 1)
- HR, Finance, Engineering, Sales, Marketing, IT

### Employee Data (Question 1)
- 10 employees with various birth dates and departments
- Age range from 1979 to 1995
- Distributed across all 6 departments

### Payment Data (Question 1)
- 16 payment records for employees
- Various amounts and payment timestamps
- Covers January to March 2025

### Order Data (Question 2)
- Various products (Laptop, Mouse, Keyboard, Monitor)
- Different customers and order values
- Orders spanning multiple months in 2023

## Generated SQL Queries

### Question 1 (Employee Age Analysis)
```sql
SELECT 
    e.EMP_ID, 
    e.FIRST_NAME, 
    e.LAST_NAME, 
    d.DEPARTMENT_NAME, 
    (SELECT COUNT(*) 
     FROM EMPLOYEE e2 
     WHERE e2.DEPARTMENT = e.DEPARTMENT 
     AND e2.DOB > e.DOB) AS YOUNGER_EMPLOYEES_COUNT 
FROM EMPLOYEE e 
JOIN DEPARTMENT d ON e.DEPARTMENT = d.DEPARTMENT_ID 
ORDER BY e.EMP_ID DESC
```

This query calculates the number of employees who are younger than each employee, grouped by their respective departments. For each employee, it returns the count of employees in the same department whose age is less than theirs.

### Question 2 (Order Analysis)
```sql
SELECT customer_name, SUM(quantity * unit_price) as total_order_value 
FROM orders 
WHERE order_date >= '2023-01-01' AND order_date <= '2023-12-31' 
GROUP BY customer_name 
HAVING SUM(quantity * unit_price) > 1000
```

## Testing the Solution

### Step-by-Step Testing Process

1. **Start Application**
   ```bash
   mvn spring-boot:run
   ```

2. **Monitor Startup Logs**
   - Look for "Started DemoApplication"
   - Check for data population messages
   - Verify webhook process completion

3. **Access H2 Console**
   - Open: `http://localhost:8080/h2-console`
   - Connect with provided credentials

4. **Verify Data**
   - Check all tables have data
   - Verify sample data is correct

5. **Execute Main Query**
   - Run the Question 1 SQL query
   - Verify results match expected output

6. **Check Application Logs**
   - Verify webhook generation
   - Confirm solution submission

## Logging

The application provides comprehensive logging:
- Webhook generation requests and responses
- Problem determination logic
- SQL query generation
- Solution submission status
- Database operations

## Error Handling

- Graceful handling of API failures
- Comprehensive exception logging
- Fallback mechanisms for failed operations

## Security

- JWT token authentication for solution submission
- Secure HTTP headers
- Input validation and sanitization

## Monitoring

- Application startup events
- API call status monitoring
- Database operation tracking
- Performance metrics logging

## Future Enhancements

- Unit and integration tests
- Configuration externalization
- Health check endpoints
- Metrics collection
- Docker containerization

## License

This project is created for the Bajaj Finserv Health Java qualifier task.
