import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import net.masterthought.cucumber.Configuration;
import net.masterthought.cucumber.ReportBuilder;
import net.masterthought.cucumber.Reportable;
import net.masterthought.cucumber.json.support.Status;
import net.masterthought.cucumber.presentation.PresentationMode;
import org.apache.commons.io.FileUtils;
import org.junit.jupiter.api.Test;
import utils.PropertiesConfiguration;

import java.io.File;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Main Test Runner for Karate API Tests.
 * Executes all feature files in parallel and generates Cucumber HTML reports.
 */
public class TestRunner {

    private static final PropertiesConfiguration config = PropertiesConfiguration.getInstance();

    @Test
    void testParallel() {
        // Get configuration values
        int parallelThreads = config.getParallelThreads();
        String environment = config.getEnvironment();

        System.out.println("=".repeat(60));
        System.out.println("Starting Karate API Tests");
        System.out.println("Environment: " + environment);
        System.out.println("Parallel Threads: " + parallelThreads);
        System.out.println("=".repeat(60));

        // Run Karate tests
        Results results = Runner.path("classpath:FeatureFiles")
                .outputCucumberJson(true)
                .tags("~@ignore") // Exclude ignored tests
                .parallel(parallelThreads);

        // Generate Cucumber HTML Report
        generateCucumberReport(results.getReportDir(), environment);

        // Print summary
        printTestSummary(results);

        // Assert no failures
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    /**
     * Generate Cucumber HTML Report with enhanced configuration
     */
    public static void generateCucumberReport(String karateOutputPath, String environment) {
        Collection<File> jsonFiles = FileUtils.listFiles(new File(karateOutputPath), new String[]{"json"}, true);

        if (jsonFiles.isEmpty()) {
            System.out.println("No JSON files found for report generation");
            return;
        }

        List<String> jsonPaths = new ArrayList<>(jsonFiles.size());
        jsonFiles.forEach(file -> jsonPaths.add(file.getAbsolutePath()));

        // Configure report output directory
        String reportOutputDir = config.getReportOutputDir();
        File reportOutputDirectory = new File(reportOutputDir);

        // Create report configuration
        Configuration configuration = new Configuration(reportOutputDirectory, config.getReportTitle());

        // Set report metadata
        configuration.setBuildNumber("1.0.0");
        configuration.addClassifications("Environment", environment);
        configuration.addClassifications("Platform", System.getProperty("os.name"));
        configuration.addClassifications("Java Version", System.getProperty("java.version"));
        configuration.addClassifications("Test Framework", "Karate 1.4.1");

        // Configure presentation mode
        configuration.addPresentationModes(PresentationMode.PARALLEL_TESTING);
        configuration.addPresentationModes(PresentationMode.EXPAND_ALL_STEPS);

        // Set status colors (optional customization)
        configuration.setNotFailingStatuses(Collections.singleton(Status.SKIPPED));

        // Generate report
        ReportBuilder reportBuilder = new ReportBuilder(jsonPaths, configuration);
        Reportable result = reportBuilder.generateReports();

        // Log report location
        System.out.println("\n" + "=".repeat(60));
        System.out.println("Cucumber Report Generated:");
        System.out.println("Location: " + reportOutputDirectory.getAbsolutePath());
        System.out.println("Open: " + reportOutputDirectory.getAbsolutePath() + "/cucumber-html-reports/overview-features.html");
        System.out.println("=".repeat(60));

        if (result != null) {
            System.out.println("Features: " + result.getFeatures());
            System.out.println("Scenarios: " + result.getScenarios());
            System.out.println("Steps: " + result.getSteps());
        }
    }

    /**
     * Print test execution summary
     */
    private void printTestSummary(Results results) {
        System.out.println("\n" + "=".repeat(60));
        System.out.println("TEST EXECUTION SUMMARY");
        System.out.println("=".repeat(60));
        System.out.println("Features Run: " + results.getFeaturesTotal());
        System.out.println("Features Passed: " + results.getFeaturesPassed());
        System.out.println("Features Failed: " + results.getFeaturesFailed());
        System.out.println("-".repeat(60));
        System.out.println("Scenarios Run: " + results.getScenariosTotal());
        System.out.println("Scenarios Passed: " + results.getScenariosPassed());
        System.out.println("Scenarios Failed: " + results.getFailCount());
        System.out.println("-".repeat(60));
        System.out.println("Total Time: " + (results.getElapsedTime() / 1000.0) + " seconds");
        System.out.println("=".repeat(60));

        if (results.getFailCount() > 0) {
            System.out.println("\nFAILED SCENARIOS:");
            System.out.println(results.getErrorMessages());
        }
    }

    /**
     * Run tests with specific tag
     */
    public void runWithTag(String tag) {
        int parallelThreads = config.getParallelThreads();

        Results results = Runner.path("classpath:FeatureFiles")
                .outputCucumberJson(true)
                .tags(tag)
                .parallel(parallelThreads);

        generateCucumberReport(results.getReportDir(), config.getEnvironment());
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }

    /**
     * Run smoke tests only
     */
    @Test
    void runSmokeTests() {
        Results results = Runner.path("classpath:FeatureFiles")
                .outputCucumberJson(true)
                .tags("@smokeTest", "~@ignore")
                .parallel(config.getParallelThreads());

        generateCucumberReport(results.getReportDir(), config.getEnvironment());
        printTestSummary(results);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
