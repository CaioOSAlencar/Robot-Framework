############################################################################
#                     ROBOT FRAMEWORK API TESTING SUITE                    #
############################################################################
#
# Este arquivo implementa testes de API usando Robot Framework para a API 
# Reqres (https://reqres.in), seguindo as melhores práticas de automação.
#
# ESTRUTURA DO ARQUIVO:
# ├── Settings    : Importações e configurações gerais
# ├── Variables   : Constantes e configurações da API  
# ├── Keywords    : Palavras-chave customizadas reutilizáveis
# └── Test Cases  : Casos de teste organizados por funcionalidade
#
# FUNCIONALIDADES TESTADAS:
# • CRUD completo (Create, Read, Update, Delete)
# • Autenticação e gerenciamento de tokens
# • Validação de estruturas JSON
# • Tratamento de erros (4xx, 5xx)
# • Fluxos de integração completos
#
# TAGS UTILIZADAS:
# • Por método: GET, POST, PUT, PATCH, DELETE
# • Por autenticação: Auth, NoAuth  
# • Por funcionalidade: Users, Resources, ErrorHandling
# • Por tipo: Integration, Flow
#
############################################################################

*** Settings ***
Documentation    Reqres API Testing Suite - Complete CRUD operations with authentication
...              Testing API endpoints following Robot Framework best practices
# Importar bibliotecas necessárias para testes de API
Library          RequestsLibrary    # Biblioteca principal para requisições HTTP
Library          Collections        # Para manipulação de dicionários e listas
Library          JSONLibrary        # Para validação e manipulação de JSON
Library          DateTime           # Para validações de timestamp e data
Library          String             # Para validações de string e regex
Library          OperatingSystem    # Para operações de sistema e arquivos

*** Variables ***
############################################################################
#                           CONFIGURAÇÕES DA API                          #
############################################################################
# Configurações da API
${BASE_URL}          https://reqres.in                # URL base da API Reqres
${LOGIN_EMAIL}       eve.holt@reqres.in               # Email para testes de login
${LOGIN_PASSWORD}    cityslicka                       # Senha para testes de login

# Configurações de Performance
${MAX_RESPONSE_TIME}    3000                           # Tempo máximo de resposta em ms
${TIMEOUT}              10                             # Timeout para requisições

# Dados para testes Data-Driven
@{VALID_USER_IDS}       1    2    3    4    5    6
@{INVALID_USER_IDS}     0    -1    999    abc    @#$
@{TEST_USERS}           morpheus    neo    trinity    agent_smith

*** Keywords ***
############################################################################
#                        KEYWORDS CUSTOMIZADOS                            #
############################################################################
# Keywords reutilizáveis para operações comuns nos testes
Create API Session
    [Documentation]    Create a session with the Reqres API base URL
    # Criar headers necessários incluindo a chave de API gratuita
    ${headers}=       Create Dictionary    Content-Type=application/json    x-api-key=reqres-free-v1
    # Criar sessão HTTP com nome 'reqres' para reutilização
    # verify=False desabilita verificação SSL para simplicidade em testes
    Create Session    reqres    ${BASE_URL}    verify=False    headers=${headers}

Get Auth Token
    [Documentation]    Login to get authentication token
    # Preparar dados de login em formato de dicionário
    ${login_data}=    Create Dictionary    email=${LOGIN_EMAIL}    password=${LOGIN_PASSWORD}
    # Fazer requisição POST para endpoint de login
    ${response}=      POST On Session    reqres    url=/api/login    json=${login_data}
    # Validar que o login foi bem-sucedido (status 200)
    Should Be Equal As Strings    ${response.status_code}    200
    # Extrair token da resposta JSON usando JSONPath
    ${token}=         Get Value From Json    ${response.json()}    $.token
    # Retornar o primeiro (e único) elemento da lista de tokens
    RETURN            ${token[0]}

Authenticated Header
    [Documentation]    Create authentication header with Bearer token
    [Arguments]       ${token}
    # Criar dicionário com header de autorização no formato Bearer
    ${headers}=       Create Dictionary    Authorization=Bearer ${token}
    RETURN            ${headers}

Validate Response Structure
    [Documentation]    Common validation for response structure
    [Arguments]       ${response}    ${expected_status}
    # Validar se o código de status HTTP está correto
    Should Be Equal As Strings    ${response.status_code}    ${expected_status}
    # Verificar se a resposta não está vazia
    Should Not Be Empty    ${response.json()}

Validate Response Time
    [Documentation]    Validate API response time is within acceptable limits
    [Arguments]       ${response}
    # Validar tempo de resposta (em milissegundos)
    Should Be True    ${response.elapsed.total_seconds() * 1000} < ${MAX_RESPONSE_TIME}
    Log    Response time: ${response.elapsed.total_seconds() * 1000}ms

Validate Email Format
    [Documentation]    Validate email format using regex
    [Arguments]       ${email}
    Should Match Regexp    ${email}    ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$

Validate Timestamp Format
    [Documentation]    Validate ISO timestamp format
    [Arguments]       ${timestamp}
    # Validar formato ISO 8601 (ex: 2023-01-01T12:00:00.000Z)
    Should Match Regexp    ${timestamp}    ^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}\\.\\d{3}Z$

Generate Random User Data
    [Documentation]    Generate random user data for testing
    ${timestamp}=     Get Current Date    result_format=%Y%m%d_%H%M%S
    ${random_name}=   Set Variable    user_${timestamp}
    ${random_job}=    Set Variable    job_${timestamp}
    ${user_data}=     Create Dictionary    name=${random_name}    job=${random_job}
    RETURN            ${user_data}

Validate User Data Structure
    [Documentation]    Comprehensive validation of user data structure
    [Arguments]       ${user_data}
    Dictionary Should Contain Key    ${user_data}    id
    Dictionary Should Contain Key    ${user_data}    email
    Dictionary Should Contain Key    ${user_data}    first_name
    Dictionary Should Contain Key    ${user_data}    last_name
    Dictionary Should Contain Key    ${user_data}    avatar
    # Validar tipos de dados
    Should Be True    isinstance($user_data['id'], int)
    Validate Email Format    ${user_data}[email]
    Should Not Be Empty    ${user_data}[first_name]
    Should Not Be Empty    ${user_data}[last_name]
    Should Match Regexp    ${user_data}[avatar]    ^https?://.*\.(jpg|jpeg|png|gif)$

# ===================== KEYWORDS PARA TEMPLATES E STRINGS =====================
Generate Large String
    [Arguments]    ${length}
    ${result}=    Evaluate    'x' * int(${length})
    RETURN    ${result}

Get User By ID Template
    [Documentation]    Template for testing valid user IDs
    [Arguments]       ${user_id}
    Create API Session
    ${response}=      GET On Session    reqres    url=/api/users/${user_id}
    Validate Response Structure    ${response}    200
    ${user_data}=     Get From Dictionary    ${response.json()}    data
    Should Be Equal As Strings    ${user_data}[id]    ${user_id}
    Log    Successfully retrieved user ID: ${user_id}

Get Invalid User By ID Template
    [Documentation]    Template for testing invalid user IDs
    [Arguments]       ${invalid_id}
    Create API Session
    ${response}=      GET On Session    reqres    url=/api/users/${invalid_id}    expected_status=404
    Should Be Equal As Strings    ${response.status_code}    404
    Log    Correctly handled invalid user ID: ${invalid_id}

*** Test Cases ***
############################################################################
#                              CASOS DE TESTE                             #
############################################################################
# Testes organizados por funcionalidade: GET, POST, PUT, PATCH, DELETE
# Cada teste inclui validações específicas e tratamento de erros

# ========================================================================
#                              TESTES GET                               
# ========================================================================
GET Users List - No Authentication Required
    [Documentation]    Test GET request to retrieve users list
    [Tags]            GET    NoAuth    Users
    # Estabelecer conexão com a API
    Create API Session
    # Fazer requisição GET com parâmetro de página
    ${response}=      GET On Session    reqres    url=/api/users    params=page=2
    # Validar estrutura básica da resposta
    Validate Response Structure    ${response}    200
    
    # === Validações específicas da estrutura de dados ===
    ${json_response}=    Set Variable    ${response.json()}
    # Verificar se contém os campos obrigatórios para lista de usuários
    Dictionary Should Contain Key    ${json_response}    data         # Lista de usuários
    Dictionary Should Contain Key    ${json_response}    page         # Página atual
    Dictionary Should Contain Key    ${json_response}    total        # Total de registros
    
    # Validar que a lista de usuários não está vazia
    ${data}=          Get From Dictionary    ${json_response}    data
    Should Not Be Empty    ${data}
    
    # Log para debugging e documentação
    Log    Response: ${json_response}

GET Single User - Valid ID
    [Documentation]    Test GET request for a specific user
    [Tags]            GET    NoAuth    SingleUser
    # Estabelecer conexão com a API
    Create API Session
    # Buscar usuário específico (ID 2)
    ${response}=      GET On Session    reqres    url=/api/users/2
    Validate Response Structure    ${response}    200
    
    # === Validações da estrutura de usuário individual ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    data
    ${user_data}=     Get From Dictionary    ${json_response}    data
    
    # Verificar campos obrigatórios do usuário
    Dictionary Should Contain Key    ${user_data}    id            # ID único
    Dictionary Should Contain Key    ${user_data}    email         # Email do usuário
    Dictionary Should Contain Key    ${user_data}    first_name    # Primeiro nome
    Dictionary Should Contain Key    ${user_data}    last_name     # Sobrenome
    
    Log    User Data: ${user_data}

GET Single User - Invalid ID (404)
    [Documentation]    Test GET request for non-existent user
    [Tags]            GET    NoAuth    ErrorHandling
    Create API Session
    # Testar com ID inexistente (23) - deve retornar 404
    # expected_status=404 informa que esperamos um erro 404
    ${response}=      GET On Session    reqres    url=/api/users/23    expected_status=404
    Should Be Equal As Strings    ${response.status_code}    404

# ========================================================================
#                             TESTES POST                               
# ========================================================================

POST Create User
    [Documentation]    Test POST request to create a new user
    [Tags]            POST    NoAuth    CreateUser
    Create API Session
    # === Preparar dados para criação de usuário ===
    ${user_data}=     Create Dictionary    name=morpheus    job=leader
    # Fazer requisição POST para criar usuário
    ${response}=      POST On Session    reqres    url=/api/users    json=${user_data}
    # Esperar status 201 (Created) para criação bem-sucedida
    Validate Response Structure    ${response}    201
    
    # === Validar resposta da criação ===
    ${json_response}=    Set Variable    ${response.json()}
    # Verificar se a resposta contém os campos esperados
    Dictionary Should Contain Key    ${json_response}    id           # ID gerado
    Dictionary Should Contain Key    ${json_response}    name         # Nome enviado
    Dictionary Should Contain Key    ${json_response}    job          # Job enviado  
    Dictionary Should Contain Key    ${json_response}    createdAt    # Timestamp de criação
    
    # === Validar se os dados enviados foram preservados ===
    Should Be Equal As Strings    ${json_response}[name]    morpheus
    Should Be Equal As Strings    ${json_response}[job]     leader
    
    Log    Created User: ${json_response}

# ========================================================================
#                         TESTES PUT E PATCH                            
# ========================================================================

PUT Update User
    [Documentation]    Test PUT request to update an existing user
    [Tags]            PUT    NoAuth    UpdateUser
    Create API Session
    # === Preparar dados para atualização completa ===
    # PUT substitui todos os dados do usuário
    ${update_data}=   Create Dictionary    name=morpheus    job=zion resident
    # Atualizar usuário com ID 2
    ${response}=      PUT On Session    reqres    url=/api/users/2    json=${update_data}
    # Esperar status 200 (OK) para atualização bem-sucedida
    Validate Response Structure    ${response}    200
    
    # === Validar resposta da atualização ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    name         # Nome atualizado
    Dictionary Should Contain Key    ${json_response}    job          # Job atualizado
    Dictionary Should Contain Key    ${json_response}    updatedAt    # Timestamp de atualização
    
    # === Verificar se os dados foram atualizados corretamente ===
    Should Be Equal As Strings    ${json_response}[name]    morpheus
    Should Be Equal As Strings    ${json_response}[job]     zion resident
    
    Log    Updated User: ${json_response}

PATCH Update User Partially
    [Documentation]    Test PATCH request to partially update user
    [Tags]            PATCH    NoAuth    UpdateUser
    Create API Session
    # === PATCH vs PUT: PATCH atualiza apenas campos específicos ===
    ${patch_data}=    Create Dictionary    job=resident
    # Atualizar apenas o campo 'job' do usuário ID 2
    ${response}=      PATCH On Session    reqres    url=/api/users/2    json=${patch_data}
    Validate Response Structure    ${response}    200
    
    # === Validar que apenas o campo especificado foi atualizado ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    job          # Campo atualizado
    Dictionary Should Contain Key    ${json_response}    updatedAt    # Timestamp
    Should Be Equal As Strings    ${json_response}[job]    resident
    
    Log    Patched User: ${json_response}

# ========================================================================
#                            TESTES DELETE                              
# ========================================================================

DELETE User
    [Documentation]    Test DELETE request to remove a user
    [Tags]            DELETE    NoAuth    DeleteUser
    Create API Session
    # Deletar usuário com ID 2
    ${response}=      DELETE On Session    reqres    url=/api/users/2
    # DELETE bem-sucedido retorna 204 (No Content)
    Should Be Equal As Strings    ${response.status_code}    204
    # Status 204 significa que não há conteúdo na resposta
    Should Be Empty    ${response.text}

# ========================================================================
#                        TESTES DE AUTENTICAÇÃO                         
# ========================================================================

POST Login - Get Authentication Token
    [Documentation]    Test login endpoint and retrieve authentication token
    [Tags]            POST    Auth    Login
    Create API Session
    # === Processo de autenticação ===
    # Usar keyword personalizado para obter token
    ${token}=         Get Auth Token
    Should Not Be Empty    ${token}
    # Token do Reqres tem tipicamente 17 caracteres
    Length Should Be    ${token}    17
    
    Log    Authentication Token: ${token}

POST Login - Invalid Credentials
    [Documentation]    Test login with invalid credentials
    [Tags]            POST    Auth    Login    ErrorHandling
    Create API Session
    # === Testar cenário de erro: credenciais inválidas ===
    ${invalid_data}=  Create Dictionary    email=invalid@test.com    password=wrongpass
    # expected_status=400 informa que esperamos erro 400 (Bad Request)
    ${response}=      POST On Session    reqres    url=/api/login    json=${invalid_data}    expected_status=400
    Should Be Equal As Strings    ${response.status_code}    400
    
    # === Validar que a resposta contém mensagem de erro ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    error

POST Register User - Successful
    [Documentation]    Test user registration with valid data
    [Tags]            POST    Auth    Register
    Create API Session
    # === Registrar novo usuário com dados válidos ===
    ${register_data}=    Create Dictionary    email=${LOGIN_EMAIL}    password=${LOGIN_PASSWORD}
    ${response}=         POST On Session    reqres    url=/api/register    json=${register_data}
    Validate Response Structure    ${response}    200
    
    # === Validar resposta do registro ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    id       # ID do usuário criado
    Dictionary Should Contain Key    ${json_response}    token    # Token de acesso

POST Register User - Missing Password
    [Documentation]    Test user registration with missing password
    [Tags]            POST    Auth    Register    ErrorHandling
    Create API Session
    # === Testar cenário de erro: senha ausente ===
    ${register_data}=    Create Dictionary    email=${LOGIN_EMAIL}
    # Registrar sem senha deve retornar erro 400
    ${response}=         POST On Session    reqres    url=/api/register    json=${register_data}    expected_status=400
    Should Be Equal As Strings    ${response.status_code}    400

# ========================================================================
#                          TESTES DE RECURSOS                           
# ========================================================================

GET Resources List
    [Documentation]    Test GET request to retrieve resources
    [Tags]            GET    NoAuth    Resources
    Create API Session
    # === Testar endpoint de recursos (diferentes de usuários) ===
    ${response}=      GET On Session    reqres    url=/api/unknown
    Validate Response Structure    ${response}    200
    
    # === Validar estrutura de recursos ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    data
    ${data}=          Get From Dictionary    ${json_response}    data
    Should Not Be Empty    ${data}

GET Single Resource
    [Documentation]    Test GET request for a specific resource
    [Tags]            GET    NoAuth    SingleResource
    Create API Session
    # === Buscar recurso específico (ID 2) ===
    ${response}=      GET On Session    reqres    url=/api/unknown/2
    Validate Response Structure    ${response}    200
    
    # === Validar estrutura do recurso individual ===
    ${json_response}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json_response}    data
    ${resource_data}=    Get From Dictionary    ${json_response}    data
    Dictionary Should Contain Key    ${resource_data}    id      # ID do recurso
    Dictionary Should Contain Key    ${resource_data}    name    # Nome do recurso

# ========================================================================
#                         TESTES DE INTEGRAÇÃO                          
# ========================================================================

Authentication Flow Test
    [Documentation]    Complete flow: Login, get token, use token (simulated)
    [Tags]            Auth    Flow    Integration
    Create API Session
    
    # === Fluxo completo de autenticação ===
    # Passo 1: Fazer login e obter token
    ${token}=         Get Auth Token
    Should Not Be Empty    ${token}
    
    # Passo 2: Criar headers com token de autenticação
    ${auth_headers}=  Authenticated Header    ${token}
    Dictionary Should Contain Key    ${auth_headers}    Authorization
    
    # Passo 3: Usar token em requisição (simulado)
    # NOTA: A API Reqres não requer autenticação real para a maioria dos endpoints,
    # mas este teste demonstra como usar o token obtido
    ${response}=      GET On Session    reqres    url=/api/users    headers=${auth_headers}
    Should Be Equal As Strings    ${response.status_code}    200
    
    Log    Successfully used authentication token in request

# ========================================================================
#                      TESTES DE PERFORMANCE                            
# ========================================================================

Performance Test - Response Time Validation
    [Documentation]    Test API response time is within acceptable limits
    [Tags]            Performance    GET    ResponseTime
    Create API Session
    ${response}=      GET On Session    reqres    url=/api/users
    Validate Response Structure    ${response}    200
    Validate Response Time    ${response}
    Log    Performance test passed - Response time within limits

Load Test - Multiple Concurrent Requests
    [Documentation]    Simulate multiple requests to test API load handling
    [Tags]            Performance    Load    Stress
    Create API Session
    FOR    ${i}    IN RANGE    5
        ${response}=    GET On Session    reqres    url=/api/users/${i+1}
        Should Be Equal As Strings    ${response.status_code}    200
        Validate Response Time    ${response}
    END
    Log    Load test completed - API handled multiple requests successfully

# ========================================================================
#                       TESTES DATA-DRIVEN                              
# ========================================================================


# ===================== DATA-DRIVEN TESTES CORRIGIDOS =====================
Data-Driven Test - Valid User IDs
    [Documentation]    Test multiple valid user IDs using test template
    [Tags]            DataDriven    GET    ValidIDs
    [Template]    Get User By ID Template
    1
    2
    3
    4
    5
    6

Data-Driven Test - Invalid User IDs
    [Documentation]    Test multiple invalid user IDs expecting 404 errors
    [Tags]            DataDriven    GET    InvalidIDs    ErrorHandling
    [Template]    Get Invalid User By ID Template
    0
    -1
    999
    abc
    @#$

Data-Driven Test - Create Multiple Users
    [Documentation]    Create multiple users with different data
    [Tags]            DataDriven    POST    CreateUsers
    Create API Session
    FOR    ${username}    IN    @{TEST_USERS}
        ${user_data}=    Create Dictionary    name=${username}    job=tester
        ${response}=     POST On Session    reqres    url=/api/users    json=${user_data}
        Validate Response Structure    ${response}    201
        Should Be Equal As Strings    ${response.json()}[name]    ${username}
        Log    Created user: ${username}
    END

# ========================================================================
#                        TESTES DE EDGE CASES                           
# ========================================================================

Edge Case - Empty Request Body
    [Documentation]    Test POST request with empty body
    [Tags]            EdgeCase    POST    EmptyBody    ErrorHandling
    Create API Session
    ${empty_data}=    Create Dictionary
    ${response}=      POST On Session    reqres    url=/api/users    json=${empty_data}
    # API aceita body vazio e retorna 201
    Should Be Equal As Strings    ${response.status_code}    201


Edge Case - Large Request Body
    [Documentation]    Test POST request with large data payload
    [Tags]            EdgeCase    POST    LargePayload
    Create API Session
    ${large_string}=    Generate Large String    1000
    ${large_data}=    Create Dictionary    name=${large_string}    job=${large_string}
    ${response}=      POST On Session    reqres    url=/api/users    json=${large_data}
    Should Be Equal As Strings    ${response.status_code}    201

Edge Case - Special Characters in Data
    [Documentation]    Test handling of special characters in request data
    [Tags]            EdgeCase    POST    SpecialChars
    Create API Session
    ${special_data}=  Create Dictionary    name=João@#$%    job=测试员
    ${response}=      POST On Session    reqres    url=/api/users    json=${special_data}
    Should Be Equal As Strings    ${response.status_code}    201
    Should Be Equal As Strings    ${response.json()}[name]    João@#$%


Edge Case - Very Long URL Path
    [Documentation]    Test API behavior with extremely long URL path
    [Tags]            EdgeCase    GET    LongURL    ErrorHandling
    Create API Session
    ${long_path}=     Generate Large String    100
    ${response}=      GET On Session    reqres    url=/api/users/${long_path}    expected_status=404
    Should Be Equal As Strings    ${response.status_code}    404

# ========================================================================
#                     TESTES DE VALIDAÇÃO AVANÇADA                      
# ========================================================================

Advanced Validation - Complete User Structure
    [Documentation]    Comprehensive validation of user data structure and types
    [Tags]            Validation    Advanced    UserStructure
    Create API Session
    ${response}=      GET On Session    reqres    url=/api/users/1
    Validate Response Structure    ${response}    200
    ${user_data}=     Get From Dictionary    ${response.json()}    data
    Validate User Data Structure    ${user_data}
    Log    Advanced user structure validation passed


Advanced Validation - Timestamp Formats
    [Documentation]    Validate timestamp formats in API responses
    [Tags]            Validation    Advanced    Timestamps
    Create API Session
    ${user_data}=     Generate Random User Data
    ${response}=      POST On Session    reqres    url=/api/users    json=${user_data}
    Validate Response Structure    ${response}    201
    ${created_at}=    Get From Dictionary    ${response.json()}    createdAt
    Validate Timestamp Format    ${created_at}
    Log    Timestamp validation passed: ${created_at}


Advanced Validation - Response Headers
    [Documentation]    Validate important HTTP response headers
    [Tags]            Validation    Advanced    Headers
    Create API Session
    ${response}=      GET On Session    reqres    url=/api/users
    Validate Response Structure    ${response}    200
    # Validar headers importantes
    Dictionary Should Contain Key    ${response.headers}    Content-Type
    Should Contain    ${response.headers}[Content-Type]    application/json
    Run Keyword If    'Content-Length' in ${response.headers}    Should Be True    int($response.headers['Content-Length']) > 0
    Log    Response headers validation passed

# ========================================================================
#                       TESTES DE SEGURANÇA                             
# ========================================================================


Security Test - SQL Injection Attempt
    [Documentation]    Test API resilience against SQL injection
    [Tags]            Security    SQLInjection    ErrorHandling
    Create API Session
    ${malicious_data}=    Create Dictionary    name='; DROP TABLE users; --    job=hacker
    ${response}=          POST On Session    reqres    url=/api/users    json=${malicious_data}    expected_status=any
    # API pode retornar 201 (Created) ou 403 (Forbidden)
    ${status_str}=    Convert To String    ${response.status_code}
    Should Contain    201 403    ${status_str}
    Run Keyword If    '${status_str}' == '201'    Should Be Equal As Strings    ${response.json()}[name]    '; DROP TABLE users; --


Security Test - XSS Attempt
    [Documentation]    Test API handling of XSS payloads
    [Tags]            Security    XSS    ErrorHandling
    Create API Session
    ${xss_payload}=   Create Dictionary    name=<script>alert('xss')</script>    job=<img src=x onerror=alert(1)>
    ${response}=      POST On Session    reqres    url=/api/users    json=${xss_payload}    expected_status=any
    # API pode retornar 201 (Created) ou 403 (Forbidden)
    ${status_str}=    Convert To String    ${response.status_code}
    Should Contain    201 403    ${status_str}
    Run Keyword If    '${status_str}' == '201'    Should Be Equal As Strings    ${response.json()}[name]    <script>alert('xss')</script>

############################################################################
#                               FIM DO ARQUIVO                            #
############################################################################
# Para executar estes testes:
# 
# Todos os testes:
#   robot reqres_api_tests.robot
#
# Por tags específicas:
#   robot --include GET reqres_api_tests.robot
#   robot --include Auth reqres_api_tests.robot
#
# Teste específico:
#   robot --test "POST Create User" reqres_api_tests.robot
#
# Os relatórios são gerados automaticamente:
# • log.html    - Log detalhado com cada passo
# • report.html - Resumo executivo  
# • output.xml  - Dados estruturados para CI/CD
############################################################################