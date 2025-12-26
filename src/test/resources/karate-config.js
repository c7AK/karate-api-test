function fn() {
  var env = karate.env; // get system property 'karate.env'
  karate.log('karate.env system property was:', env);

  if (!env) {
    env = 'dev'; // default environment
  }

  // Read environment-specific configuration from JSON file
  var configFile = 'classpath:config/' + env + '-config.json';
  karate.log('Loading config from:', configFile);

  var envConfig;
  try {
    envConfig = karate.read(configFile);
  } catch (e) {
    karate.log('Failed to load config file:', configFile, '- falling back to dev');
    envConfig = karate.read('classpath:config/dev-config.json');
  }

  // Build the config object from JSON file
  var config = {
    env: env,
    baseUrl: envConfig.baseUrl,
    authToken: envConfig.authToken,
    apiKey: envConfig.apiKey,
    clientId: envConfig.clientId,
    clientSecret: envConfig.clientSecret,
    userServiceUrl: envConfig.userServiceUrl,
    postServiceUrl: envConfig.postServiceUrl,
    commentServiceUrl: envConfig.commentServiceUrl,
    requestTimeout: envConfig.requestTimeout,
    connectionTimeout: envConfig.connectionTimeout,
    readTimeout: envConfig.readTimeout,
    enableLogging: envConfig.enableLogging,
    enableRetry: envConfig.enableRetry,
    maxRetryCount: envConfig.maxRetryCount,
    defaultUserId: envConfig.defaultUserId,
    defaultPostId: envConfig.defaultPostId,
    testEmail: envConfig.testEmail,
    database: envConfig.database
  };

  // Allow system property overrides
  var baseUrlProp = java.lang.System.getProperty('base.url');
  if (baseUrlProp) {
    config.baseUrl = baseUrlProp;
  }

  var requestTimeoutProp = java.lang.System.getProperty('request.timeout');
  if (requestTimeoutProp) {
    config.requestTimeout = parseInt(requestTimeoutProp);
  }

  var authTokenProp = java.lang.System.getProperty('auth.token');
  if (authTokenProp) {
    config.authToken = authTokenProp;
  }

  var apiKeyProp = java.lang.System.getProperty('api.key');
  if (apiKeyProp) {
    config.apiKey = apiKeyProp;
  }

  // Configure Karate settings
  karate.configure('connectTimeout', config.connectionTimeout);
  karate.configure('readTimeout', config.readTimeout);

  karate.log('Environment:', env);
  karate.log('Base URL:', config.baseUrl);

  return config;
}
