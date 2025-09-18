# Robot Framework API Testing Project

Este projeto implementa testes de API usando Robot Framework para a API Reqres (https://reqres.in), seguindo as melhores práticas de automação de testes.

## 🚀 Estrutura do Projeto

```
robot/
├── reqres_api_tests.robot    # Arquivo principal de testes
├── requirements.txt          # Dependências do projeto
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

### 🏷️ Tags Organizacionais
- `GET`, `POST`, `PUT`, `PATCH`, `DELETE`: Por método HTTP
- `Auth`, `NoAuth`: Por necessidade de autenticação
- `Users`, `Resources`: Por tipo de recurso
- `ErrorHandling`: Para casos de teste de erro

## 🛠️ Configuração e Execução

### Pré-requisitos
- Python 3.8+
- Ambiente virtual (venv) ativado

### Instalação
```bash
# Ativar ambiente virtual
.\.venv\Scripts\Activate.ps1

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

# Executar teste específico
robot --test "POST Create User" reqres_api_tests.robot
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

### Teste de Fluxo Integrado
- Login → Obter token → Usar token em requisição autenticada

## 🎯 Resultados

✅ **14 testes executados**  
✅ **14 testes aprovados**  
✅ **0 falhas**  
✅ **100% de sucesso**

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

---

*Projeto criado seguindo as melhores práticas de Robot Framework para testes de API*