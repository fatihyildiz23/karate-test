# Karate API Test Framework

Bu proje, Karate framework kullanarak API otomasyon testleri yazmak için hazırlanmış bir yapıdır.

## 🚀 Özellikler

- **Karate Framework 1.3.1** - Modern API test framework
- **JUnit 5** entegrasyonu
- **Maven** build tool
- **JSON Schema** validasyonu
- **Environment** konfigürasyonu (dev, staging, prod)
- **Cucumber reporting** desteği
- **Parallel test** çalıştırma
- **Retry mechanism** - Başarısız testler için otomatik tekrar
- **Database Integration** - JDBC ile veritabanı işlemleri
- **Multi-Database Support** - MySQL, PostgreSQL, H2, SQLite, Oracle, MSSQL
- **API-DB Integration Tests** - API ve veritabanı tutarlılık testleri

## 📁 Proje Yapısı

```
karate-test/
├── src/
│   ├── test/
│   │   ├── java/
│   │   │   └── karate/
│   │   │       ├── features/
│   │   │       │   ├── users.feature          # Kullanıcı API testleri
│   │   │       │   ├── posts.feature          # Post API testleri
│   │   │       │   ├── auth.feature           # Authentication testleri
│   │   │       │   ├── common.feature         # Ortak fonksiyonlar
│   │   │       │   ├── database.feature       # Veritabanı işlemleri
│   │   │       │   ├── oracle-database.feature    # Oracle veritabanı testleri
│   │   │       │   ├── mssql-database.feature     # MSSQL veritabanı testleri
│   │   │       │   └── api-db-integration.feature  # API-DB entegrasyon testleri
│   │   │       ├── utils/
│   │   │       │   └── TestUtils.java         # Yardımcı sınıflar
│   │   │       └── TestRunner.java            # Test çalıştırıcı
│   │   └── resources/
│   │       └── karate-config.js               # Karate konfigürasyonu
│   └── main/
│       └── resources/
└── pom.xml
```

## 🛠️ Kurulum

### Gereksinimler

- Java 11 veya üzeri
- Maven 3.6 veya üzeri

### Kurulum Adımları

1. Projeyi klonlayın:
```bash
git clone <repository-url>
cd karate-test
```

2. Bağımlılıkları yükleyin:
```bash
mvn clean install
```

## 🧪 Test Çalıştırma

### Tüm Testleri Çalıştırma

```bash
mvn test
```

### Belirli Feature Dosyasını Çalıştırma

```bash
# Users testleri
mvn test -Dtest=TestRunner#testUsers

# Posts testleri
mvn test -Dtest=TestRunner#testPosts

# Database testleri
mvn test -Dtest=TestRunner#testDatabase

# Oracle Database testleri
mvn test -Dtest=TestRunner#testOracleDatabase

# MSSQL Database testleri
mvn test -Dtest=TestRunner#testMSSQLDatabase

# API-DB Integration testleri
mvn test -Dtest=TestRunner#testApiDbIntegration
```

### Belirli Tag ile Test Çalıştırma

```bash
# Sadece @smoke tag'li testler
mvn test -Dkarate.options="--tags @smoke"

# @ignore tag'li testler hariç
mvn test -Dkarate.options="--tags ~@ignore"
```

### Farklı Environment ile Test Çalıştırma

```bash
# Development environment
mvn test -Dkarate.env=dev

# Staging environment
mvn test -Dkarate.env=staging

# Production environment
mvn test -Dkarate.env=prod
```

### Parallel Test Çalıştırma

```bash
mvn test -Dkarate.options="--threads 4"
```

## 📊 Test Raporları

Test çalıştırmasından sonra raporlar şu konumda oluşturulur:

- **HTML Rapor**: `target/karate-reports/`
- **JSON Rapor**: `target/karate-reports/`
- **JUnit Rapor**: `target/surefire-reports/`

## 🔧 Konfigürasyon

### Environment Konfigürasyonu

`src/test/resources/karate-config.js` dosyasında environment ayarları:

```javascript
function fn() {
    var env = karate.env || 'dev';
    var config = {
        baseUrl: 'https://jsonplaceholder.typicode.com',
        timeout: 10000
    };
    
    if (env === 'dev') {
        config.baseUrl = 'https://jsonplaceholder.typicode.com';
        // H2 In-Memory Database for development
        config.dbUrl = 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE';
        config.dbUsername = 'sa';
        config.dbPassword = '';
        config.dbDriver = 'org.h2.Driver';
    } else if (env === 'staging') {
        config.baseUrl = 'https://staging-api.example.com';
        // PostgreSQL for staging
        config.dbUrl = 'jdbc:postgresql://localhost:5432/testdb';
        config.dbUsername = 'testuser';
        config.dbPassword = 'testpass';
        config.dbDriver = 'org.postgresql.Driver';
    } else if (env === 'prod') {
        config.baseUrl = 'https://api.example.com';
        // MySQL for production
        config.dbUrl = 'jdbc:mysql://localhost:3306/proddb';
        config.dbUsername = 'produser';
        config.dbPassword = 'prodpass';
        config.dbDriver = 'com.mysql.cj.jdbc.Driver';
    }
    
    return config;
}
```

### Test Data Yönetimi

Test verilerini `src/test/java/karate/features/` klasöründe `.feature` dosyalarında tanımlayabilirsiniz:

```gherkin
Background:
    * def userData = 
    """
    {
        "name": "Test User",
        "email": "test@example.com"
    }
    """
```

## 📝 Test Yazma Örnekleri

### Basit GET Request

```gherkin
Scenario: Get user by ID
    Given path '/users', 1
    When method GET
    Then status 200
    And match response.id == 1
```

### POST Request with JSON Body

```gherkin
Scenario: Create new user
    Given path '/users'
    And request 
    """
    {
        "name": "Test User",
        "email": "test@example.com"
    }
    """
    When method POST
    Then status 201
    And match response contains { id: '#number', name: 'Test User' }
```

### Schema Validation

```gherkin
Background:
    * def userSchema = 
    """
    {
        "id": "#number",
        "name": "#string",
        "email": "#string"
    }
    """

Scenario: Validate user schema
    Given path '/users', 1
    When method GET
    Then status 200
    And match response contains userSchema
```

### Dynamic Data Generation

```gherkin
Scenario: Test with dynamic data
    * def randomId = Math.floor(Math.random() * 100) + 1
    * def randomEmail = 'test' + randomId + '@example.com'
    
    Given path '/users', randomId
    When method GET
    Then status 200
    And match response.email contains '@example.com'
```

### Database Operations

```gherkin
Scenario: Database operations
    * def db = karate.configure('db', dbConfig)
    
    # Create table
    * db.execute("""
        CREATE TABLE IF NOT EXISTS users (
            id INT PRIMARY KEY AUTO_INCREMENT,
            name VARCHAR(100) NOT NULL,
            email VARCHAR(100) UNIQUE NOT NULL
        )
    """)
    
    # Insert data
    * def insertResult = db.insert("""
        INSERT INTO users (name, email) VALUES (?, ?)
    """, ['Test User', 'test@example.com'])
    
    # Query data
    * def users = db.read("SELECT * FROM users WHERE email = ?", ['test@example.com'])
    * match users[0].name == 'Test User'
    
    # Update data
    * def updateResult = db.update("""
        UPDATE users SET name = ? WHERE email = ?
    """, ['Updated User', 'test@example.com'])
    
    # Delete data
* def deleteResult = db.delete("DELETE FROM users WHERE email = ?", ['test@example.com'])
```

### API-DB Integration Tests

```gherkin
Scenario: API and database integration
    # Get user from API
    Given path '/users', 1
    When method GET
    Then status 200
    
    # Store API response
    * def apiUser = response
    
    # Verify in database
    * def dbUser = db.read("SELECT * FROM users WHERE external_id = ?", [apiUser.id])
    * match dbUser[0].name == apiUser.name
    * match dbUser[0].email == apiUser.email
```

### Database Configuration

Farklı veritabanları için konfigürasyon:

**H2 (Development):**
```javascript
config.dbUrl = 'jdbc:h2:mem:testdb;DB_CLOSE_DELAY=-1;DB_CLOSE_ON_EXIT=FALSE';
config.dbUsername = 'sa';
config.dbPassword = '';
config.dbDriver = 'org.h2.Driver';
```

**PostgreSQL (Staging):**
```javascript
config.dbUrl = 'jdbc:postgresql://localhost:5432/testdb';
config.dbUsername = 'testuser';
config.dbPassword = 'testpass';
config.dbDriver = 'org.postgresql.Driver';
```

**MySQL (Production):**
```javascript
config.dbUrl = 'jdbc:mysql://localhost:3306/proddb';
config.dbUsername = 'produser';
config.dbPassword = 'prodpass';
config.dbDriver = 'com.mysql.cj.jdbc.Driver';
```

**Oracle Database:**
```javascript
config.dbUrl = 'jdbc:oracle:thin:@localhost:1521:ORCL';
config.dbUsername = 'system';
config.dbPassword = 'oracle123';
config.dbDriver = 'oracle.jdbc.driver.OracleDriver';
```

**Microsoft SQL Server:**
```javascript
config.dbUrl = 'jdbc:sqlserver://localhost:1433;databaseName=testdb;encrypt=true;trustServerCertificate=true';
config.dbUsername = 'sa';
config.dbPassword = 'MSSQL123!';
config.dbDriver = 'com.microsoft.sqlserver.jdbc.SQLServerDriver';
```

## 🔍 Debug ve Logging

### Debug Mode

```bash
mvn test -Dkarate.options="--debug"
```

### Verbose Logging

```bash
mvn test -Dkarate.options="--verbose"
```

### Save Response to File

```gherkin
Scenario: Save response for debugging
    Given path '/users', 1
    When method GET
    Then status 200
    * def responseFile = 'target/user_response.json'
    * write(response, responseFile)
```

## 🚨 Hata Ayıklama

### Yaygın Sorunlar

1. **SSL Certificate Issues**
   ```gherkin
   * configure ssl = true
   ```

2. **Timeout Issues**
   ```gherkin
   * configure connectTimeout = 30000
   * configure readTimeout = 30000
   ```

3. **Authentication Issues**
   ```gherkin
   * header Authorization = 'Bearer ' + token
   ```

## 📚 Faydalı Komutlar

```bash
# Test dependency'lerini yükle
mvn dependency:resolve

# Test raporlarını temizle
mvn clean

# Sadece compile et
mvn compile

# Test coverage raporu
mvn test jacoco:report
```

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📞 İletişim

Sorularınız için issue açabilir veya email gönderebilirsiniz.
