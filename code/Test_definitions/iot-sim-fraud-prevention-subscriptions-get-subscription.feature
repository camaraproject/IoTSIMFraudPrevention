Feature: CAMARA IoT SIM Fraud Prevention Subscriptions, vwip - Operation getSubscription

    # Input to be provided by the implementation to the tester
    #
    # Implementation indications:
    # * apiRoot: API root of the server URL
    #
    # Testing assets:
    # * An existing subscription created by the API consumer, and its subscription ID
    # * A valid access token with scope "iot-sim-fraud-prevention-subscriptions:read"
    #
    # References to OAS spec schemas refer to schemas specified in iot-sim-fraud-prevention-subscriptions.yaml

  Background: Common getSubscription setup
    Given an environment at "apiRoot"
    And the resource "/iot-sim-fraud-prevention-subscriptions/vwip/subscriptions/{subscriptionId}"
    And the path parameter "subscriptionId" is set to the ID of an existing subscription
    And the header "Authorization" is set to a valid access token with scope "iot-sim-fraud-prevention-subscriptions:read"
    And the header "x-correlator" complies with the schema at "#/components/schemas/XCorrelator"

######### Happy Path Scenarios #################################

  @iot_sim_fraud_prevention_subscriptions_get_success
  Scenario: Successfully retrieve an existing subscription
    Given an existing subscription created by the same API consumer
    When the HTTP GET request "getSubscription" is sent
    Then the response code is 200
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response body complies with the schema defined by "#/components/schemas/Subscription"
    And the response property "$.id" is not empty
    And the response property "$.types[0]" is not empty

  @iot_sim_fraud_prevention_subscriptions_get_success_event_type
  Scenario: Successfully retrieve a subscription with its event type
    Given an existing subscription created by the same API consumer
    And the subscription was created for "org.camaraproject.iot-sim-fraud-prevention-subscriptions.v0.imei-change"
    When the HTTP GET request "getSubscription" is sent
    Then the response code is 200
    And the response header "Content-Type" is "application/json"
    And the response body complies with the schema defined by "#/components/schemas/Subscription"
    And the response property "$.id" is not empty
    And the response property "$.types[0]" is "org.camaraproject.iot-sim-fraud-prevention-subscriptions.v0.imei-change"

######### Error Scenarios ######################################

  @iot_sim_fraud_prevention_subscriptions_get_400_invalid_subscription_id
  Scenario: Error response for a subscriptionId that does not comply with the schema
    Given the path parameter "subscriptionId" is set to a value that does not comply with the schema at "#/components/schemas/SubscriptionId"
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 400
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_401_no_authorization_header
  Scenario: Error response for no header "Authorization"
    Given the header "Authorization" is not sent
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_401_expired_access_token
  Scenario: Error response for expired access token
    Given the header "Authorization" is set to an expired access token
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_401_invalid_access_token
  Scenario: Error response for invalid access token
    Given the header "Authorization" is set to an invalid access token
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_403_missing_access_token_scope
  Scenario: Error response for missing access token scope
    Given the header "Authorization" is set to an access token that does not include scope "iot-sim-fraud-prevention-subscriptions:read"
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 403
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 403
    And the response property "$.code" is "PERMISSION_DENIED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_403_subscription_mismatch
  Scenario: Error response for an access token inconsistent with the requested subscription
    Given the header "Authorization" is set to a valid access token that is not consistent with the subscription identified by "subscriptionId"
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 403
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 403
    And the response property "$.code" is "SUBSCRIPTION_MISMATCH"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_get_404_subscription_not_found
  Scenario: Error response for a subscriptionId that does not identify an existing subscription
    Given the path parameter "subscriptionId" is compliant with the schema but does not identify an existing subscription
    When the HTTP GET request "getSubscription" is sent
    Then the response status code is 404
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 404
    And the response property "$.code" is "NOT_FOUND"
    And the response property "$.message" contains a user friendly text
