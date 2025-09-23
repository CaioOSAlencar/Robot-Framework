############################################################################
#                      TESTES PARA INTEGRAÇÃO CONTÍNUA                    #
############################################################################
#
# Testes otimizados para execução em pipelines de CI/CD
# Focados em velocidade, confiabilidade e relatórios estruturados
#
############################################################################

*** Settings ***
Documentation    CI/CD optimized tests for automated pipelines
Library          RequestsLibrary
Library          Collections
Library          JSONLibrary
Test Setup       Setup CI Test
Test Teardown    Teardown CI Test

*** Variables ***
${BASE_URL}          https://reqres.in
${CI_TIMEOUT}        5
${RETRY_COUNT}       3

*** Keywords ***
Setup CI Test
    [Documentation]    Quick setup for CI environment
    Create Session    ci    ${BASE_URL}    verify=False    timeout=${CI_TIMEOUT}

Teardown CI Test
    [Documentation]    Cleanup after CI test
    Delete All Sessions

Retry On Failure
    [Documentation]    Retry mechanism for flaky tests
    [Arguments]    ${keyword}    @{args}
    FOR    ${attempt}    IN RANGE    ${RETRY_COUNT}
        ${status}    ${result}=    Run Keyword And Ignore Error    ${keyword}    @{args}
        Exit For Loop If    '${status}' == 'PASS'
        Sleep    1s
    END
    Should Be Equal    ${status}    PASS    Failed after ${RETRY_COUNT} attempts

*** Test Cases ***
CI Smoke Test - API Availability
    [Documentation]    Quick smoke test for CI pipeline
    [Tags]            CI    Smoke    Critical
    ${response}=    GET On Session    ci    url=/api/users/1
    Should Be Equal As Strings    ${response.status_code}    200

CI Regression Test - Core Functionality
    [Documentation]    Essential functionality test for regression
    [Tags]            CI    Regression    Core
    # Test GET
    ${response}=    GET On Session    ci    url=/api/users
    Should Be Equal As Strings    ${response.status_code}    200
    
    # Test POST
    ${data}=    Create Dictionary    name=ci_user    job=tester
    ${response}=    POST On Session    ci    url=/api/users    json=${data}
    Should Be Equal As Strings    ${response.status_code}    201

CI Performance Test - Response Time
    [Documentation]    Performance validation for CI
    [Tags]            CI    Performance    SLA
    ${response}=    GET On Session    ci    url=/api/users
    Should Be True    ${response.elapsed.total_seconds()} < 2.0
    Log    CI Performance: ${response.elapsed.total_seconds()}s

CI Reliability Test - With Retry
    [Documentation]    Test with retry mechanism for reliability
    [Tags]            CI    Reliability    Retry
    Retry On Failure    GET On Session    ci    url=/api/users/1