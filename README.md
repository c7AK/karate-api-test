# Karate API Testing Framework

A comprehensive Karate API testing framework with multi-environment support, JSON configuration, detailed logging, and Cucumber HTML reporting.

## Features

- Karate API test framework with JUnit 5
- Multi-environment support (dev, staging, prod)
- JSON-based configuration files
- Properties-based global configuration
- Cucumber HTML test reports
- Logback logging for request/response visibility
- Parallel test execution
- Tag-based test filtering (@smokeTest)
- GitHub Actions CI/CD pipeline

## Prerequisites

- Java 17 or higher
- Gradle 8.x (or use included Gradle wrapper)

## Project Structure

```
Karate-api-test/
├── build.gradle                          # Gradle build configuration
├── settings.gradle                       # Gradle settings
├── gradlew / gradlew.bat                 # Gradle wrapper
├── .gitignore                            # Git ignore rules
├── README.md                             # This file
│
├── .github/workflows/
│   └── karate-tests.yml                  # GitHub Actions CI/CD
│
└── src/test/
    ├── java/
    │   ├── TestRunner.java               # Main test runner with reporting
    │   └── utils/
    │       ├── PropertiesConfiguration.java  # Properties file reader
    │       └── ConfigReader.java             # JSON config reader
    │
    └── resources/
        ├── karate-config.js              # Karate configuration
        ├── logback-test.xml              # Logging configuration
        │
        ├── config/                       # Configuration files
        │   ├── config.properties         # Global properties
        │   ├── dev-config.json           # Dev environment config
        │   ├── staging-config.json       # Staging environment config
        │   └── prod-config.json          # Prod environment config
        │
        └── FeatureFiles/                 # All test feature files
            ├── GetRequestExample.feature
            ├── PostRequestExample.feature
            ├── albums/
            │   └── AlbumApiTests.feature
            ├── comments/
            │   └── CommentApiTests.feature
            ├── crud/
            │   ├── DeleteApiTests.feature
            │   └── UpdateApiTests.feature
            ├── login/
            │   └── LoginToPortal.feature
            ├── todos/
            │   └── TodoApiTests.feature
            └── users/
                └── UserApiTests.feature
```

## Setup

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd karate-api-test
   ```

2. **Make Gradle wrapper executable (Unix/Mac):**
   ```bash
   chmod +x gradlew
   ```

3. **Verify setup:**
   ```bash
   ./gradlew --version
   ```

## Running Tests

### Run All Tests (Default: dev environment)
```bash
./gradlew clean test
```

### Run Tests for Specific Environment
```bash
# Development
./gradlew test -Dkarate.env=dev

# Staging
./gradlew test -Dkarate.env=staging

# Production
./gradlew test -Dkarate.env=prod
```

### Run Smoke Tests Only
```bash
./gradlew test -Dkarate.options="--tags @smokeTest"
```

### Run Tests Excluding Ignored
```bash
./gradlew test -Dkarate.options="--tags ~@ignore"
```

### Run Specific Feature File
```bash
./gradlew test -Dkarate.options="classpath:FeatureFiles/GetRequestExample.feature"
```

### Run Tests with Custom Base URL
```bash
./gradlew test -Dkarate.env=dev -Dbase.url=https://api.example.com
```

### Run Tests with Verbose Logging
```bash
./gradlew test --info
```

### Run Specific Test Method
```bash
# Run only smoke tests method
./gradlew test --tests "TestRunner.runSmokeTests"

# Run parallel tests method
./gradlew test --tests "TestRunner.testParallel"
```

## Test Reports

After running tests, reports are generated in multiple locations:

| Report Type | Location |
|-------------|----------|
| Cucumber HTML Report | `target/cucumber-reports/cucumber-html-reports/overview-features.html` |
| Karate HTML Report | `build/karate-reports_*/karate-summary.html` |
| JUnit Report | `build/reports/tests/test/index.html` |
| Log File | `target/karate.log` |

### Open Cucumber Report (Mac)
```bash
open target/cucumber-reports/cucumber-html-reports/overview-features.html
```

### Open Karate Report (Mac)
```bash
open build/karate-reports_*/karate-summary.html
```

## Configuration

### Environment Configuration (JSON)

Each environment has its own JSON config file in `src/test/resources/config/`:

**dev-config.json** (example):
```json
{
  "baseUrl": "https://jsonplaceholder.typicode.com",
  "authToken": "dev-dummy-token-12345",
  "apiKey": "dev-api-key-abc123",
  "requestTimeout": 30000,
  "connectionTimeout": 10000,
  "testEmail": "dev-test@example.com"
}
```

### Global Properties

`config.properties` contains global settings:
```properties
# Parallel execution threads
parallel.threads=5

# Report configuration
report.title=Karate API Test Framework
report.output.dir=target/cucumber-reports

# Timeouts
default.request.timeout=30000
default.connection.timeout=10000
```

### Karate Configuration

`karate-config.js` automatically loads the appropriate JSON config based on environment:
```javascript
var configFile = 'classpath:config/' + env + '-config.json';
var envConfig = karate.read(configFile);
```

## Logging

Logging is configured via `logback-test.xml`. Logs show:
- Full HTTP request details (headers, body)
- Full HTTP response details (status, headers, body)
- Response time in milliseconds

### Sample Log Output
```
11:20:54.003 [Test worker] DEBUG com.intuit.karate - request:
1 > GET https://jsonplaceholder.typicode.com/posts
1 > Content-Type: application/json
1 > Accept: application/json

11:20:54.991 [Test worker] DEBUG com.intuit.karate - response time in milliseconds: 985
1 < 200
1 < Content-Type: application/json; charset=utf-8
```

### Adjust Log Level

Edit `logback-test.xml`:
```xml
<!-- Less verbose -->
<logger name="com.intuit.karate" level="INFO"/>

<!-- More verbose -->
<logger name="com.intuit.karate" level="TRACE"/>
```

## Test Tags

| Tag | Description |
|-----|-------------|
| `@smokeTest` | Smoke test scenarios |
| `@ignore` | Skipped tests |

### Adding Tags to Feature Files
```gherkin
@smokeTest
Feature: My API Tests

  Scenario: Test something
    Given path 'endpoint'
    When method GET
    Then status 200
```

## Available Test Scenarios

| Feature File | Scenarios | Description |
|--------------|-----------|-------------|
| `GetRequestExample.feature` | 4 | GET requests, filtering, nested resources |
| `PostRequestExample.feature` | 4 | POST with static/dynamic data |
| `UserApiTests.feature` | 10 | User CRUD, nested resources |
| `TodoApiTests.feature` | 8 | Todo filtering, validation |
| `AlbumApiTests.feature` | 8 | Albums and photos |
| `CommentApiTests.feature` | 6 | Comments with validation |
| `DeleteApiTests.feature` | 9 | DELETE operations |
| `UpdateApiTests.feature` | 10 | PUT and PATCH operations |
| `LoginToPortal.feature` | 6 | Authentication (demo) |

**Total: 65 test scenarios**

## Writing New Tests

1. **Create a new feature file** in `src/test/resources/FeatureFiles/`:

```gherkin
@smokeTest
Feature: My New API Tests

  Background:
    * url baseUrl
    * configure headers = { 'Content-Type': 'application/json', 'Accept': 'application/json' }

  Scenario: Get all items
    Given path 'items'
    When method GET
    Then status 200
    And match response == '#[]'

  Scenario: Create new item
    Given path 'items'
    And request { "name": "Test Item", "value": 100 }
    When method POST
    Then status 201
    And match response contains { id: '#number' }
```

2. **Run your tests:**
```bash
./gradlew test -Dkarate.options="classpath:FeatureFiles/MyNewApiTests.feature"
```

## CI/CD with GitHub Actions

The project includes automated testing via GitHub Actions.

### Workflow Triggers
- Push to `main` or `develop` branches
- Pull requests to `main` or `develop`
- Manual trigger (workflow_dispatch)

### Workflow Features
- Matrix testing on Java 17 and Java 21
- Automatic artifact uploads (30-day retention)
- Test summary in GitHub Actions UI

### Accessing CI Reports
1. Go to **Actions** tab in GitHub
2. Click on workflow run
3. Download artifacts:
   - `junit-test-reports-java-{version}`
   - `cucumber-html-reports-java-{version}`
   - `karate-reports-java-{version}`

## Dependencies

| Dependency | Version | Purpose |
|------------|---------|---------|
| karate-junit5 | 1.4.1 | API testing framework |
| cucumber-reporting | 5.7.6 | HTML report generation |
| javafaker | 1.0.2 | Test data generation |
| jackson-databind | 2.15.3 | JSON parsing |
| logback-classic | 1.4.14 | Logging |
| commons-io | 2.15.1 | File utilities |

## Troubleshooting

### Tests fail with connection errors
```bash
# Check network and verify base URL
./gradlew test -Dkarate.env=dev --info
```

### Reports not generated
Ensure tests complete. Check `target/` and `build/` directories.

### Logs not visible in terminal
Verify `showStandardStreams = true` in `build.gradle` test block.

### Config file not found
Ensure JSON config files exist in `src/test/resources/config/` with correct naming:
- `dev-config.json`
- `staging-config.json`
- `prod-config.json`

## Quick Reference

```bash
# Run all tests
./gradlew clean test

# Run specific environment
./gradlew test -Dkarate.env=staging

# Run smoke tests
./gradlew test -Dkarate.options="--tags @smokeTest"

# Run specific feature
./gradlew test -Dkarate.options="classpath:FeatureFiles/users/UserApiTests.feature"

# View Cucumber report
open target/cucumber-reports/cucumber-html-reports/overview-features.html

# View logs
cat target/karate.log
```

## Additional Resources

- [Karate Documentation](https://github.com/karatelabs/karate)
- [Karate DSL Syntax](https://github.com/karatelabs/karate#syntax-guide)
- [Gradle Documentation](https://docs.gradle.org/)

## License

This project is open source and available for use.
