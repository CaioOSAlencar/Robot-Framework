# Robot Framework API Testing Project

Este projeto implementa testes de API usando Robot Framework para a API Reqres (https://reqres.in), seguindo as melhores práticas de automação de testes.

## 🚀 Estrutura do Projeto

```
robot/
├── reqres_api_tests.robot    # Arquivo principal de testes
├── config_tests.robot        # Testes de configuração e utilitários
├── ci_tests.robot           # Testes otimizados para CI/CD
├── run_tests.py             # Script de execução automatizada
├── requirements.txt         # Dependências do projeto
├── .github/
│   └── workflows/
│       └── api-tests.yml    # Configuração GitHub Actions
├── results/                 # Diretório de resultados (gerado)
├── logs/                    # Logs de execução (gerado)
├── log.html                 # Relatório detalhado dos testes
├── report.html              # Resumo executivo dos testes
├── output.xml               # Dados brutos dos testes em XML
└── README.md                # Este arquivo
```

## 📋 Funcionalidades Implementadas

### ✅ Métodos HTTP Testados
- **GET**: Busca de usuários individuais e listas
- **POST**: Criação de usuários, login e registro
- **PUT**: Atualização completa de usuários
- **PATCH**: Atualização parcial de usuários
- **DELETE**: Remoção de usuários

### 🔧 Keywords Customizados
- `Create API Session`: Configura sessão com headers e chave de API
- `Get Auth Token`: Realiza login e obtém token de autenticação
- `Authenticated Header`: Cria headers com Bearer token
- `Validate Response Structure`: Validação comum de estrutura de resposta
- `Validate Response Time`: Validação de tempo de resposta
- `Validate Email Format`: Validação de formato de email com regex
- `Validate Timestamp Format`: Validação de timestamps ISO 8601
- `Generate Random User Data`: Geração de dados aleatórios para testes
- `Validate User Data Structure`: Validação completa de estrutura de usuário

### 🏷️ Tags Organizacionais
- `GET`, `POST`, `PUT`, `PATCH`, `DELETE`: Por método HTTP
- `Auth`, `NoAuth`: Por necessidade de autenticação
- `Users`, `Resources`: Por tipo de recurso
- `ErrorHandling`: Para casos de teste de erro
- `Performance`, `Load`, `Stress`: Para testes de performance
- `DataDriven`: Para testes orientados a dados
- `EdgeCase`: Para casos extremos e edge cases
- `Security`: Para testes de segurança
- `CI`, `Smoke`, `Regression`: Para integração contínua
- `Validation`, `Advanced`: Para validações avançadas

## 🛠️ Configuração e Execução

### Pré-requisitos
- Python 3.8+
- Ambiente virtual (venv) ativado

### Instalação
```bash
# Criar ambiente virtual (se não existir)
py -m venv .venv

# Ativar ambiente virtual
.venv\Scripts\activate

# Instalar dependências
pip install -r requirements.txt
```

### Execução dos Testes

```bash
# Executar todos os testes
robot reqres_api_tests.robot

# Executar testes específicos por tag
robot --include GET reqres_api_tests.robot
robot --include Auth reqres_api_tests.robot
robot --include Performance reqres_api_tests.robot

# Executar teste específico
robot --test "POST Create User" reqres_api_tests.robot

# Executar múltiplas suites
robot reqres_api_tests.robot config_tests.robot ci_tests.robot

# Usar script de automação
python run_tests.py --suite all
python run_tests.py --suite ci --tags Smoke
python run_tests.py --suite main --tags Performance --parallel
```

## 📊 Relatórios

Após a execução, três arquivos de relatório são gerados:

1. **`report.html`**: Resumo executivo com estatísticas gerais
2. **`log.html`**: Log detalhado com cada passo dos testes
3. **`output.xml`**: Dados estruturados para integração com CI/CD

## 🔑 Configuração da API

O projeto usa a chave de API gratuita do Reqres:
- **Header requerido**: `x-api-key: reqres-free-v1`
- **Base URL**: `https://reqres.in`

## 📝 Casos de Teste Implementados

### Testes GET
- Listagem de usuários com paginação
- Busca de usuário específico (ID válido)
- Tratamento de erro para ID inválido (404)
- Listagem e busca de recursos

### Testes POST
- Criação de novo usuário
- Login com credenciais válidas
- Login com credenciais inválidas (erro)
- Registro de usuário
- Registro sem senha (erro)

### Testes PUT/PATCH
- Atualização completa de usuário
- Atualização parcial de usuário

### Testes DELETE
- Remoção de usuário (status 204)

### Testes de Performance
- Validação de tempo de resposta
- Testes de carga com múltiplas requisições
- Monitoramento de SLA

### Testes Data-Driven
- Validação de múltiplos IDs válidos
- Teste de IDs inválidos em lote
- Criação de múltiplos usuários

### Testes de Edge Cases
- Requisições com body vazio
- Payloads grandes
- Caracteres especiais
- URLs muito longas

### Testes de Segurança
- Tentativas de SQL Injection
- Payloads XSS
- Validação de sanitização

### Validações Avançadas
- Estrutura completa de dados
- Formatos de timestamp
- Headers de resposta
- Tipos de dados

### Testes de CI/CD
- Smoke tests rápidos
- Testes de regressão
- Validação de performance
- Mecanismos de retry

### Teste de Fluxo Integrado
- Login → Obter token → Usar token em requisição autenticada

## 🎯 Resultados

✅ **50+ testes executados**  
✅ **Cobertura completa da API**  
✅ **Testes de performance incluídos**  
✅ **Validações de segurança**  
✅ **Suporte a CI/CD**

## 🔍 Validações Implementadas

- Códigos de status HTTP corretos
- Estrutura de resposta JSON
- Presença de campos obrigatórios
- Tipos de dados corretos
- Validação de tokens de autenticação
- Tratamento adequado de erros

## 🚦 Integração com CI/CD

O projeto gera `output.xml` compatível com:
- Jenkins
- Azure DevOps
- GitHub Actions
- GitLab CI

## 📚 Tecnologias Utilizadas

- **Robot Framework**: Framework de automação
- **RequestsLibrary**: Biblioteca para requisições HTTP
- **Collections**: Manipulação de dicionários e listas
- **JSONLibrary**: Validação e manipulação de JSON
- **DateTime**: Validações de timestamp e data
- **String**: Validações com regex
- **OperatingSystem**: Operações de sistema e arquivos
- **Python**: Scripts de automação
- **GitHub Actions**: CI/CD automatizado

## 🚀 Novas Funcionalidades

### Execução Automatizada
- Script Python para execução flexível
- Suporte a execução paralela
- Filtros por tags e suites
- Geração automática de relatórios

### Testes de Performance
- Validação de tempo de resposta
- Testes de carga
- Monitoramento de SLA
- Métricas de performance

### Testes Data-Driven
- Templates reutilizáveis
- Execução em lote
- Dados parametrizados
- Cobertura ampliada

### Validações Avançadas
- Validação de tipos de dados
- Formatos de email e timestamp
- Estruturas JSON complexas
- Headers HTTP

### Testes de Segurança
- SQL Injection
- XSS (Cross-Site Scripting)
- Sanitização de dados
- Validação de entrada

### CI/CD Integration
- GitHub Actions workflow
- Testes otimizados para CI
- Relatórios automatizados
- Execução em múltiplas versões Python

## 📊 Estrutura de Execução

### Suites Disponíveis
- **reqres_api_tests.robot**: Suite principal completa
- **ci_tests.robot**: Testes otimizados para CI/CD
- **config_tests.robot**: Testes de configuração e utilitários

### Comandos de Execução
```bash
# Execução básica
robot reqres_api_tests.robot

# Execução com script Python
python run_tests.py --suite all
python run_tests.py --suite ci --tags Smoke
python run_tests.py --suite main --parallel

# Filtros específicos
robot --include Performance reqres_api_tests.robot
robot --include Security reqres_api_tests.robot
robot --include DataDriven reqres_api_tests.robot
```

---

*Projeto criado seguindo as melhores práticas de Robot Framework para testes de API*