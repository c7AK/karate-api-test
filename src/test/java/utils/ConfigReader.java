package utils;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.io.InputStream;

/**
 * Utility class for reading JSON configuration files.
 * Reads environment-specific config from config/{env}-config.json files.
 */
public class ConfigReader {

    private static final ObjectMapper objectMapper = new ObjectMapper();
    private static JsonNode configNode;
    private static String currentEnv;

    /**
     * Load configuration for the specified environment
     */
    public static void loadConfig(String env) {
        if (env == null || env.isEmpty()) {
            env = "dev";
        }
        currentEnv = env;

        String configFile = "config/" + env + "-config.json";
        try (InputStream inputStream = ConfigReader.class.getClassLoader().getResourceAsStream(configFile)) {
            if (inputStream != null) {
                configNode = objectMapper.readTree(inputStream);
                System.out.println("Loaded JSON config for environment: " + env);
            } else {
                System.err.println("Config file not found: " + configFile + " - loading dev config");
                loadConfig("dev");
            }
        } catch (IOException e) {
            System.err.println("Error loading config: " + e.getMessage());
        }
    }

    /**
     * Load configuration based on system property or default
     */
    public static void loadConfig() {
        String env = System.getProperty("karate.env", "dev");
        loadConfig(env);
    }

    /**
     * Get the current environment
     */
    public static String getCurrentEnvironment() {
        return currentEnv;
    }

    /**
     * Get string value from config
     */
    public static String getString(String key) {
        if (configNode == null) {
            loadConfig();
        }
        JsonNode node = configNode.get(key);
        return node != null ? node.asText() : null;
    }

    /**
     * Get string value with default
     */
    public static String getString(String key, String defaultValue) {
        String value = getString(key);
        return value != null ? value : defaultValue;
    }

    /**
     * Get integer value from config
     */
    public static int getInt(String key, int defaultValue) {
        if (configNode == null) {
            loadConfig();
        }
        JsonNode node = configNode.get(key);
        return node != null ? node.asInt(defaultValue) : defaultValue;
    }

    /**
     * Get boolean value from config
     */
    public static boolean getBoolean(String key, boolean defaultValue) {
        if (configNode == null) {
            loadConfig();
        }
        JsonNode node = configNode.get(key);
        return node != null ? node.asBoolean(defaultValue) : defaultValue;
    }

    /**
     * Get nested value using dot notation (e.g., "database.host")
     */
    public static String getNestedString(String path) {
        if (configNode == null) {
            loadConfig();
        }
        String[] keys = path.split("\\.");
        JsonNode node = configNode;
        for (String key : keys) {
            if (node != null) {
                node = node.get(key);
            }
        }
        return node != null ? node.asText() : null;
    }

    /**
     * Get base URL
     */
    public static String getBaseUrl() {
        return getString("baseUrl");
    }

    /**
     * Get auth token
     */
    public static String getAuthToken() {
        return getString("authToken");
    }

    /**
     * Get API key
     */
    public static String getApiKey() {
        return getString("apiKey");
    }

    /**
     * Get request timeout
     */
    public static int getRequestTimeout() {
        return getInt("requestTimeout", 30000);
    }

    /**
     * Get connection timeout
     */
    public static int getConnectionTimeout() {
        return getInt("connectionTimeout", 10000);
    }

    /**
     * Get test email
     */
    public static String getTestEmail() {
        return getString("testEmail");
    }

    /**
     * Get database host
     */
    public static String getDatabaseHost() {
        return getNestedString("database.host");
    }

    /**
     * Get database port
     */
    public static int getDatabasePort() {
        if (configNode == null) {
            loadConfig();
        }
        JsonNode dbNode = configNode.get("database");
        if (dbNode != null) {
            JsonNode portNode = dbNode.get("port");
            return portNode != null ? portNode.asInt(5432) : 5432;
        }
        return 5432;
    }
}
