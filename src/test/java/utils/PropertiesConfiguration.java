package utils;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

/**
 * Utility class for reading configuration properties from config.properties file.
 * This class provides methods to read global and environment-specific configurations.
 */
public class PropertiesConfiguration {

    private static final String CONFIG_FILE = "config/config.properties";
    private static Properties properties;
    private static PropertiesConfiguration instance;

    private PropertiesConfiguration() {
        loadProperties();
    }

    /**
     * Get singleton instance of PropertiesConfiguration
     */
    public static synchronized PropertiesConfiguration getInstance() {
        if (instance == null) {
            instance = new PropertiesConfiguration();
        }
        return instance;
    }

    /**
     * Load properties from the config file
     */
    private void loadProperties() {
        properties = new Properties();
        try (InputStream inputStream = getClass().getClassLoader().getResourceAsStream(CONFIG_FILE)) {
            if (inputStream != null) {
                properties.load(inputStream);
                System.out.println("Loaded configuration from: " + CONFIG_FILE);
            } else {
                System.err.println("Configuration file not found: " + CONFIG_FILE);
            }
        } catch (IOException e) {
            System.err.println("Error loading configuration: " + e.getMessage());
        }
    }

    /**
     * Get property value by key
     */
    public String getProperty(String key) {
        return properties.getProperty(key);
    }

    /**
     * Get property value with default
     */
    public String getProperty(String key, String defaultValue) {
        return properties.getProperty(key, defaultValue);
    }

    /**
     * Get property as integer
     */
    public int getIntProperty(String key, int defaultValue) {
        String value = properties.getProperty(key);
        if (value != null) {
            try {
                return Integer.parseInt(value.trim());
            } catch (NumberFormatException e) {
                return defaultValue;
            }
        }
        return defaultValue;
    }

    /**
     * Get property as boolean
     */
    public boolean getBooleanProperty(String key, boolean defaultValue) {
        String value = properties.getProperty(key);
        if (value != null) {
            return Boolean.parseBoolean(value.trim());
        }
        return defaultValue;
    }

    /**
     * Get the current environment
     */
    public String getEnvironment() {
        String env = System.getProperty("karate.env");
        if (env == null || env.isEmpty()) {
            env = getProperty("default.env", "dev");
        }
        return env;
    }

    /**
     * Get report title
     */
    public String getReportTitle() {
        return getProperty("report.title", "Karate API Test Framework");
    }

    /**
     * Get report name
     */
    public String getReportName() {
        return getProperty("report.name", "API Test Results");
    }

    /**
     * Get report output directory
     */
    public String getReportOutputDir() {
        return getProperty("report.output.dir", "target/cucumber-reports");
    }

    /**
     * Get parallel thread count
     */
    public int getParallelThreads() {
        return getIntProperty("parallel.threads", 5);
    }

    /**
     * Check if retry is enabled
     */
    public boolean isRetryEnabled() {
        return getBooleanProperty("retry.enabled", true);
    }

    /**
     * Get max retry attempts
     */
    public int getMaxRetryAttempts() {
        return getIntProperty("retry.max.attempts", 3);
    }

    /**
     * Check if logging is enabled
     */
    public boolean isLoggingEnabled() {
        return getBooleanProperty("logging.enabled", true);
    }

    /**
     * Get default request timeout
     */
    public int getDefaultRequestTimeout() {
        return getIntProperty("default.request.timeout", 30000);
    }

    /**
     * Get default connection timeout
     */
    public int getDefaultConnectionTimeout() {
        return getIntProperty("default.connection.timeout", 10000);
    }
}
