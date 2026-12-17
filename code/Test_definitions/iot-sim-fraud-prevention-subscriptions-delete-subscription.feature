Feature: CAMARA IoT SIM Fraud Prevention Subscriptions, vwip - Operation deleteSubscription

    # Input to be provided by the implementation to the tester
    #
    # Implementation indications:
    # * apiRoot: API root of the server URL
    #
    # Testing assets:
    # * An existing subscription created by the API consumer, and its subscription ID
    # * A valid access token with scope "iot-sim-fraud-prevention-subscriptions:delete"
    #
    # References to OAS spec schemas refer to schemas specified in iot-sim-fraud-prevention-subscriptions.yaml

  Background: Common deleteSubscription setup
    Given an environment at "apiRoot"
    And the resource "/iot-sim-fraud-prevention-subscriptions/vwip/subscriptions/{subscriptionId}"
    And the path parameter "subscriptionId" is set to the ID of an existing subscription
    And the header "Authorization" is set to a valid access token with scope "iot-sim-fraud-prevention-subscriptions:delete"
    And the header "x-correlator" complies with the schema at "#/components/schemas/XCorrelator"

######### Happy Path Scenarios #################################

  @iot_sim_fraud_prevention_subscriptions_delete_success
  Scenario: Successfully delete an existing subscription
    Given an existing subscription created by the same API consumer
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response code is 204
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And no further notifications are sent to the sink of the deleted subscription

  @iot_sim_fraud_prevention_subscriptions_delete_async_success
  Scenario: Successfully accept an asynchronous subscription deletion
    Given an existing subscription created by the same API consumer
    And the subscription deletion is processed asynchronously
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response code is 202
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response body complies with the schema defined by "#/components/schemas/SubscriptionAsync"
    And the response property "$.id" is not empty

######### Error Scenarios ######################################

  @iot_sim_fraud_prevention_subscriptions_delete_400_invalid_subscription_id
  Scenario: Error response for a subscriptionId that does not comply with the schema
    Given the path parameter "subscriptionId" is set to a value that does not comply with the schema at "#/components/schemas/SubscriptionId"
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 400
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 400
    And the response property "$.code" is "INVALID_ARGUMENT"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_401_no_authorization_header
  Scenario: Error response for no header "Authorization"
    Given the header "Authorization" is not sent
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_401_expired_access_token
  Scenario: Error response for expired access token
    Given the header "Authorization" is set to an expired access token
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_401_invalid_access_token
  Scenario: Error response for invalid access token
    Given the header "Authorization" is set to an invalid access token
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 401
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 401
    And the response property "$.code" is "UNAUTHENTICATED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_403_missing_access_token_scope
  Scenario: Error response for missing access token scope
    Given the header "Authorization" is set to an access token that does not include scope "iot-sim-fraud-prevention-subscriptions:delete"
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 403
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 403
    And the response property "$.code" is "PERMISSION_DENIED"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_403_subscription_mismatch
  Scenario: Error response for an access token inconsistent with the requested subscription
    Given the header "Authorization" is set to a valid access token that is not consistent with the subscription identified by "subscriptionId"
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 403
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 403
    And the response property "$.code" is "SUBSCRIPTION_MISMATCH"
    And the response property "$.message" contains a user friendly text

  @iot_sim_fraud_prevention_subscriptions_delete_404_subscription_not_found
  Scenario: Error response for a subscriptionId that does not identify an existing subscription
    Given the path parameter "subscriptionId" is compliant with the schema but does not identify an existing subscription
    When the HTTP DELETE request "deleteSubscription" is sent
    Then the response status code is 404
    And the response header "Content-Type" is "application/json"
    And the response header "x-correlator" has same value as the request header "x-correlator"
    And the response property "$.status" is 404
    And the response property "$.code" is "NOT_FOUND"
    And the response property "$.message" contains a user friendly text
