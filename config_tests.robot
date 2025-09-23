############################################################################
#                    TESTES DE CONFIGURAÇÃO E UTILITÁRIOS                 #
############################################################################
#
# Este arquivo complementa o suite principal com testes de configuração,
# utilitários e cenários específicos de infraestrutura.
#
############################################################################

*** Settings ***
Documentation    Configuration and utility tests for API testing suite
Library          RequestsLibrary
Library          Collections
Library          JSONLibrary
Library          OperatingSystem
Library          DateTime

*** Variables ***
${BASE_URL}          https://reqres.in
${CONFIG_FILE}       config.json
${LOG_FILE}          api_test.log

*** Keywords ***
Setup Test Environment
    [Documentation]    Setup complete test environment with logging
    Create Directory    logs
    ${timestamp}=    Get Current Date    result_format=%Y-%m-%d_%H-%M-%S
    Set Global Variable    ${TEST_SESSION}    test_${timestamp}
    Log    Test environment setup completed for session: ${TEST_SESSION}

Create Test Configuration
    [Documentation]    Create configuration file for tests
    ${config}=    Create Dictionary
    ...    base_url=${BASE_URL}
    ...    timeout=30
    ...    max_retries=3
    ...    log_level=INFO
    ${config_json}=    Convert To Json    ${config}
    Create File    ${CONFIG_FILE}    ${config_json}
    Log    Configuration file created: ${CONFIG_FILE}

Load Test Configuration
    [Documentation]    Load configuration from file
    ${config_content}=    Get File    ${CONFIG_FILE}
    ${config}=    Convert String To Json    ${config_content}
    RETURN    ${config}

Cleanup Test Environment
    [Documentation]    Clean up test artifacts
    Remove File    ${CONFIG_FILE}
    Remove Directory    logs    recursive=True
    Log    Test environment cleaned up

*** Test Cases ***
Environment Setup Test
    [Documentation]    Test environment setup and cleanup
    [Tags]            Config    Setup    Environment
    Setup Test Environment
    File Should Exist    logs
    [Teardown]    Cleanup Test Environment

Configuration Management Test
    [Documentation]    Test configuration file creation and loading
    [Tags]            Config    FileHandling
    Create Test Configuration
    File Should Exist    ${CONFIG_FILE}
    ${loaded_config}=    Load Test Configuration
    Should Be Equal    ${loaded_config}[base_url]    ${BASE_URL}
    [Teardown]    Remove File    ${CONFIG_FILE}

API Health Check
    [Documentation]    Basic health check for API availability
    [Tags]            Health    Monitoring
    Create Session    health    ${BASE_URL}    verify=False
    ${response}=    GET On Session    health    url=/api/users/1
    Should Be Equal As Strings    ${response.status_code}    200
    Log    API health check passed - Service is available