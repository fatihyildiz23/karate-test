Feature: Database Read Examples - db.read() Kullanım Örnekleri

Background:
    * def dbConfig = 
    """
    {
        url: karate.properties['dbUrl'] || 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1',
        username: karate.properties['dbUsername'] || 'sa',
        password: karate.properties['dbPassword'] || '',
        driver: karate.properties['dbDriver'] || 'org.h2.Driver'
    }
    """
    
    * def initTestData = 
    """
    function() {
        var db = karate.configure('db', dbConfig);
        
        // Create test table
        db.execute("""
            CREATE TABLE IF NOT EXISTS employees (
                id INT PRIMARY KEY AUTO_INCREMENT,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                department VARCHAR(50),
                salary DECIMAL(10,2),
                hire_date DATE,
                is_active BOOLEAN DEFAULT TRUE
            )
        """);
        
        // Insert test data
        db.execute("""
            INSERT INTO employees (name, email, department, salary, hire_date, is_active) VALUES 
            ('John Doe', 'john@example.com', 'IT', 75000.00, '2023-01-15', true),
            ('Jane Smith', 'jane@example.com', 'HR', 65000.00, '2023-02-20', true),
            ('Bob Johnson', 'bob@example.com', 'IT', 80000.00, '2022-11-10', true),
            ('Alice Brown', 'alice@example.com', 'Finance', 70000.00, '2023-03-05', false),
            ('Charlie Wilson', 'charlie@example.com', 'IT', 85000.00, '2022-08-15', true)
        """);
        
        return db;
    }
    """

Scenario: Basit db.read() kullanımı - Tek satır
    * def db = call initTestData
    
    # Tek satır veri çekme
    * def employee = db.read("SELECT * FROM employees WHERE id = 1")
    * print 'Employee:', employee
    * match employee[0].name == 'John Doe'
    * match employee[0].email == 'john@example.com'

Scenario: db.read() ile çoklu satır çekme
    * def db = call initTestData
    
    # Tüm aktif çalışanları çek
    * def activeEmployees = db.read("SELECT * FROM employees WHERE is_active = true")
    * print 'Active employees count:', activeEmployees.length
    * match activeEmployees.length > 0
    
    # IT departmanındaki çalışanları çek
    * def itEmployees = db.read("SELECT * FROM employees WHERE department = 'IT'")
    * print 'IT employees:', itEmployees
    * match itEmployees[*].department contains 'IT'

Scenario: db.read() ile parametreli sorgu
    * def db = call initTestData
    
    # Parametreli sorgu - ID ile
    * def employeeId = 2
    * def employee = db.read("SELECT * FROM employees WHERE id = ?", [employeeId])
    * print 'Employee by ID:', employee
    * match employee[0].name == 'Jane Smith'
    
    # Parametreli sorgu - Email ile
    * def employeeEmail = 'bob@example.com'
    * def employeeByEmail = db.read("SELECT * FROM employees WHERE email = ?", [employeeEmail])
    * print 'Employee by email:', employeeByEmail
    * match employeeByEmail[0].name == 'Bob Johnson'

Scenario: db.read() ile belirli kolonları çekme
    * def db = call initTestData
    
    # Sadece belirli kolonları çek
    * def employeeNames = db.read("SELECT name, email FROM employees WHERE department = 'IT'")
    * print 'IT employee names:', employeeNames
    * match employeeNames[*] contains { name: 'John Doe', email: 'john@example.com' }
    
    # Sadece isimleri çek
    * def names = db.read("SELECT name FROM employees")
    * print 'All names:', names
    * match names.length == 5

Scenario: db.read() ile aggregate fonksiyonlar
    * def db = call initTestData
    
    # Ortalama maaş
    * def avgSalary = db.read("SELECT AVG(salary) as average_salary FROM employees")
    * print 'Average salary:', avgSalary
    * match avgSalary[0].average_salary > 0
    
    # Departman bazında çalışan sayısı
    * def deptCount = db.read("SELECT department, COUNT(*) as count FROM employees GROUP BY department")
    * print 'Department counts:', deptCount
    * match deptCount.length > 0
    
    # En yüksek maaş
    * def maxSalary = db.read("SELECT MAX(salary) as max_salary FROM employees")
    * print 'Max salary:', maxSalary
    * match maxSalary[0].max_salary == 85000.00

Scenario: db.read() ile JOIN kullanımı
    * def db = call initTestData
    
    # Önce departments tablosu oluştur
    * db.execute("""
        CREATE TABLE IF NOT EXISTS departments (
            id INT PRIMARY KEY AUTO_INCREMENT,
            name VARCHAR(50) UNIQUE NOT NULL,
            location VARCHAR(100)
        )
    """)
    
    * db.execute("""
        INSERT INTO departments (name, location) VALUES 
        ('IT', 'Floor 3'),
        ('HR', 'Floor 2'),
        ('Finance', 'Floor 1')
    """)
    
    # JOIN ile veri çek
    * def employeesWithDept = db.read("""
        SELECT e.name, e.email, d.name as dept_name, d.location 
        FROM employees e 
        JOIN departments d ON e.department = d.name
    """)
    * print 'Employees with department info:', employeesWithDept
    * match employeesWithDept.length > 0

Scenario: db.read() ile ORDER BY ve LIMIT
    * def db = call initTestData
    
    # Maaşa göre sırala ve ilk 3'ü al
    * def topSalaries = db.read("SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3")
    * print 'Top 3 salaries:', topSalaries
    * match topSalaries.length == 3
    * match topSalaries[0].salary == 85000.00

Scenario: db.read() ile tarih filtreleme
    * def db = call initTestData
    
    # 2023'te işe alınan çalışanlar
    * def employees2023 = db.read("SELECT * FROM employees WHERE YEAR(hire_date) = 2023")
    * print 'Employees hired in 2023:', employees2023
    * match employees2023.length > 0

Scenario: db.read() sonuçlarını değişkende saklama ve kullanma
    * def db = call initTestData
    
    # Veriyi çek ve değişkende sakla
    * def allEmployees = db.read("SELECT * FROM employees")
    * print 'Total employees:', allEmployees.length
    
    # Değişkeni kullanarak işlem yap
    * def activeCount = 0
    * def inactiveCount = 0
    * def processEmployees = function() {
        for (var i = 0; i < allEmployees.length; i++) {
            if (allEmployees[i].is_active) {
                activeCount = activeCount + 1
            } else {
                inactiveCount = inactiveCount + 1
            }
        }
    }
    * call processEmployees
    * print 'Active count:', activeCount
    * print 'Inactive count:', inactiveCount
    * match activeCount > 0

Scenario: db.read() ile boş sonuç kontrolü
    * def db = call initTestData
    
    # Var olmayan bir kayıt ara
    * def nonExistent = db.read("SELECT * FROM employees WHERE id = 999")
    * print 'Non-existent employee:', nonExistent
    * match nonExistent.length == 0
    
    # Boş sonuç kontrolü
    * def hasResults = nonExistent.length > 0
    * print 'Has results:', hasResults
    * match hasResults == false

Scenario: db.read() ile karmaşık WHERE koşulları
    * def db = call initTestData
    
    # Karmaşık koşullar
    * def highPaidIT = db.read("""
        SELECT * FROM employees 
        WHERE department = 'IT' 
        AND salary > 70000 
        AND is_active = true
    """)
    * print 'High paid IT employees:', highPaidIT
    * match highPaidIT.length > 0
    
    # IN operatörü kullanımı
    * def specificEmployees = db.read("""
        SELECT * FROM employees 
        WHERE id IN (1, 3, 5)
    """)
    * print 'Specific employees:', specificEmployees
    * match specificEmployees.length == 3

Scenario: db.read() ile LIKE operatörü
    * def db = call initTestData
    
    # İsmi 'J' ile başlayan çalışanlar
    * def jNames = db.read("SELECT * FROM employees WHERE name LIKE 'J%'")
    * print 'Names starting with J:', jNames
    * match jNames.length > 0
    
    # Email'i 'example.com' ile biten çalışanlar
    * def exampleEmails = db.read("SELECT * FROM employees WHERE email LIKE '%@example.com'")
    * print 'Example.com emails:', exampleEmails
    * match exampleEmails.length == 5
