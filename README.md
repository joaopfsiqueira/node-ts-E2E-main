# Documentação do Projeto - Microsserviço de Usuários

## Visão Geral

Este projeto consiste em um **microsserviço de gerenciamento de usuários** desenvolvido em Node.js com TypeScript. A aplicação expõe uma API REST que permite criar e buscar usuários, utilizando MongoDB como banco de dados.

A stack tecnológica inclui: **Node.js**, **TypeScript**, **Express**, **Mongoose**, **Vitest** e **Docker**.

---

## Arquitetura e Princípios SOLID

O projeto foi estruturado seguindo os princípios **SOLID** e uma arquitetura em camadas bem definida:

```
Controller → Service → Repository → Model (MongoDB)
```

### Princípios Aplicados

| Princípio | Aplicação no Projeto |
|-----------|---------------------|
| **Single Responsibility** | Cada classe possui uma única responsabilidade: `UserController` gerencia rotas HTTP, `UserService` contém regras de negócio, `UserRepository` acessa o banco de dados |
| **Open/Closed** | A classe `App` aceita um array de controllers, permitindo extensão sem modificação do código base |
| **Liskov Substitution** | Interfaces (`IController`, `IUserService`, `IUserRepository`) garantem que implementações podem ser substituídas sem quebrar o sistema |
| **Interface Segregation** | Interfaces específicas e enxutas para cada camada da aplicação |
| **Dependency Inversion** | Classes dependem de abstrações (interfaces) e não de implementações concretas. Exemplo: `UserController` recebe `IUserService` via construtor |

### Injeção de Dependências

O arquivo `server.ts` atua como **Composition Root**, onde todas as dependências são instanciadas e injetadas:

```typescript
const userRepository = new UserRepository();
const userService = new UserService(userRepository);
const userController = new UserController(userService);
```

---

## Test Suite

O projeto implementa **5 testes E2E** utilizando **Vitest** como test runner e **Supertest** para requisições HTTP. O banco de dados é simulado com **MongoMemoryServer**, garantindo isolamento entre testes.

### Testes Implementados

| Teste | Descrição | Arquivo |
|-------|-----------|---------|
| Health Check | Verifica se `/ping` retorna "pong" | `app.spec.ts` |
| Criar Usuário | POST `/users` cria usuário com sucesso | `users.controller.spec.ts` |
| Usuário Duplicado | POST `/users` retorna erro para username existente | `users.controller.spec.ts` |
| Buscar Usuário | GET `/users/username` retorna usuário existente | `users.controller.spec.ts` |
| Usuário Inexistente | GET `/users/username` retorna erro para usuário não encontrado | `users.controller.spec.ts` |

### Executar Testes

```bash
npm test              # Executa todos os testes
npm run test:coverage # Executa com relatório de cobertura
```

---

## Endpoints da API

| Método | Rota | Descrição |
|--------|------|-----------|
| GET | `/ping` | Health check - retorna "pong" |
| POST | `/users` | Cria novo usuário |
| GET | `/users/username` | Busca usuário por username |

---

## Pré-requisitos

Existem **duas formas** de executar o projeto. Escolha a que preferir:

### Opção 1: Docker (Recomendado)

Apenas o Docker precisa estar instalado. Não é necessário instalar Node.js, npm ou MongoDB.

| Requisito | Versão Mínima | Download |
|-----------|---------------|----------|
| Docker | 20.10+ | [docker.com](https://www.docker.com/get-started) |
| Docker Compose | 2.0+ | Incluído no Docker Desktop |

> **Vantagem:** Ambiente isolado e reproduzível. Ideal para quem não quer configurar dependências localmente.

### Opção 2: Execução Local

Requer a instalação do Node.js e MongoDB na máquina.

| Requisito | Versão Mínima | Download |
|-----------|---------------|----------|
| Node.js | 18.x ou superior | [nodejs.org](https://nodejs.org/) |
| npm | 9.x ou superior | Incluído no Node.js |
| MongoDB | 6.0+ | [mongodb.com](https://www.mongodb.com/try/download/community) |

> **Vantagem:** Ideal para desenvolvimento, com hot-reload via nodemon.

---

## Execução do Projeto

### Com Docker (Recomendado)

```bash
# Subir todos os containers (app + MongoDB)
docker-compose up -d

# Verificar se está rodando
curl http://localhost:3000/ping

# Ver logs da aplicação
docker-compose logs -f app

# Parar os containers
docker-compose down
```

Isso inicia a aplicação na porta 3000 junto com o MongoDB automaticamente.

### Localmente (requer Node.js e MongoDB)

```bash
# 1. Instalar dependências
npm install

# 2. Configurar variáveis de ambiente
cp .env-sample .env
# Edite o .env com a URI do seu MongoDB

# 3. Iniciar em modo desenvolvimento (com hot-reload)
npm run dev
```

Certifique-se de que o MongoDB está rodando localmente antes de iniciar a aplicação.

---

## Estrutura de Pastas

```
src/
├── controller/          # Controladores (rotas HTTP)
├── service/             # Regras de negócio
├── repositories/        # Acesso a dados
├── infra/mongoose/      # Configuração MongoDB e Models
└── utils/
    ├── interfaces/      # Contratos (interfaces TypeScript)
    ├── enum/            # Enumerações (HTTP status codes)
    └── errors/          # Classes de erro customizadas
```

---

## Conclusão

O projeto atende aos requisitos propostos, implementando um microsserviço funcional com:

- **Princípios SOLID** aplicados em toda a arquitetura
- **Test Suite** com 5 testes E2E (superando o mínimo de 3)
- **Containerização** com Docker para fácil deploy
- **Código limpo** e bem organizado em camadas

---

**Autor:** João Siqueira  
**Tecnologias:** Node.js, TypeScript, Express, MongoDB, Vitest, Docker
