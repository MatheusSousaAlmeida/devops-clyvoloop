# 🐾 ClyvoLoop — DevOps

> Infraestrutura em nuvem para a API veterinária ClyvoLoop: provisionamento de VM no Azure, containerização com Docker e Oracle XE, e deploy automatizado.

## 📋 Índice

- [Descrição do Projeto](#-descrição-do-projeto)
- [Benefícios para o Negócio](#-benefícios-para-o-negócio)
- [Arquitetura](#️-arquitetura)
- [Repositórios Utilizados](#-repositórios-utilizados)
- [Rotas da API](#-rotas-da-api)
- [Instalação — How To](#-instalação--how-to)
- [Dockerfile](#-dockerfile)
- [Docker Compose](#-docker-compose)
- [Script Azure CLI](#️-script-azure-cli)
- [Integrantes](#-integrantes)
- [Estrutura do Repositório](#-estrutura-do-repositório)
---

## 📖 Descrição do Projeto

O **ClyvoLoop DevOps** é o repositório de infraestrutura da ClyvoLoop API — uma API RESTful para gerenciamento veterinário desenvolvida em **ASP.NET Core 8** com **Oracle Database** e **Entity Framework Core**.

Este repositório contém todos os recursos necessários para provisionar, configurar e executar a solução completa em ambiente de nuvem Azure, utilizando Docker para containerização e isolamento dos serviços.

**Stack de infraestrutura:**

| Camada | Tecnologia |
|---|---|
| Nuvem | Microsoft Azure (VM Ubuntu 24.04) |
| Provisionamento | Azure CLI |
| Containerização | Docker Engine + Docker Compose |
| Aplicação | ASP.NET Core 8 (.NET 8) |
| Banco de Dados | Oracle XE 21c (`gvenzl/oracle-xe`) |
| Documentação | Swagger / OpenAPI |

---

## 💼 Benefícios para o Negócio

### 🔁 Reprodutibilidade total
O ambiente é definido como código — qualquer pessoa sobe a solução completa com poucos comandos, sem configuração manual.

### ⚡ Deploy rápido e padronizado
O script `setup-azure.sh` automatiza desde a criação da VM até a instalação do Docker e Git, reduzindo o tempo de setup de horas para minutos.

### 🛡️ Segurança por padrão
A aplicação roda com um **usuário sem privilégios administrativos** (`appuser`) dentro do container, seguindo o princípio do menor privilégio.

### 💾 Dados persistentes e seguros
O banco Oracle utiliza um **volume Docker nomeado** (`oracle-data`), garantindo que os dados sobrevivam a reinicializações e recriações de container.

### 📈 Alta disponibilidade
Todos os containers são configurados com `restart: unless-stopped`, garantindo recuperação automática após falhas.

### 🔍 Observabilidade
A API expõe o Swagger UI publicamente na porta 8080, permitindo testes funcionais externos imediatos.

### 🗄️ Migrations automáticas
O container de migrations garante que as tabelas do banco sejam criadas automaticamente na primeira execução, sem necessidade de intervenção manual.

---

## 🏗️ Arquitetura

![alt text](/Images/image.png)
---


## 📦 Repositórios Utilizados

A entrega de DevOps utiliza dois repositórios:

| Repositório | Descrição | Link |
|---|---|---|
| DevOps ClyvoLoop | Repositório de infraestrutura contendo Dockerfile, Docker Compose, script Azure CLI, imagens e documentação da entrega DevOps. | `https://github.com/MatheusSousaAlmeida/devops-clyvoloop/` |
| ClyvoLoop API | Repositório da aplicação ASP.NET Core 8 utilizada na entrega. Contém o código-fonte da API RESTful, entidades, controllers, Entity Framework Core e migrations. | `https://github.com/GabrielCabralmm/ClyvoLoop-API` |

Durante o processo de implantação na VM Azure, o repositório da API .NET é clonado dentro do diretório `/opt/clyvoloop`, onde são adicionados os arquivos de Docker necessários para executar a solução em containers.
---

## 🔗 Rotas da API

Todas as entidades seguem o padrão REST com os métodos `GET`, `GET /{id}`, `POST`, `PUT /{id}` e `DELETE /{id}`.

| Recurso | Rota base | Descrição |
|---|---|---|
| Tutor | `/api/tutor` | Donos dos pets |
| Pet | `/api/pet` | Animais cadastrados |
| Clínica | `/api/clinica` | Clínicas veterinárias |
| Doutor | `/api/doutor` | Veterinários |
| Consulta | `/api/consulta` | Consultas |
| Exame | `/api/exame` | Exames realizados |
| Medicamento | `/api/medicamento` | Medicamentos prescritos |
| Vacina | `/api/vacina` | Vacinas aplicadas |
| Procedimento | `/api/procedimento` | Procedimentos veterinários |
| Acompanhamento | `/api/acompanhamento` | Acompanhamentos pós-consulta |
| Alerta | `/api/alerta` | Alertas e notificações |
| Vínculo Pet-Clínica | `/api/vinculo-pet-clinica` | Relação entre pets e clínicas |

### Exemplos de uso

```bash
# Criar um tutor
curl -X POST http://<IP>:8080/api/tutor \
  -H "Content-Type: application/json" \
  -d '{"nome": "João Silva", "email": "joao@email.com", "telefone": "11999999999", "cpf": "12345678901", "dataNascimento": "1990-01-01T00:00:00.000Z", "senha": "123456"}'

# Listar tutores
curl http://<IP>:8080/api/tutor

# Criar um pet
curl -X POST http://<IP>:8080/api/pet \
  -H "Content-Type: application/json" \
  -d '{"tutorId": 1, "nome": "Rex", "especie": "Cachorro", "raca": "Labrador", "sexo": "M", "dataNascimento": "2022-01-01T00:00:00.000Z", "peso": 28.5}'

# Deletar um tutor
curl -X DELETE http://<IP>:8080/api/tutor/1
```

Documentação interativa completa:
```
http://<IP>:8080/swagger
```

---

## 🚀 Instalação — How To

### Pré-requisitos

- Conta Azure com Azure CLI instalado e autenticado (`az login`)
- Git instalado na máquina local

### Passo 1 — Clonar este repositório

```bash
git clone https://github.com/<seu-usuario>/devops-clyvoloop.git
cd devops-clyvoloop
```

### Passo 2 — Provisionar a VM no Azure

```bash
bash vm/setup-azure.sh
```

O script executa em sequência:
- **Tarefa 1** — Cria o Resource Group e a VM Ubuntu 24.04
- **Tarefa 2** — Abre as portas 22, 80, 8080 e 1521 no NSG
- **Tarefa 3** — Instala o Docker Engine na VM
- **Tarefa 4** — Instala Git, nano, curl e demais ferramentas

Ao final exibe o **IP público e senha da VM**.

### Passo 3 — Conectar na VM via SSH

```bash
ssh azureuser@<IP_DA_VM>
```

### Passo 4 — Clonar o repositório da aplicação

```bash
cd /opt/clyvoloop
git clone https://github.com/GabrielCabralmm/ClyvoLoop-API.git .
```

### Passo 5 — Criar os arquivos Docker

```bash
# Criar o Dockerfile
nano /opt/clyvoloop/Dockerfile
# (colar o conteúdo da seção Dockerfile abaixo)

# Criar o docker-compose.yml
nano /opt/clyvoloop/docker-compose.yml
# (colar o conteúdo da seção Docker Compose abaixo)
```

### Passo 6 — Adicionar azureuser ao grupo docker

```bash
sudo usermod -aG docker azureuser
newgrp docker
```

### Passo 7 — Subir os containers

```bash
cd /opt/clyvoloop
docker compose up --d --build
```

O Docker irá:
1. Compilar a imagem da API (.NET 8)
2. Baixar a imagem do Oracle XE
3. Rodar as migrations automaticamente
4. Subir API + Oracle em background

### Passo 8 — Testar

Abra no navegador:
```
http://<IP_DA_VM>:8080/swagger
```

### Comandos úteis

```bash
# Ver status dos containers
docker compose ps

# Ver logs da API
docker logs -f clyvoloop-api

# Ver logs do Oracle
docker logs -f clyvoloop-oracle

# Verificar usuário sem privilégios
docker exec clyvoloop-api whoami

# Entrar no Oracle
docker exec -it clyvoloop-oracle sqlplus rm563230/201106@XEPDB1

# Parar tudo
docker compose down

# Inspecionar volume
docker volume inspect oracle-data
```

### Passo 9 — Ao final, deletar a VM

```bash
az group delete --name rg-clyvoloop --yes
```

---

## 🐳 Dockerfile

```dockerfile
# --- STAGE 1: Build ---
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY ClyvoLoop/ClyvoLoop.csproj ClyvoLoop/
RUN dotnet restore ClyvoLoop/ClyvoLoop.csproj

COPY ClyvoLoop/ ClyvoLoop/
WORKDIR /src/ClyvoLoop
RUN dotnet publish ClyvoLoop.csproj -c Release -o /app/publish --no-restore

# Instala o EF Tool para rodar migrations
RUN dotnet tool install --global dotnet-ef
COPY ClyvoLoop/ /src/ClyvoLoop/

# --- STAGE 2: Runtime ---
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app

# Instala o SDK apenas para rodar migrations
RUN apt-get update && apt-get install -y curl && \
    curl -sSL https://dot.net/v1/dotnet-install.sh | bash /dev/stdin --channel 8.0 --install-dir /usr/share/dotnet-sdk && \
    ln -s /usr/share/dotnet-sdk/dotnet /usr/local/bin/dotnet-sdk

RUN addgroup --system appgroup && adduser --system --ingroup appgroup appuser

COPY --from=build /app/publish .
COPY --from=build /src/ClyvoLoop /migrations
RUN chown -R appuser:appgroup /app /migrations

USER appuser

EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Development

ENTRYPOINT ["dotnet", "ClyvoLoop.dll"]
```

---

## 🐙 Docker Compose

```yml
services:

  oracle:
    image: gvenzl/oracle-xe:21-slim
    container_name: clyvoloop-oracle
    restart: unless-stopped
    environment:
      ORACLE_PASSWORD: Oracle123
      APP_USER: rm563230
      APP_USER_PASSWORD: 201106
    volumes:
      - oracle-data:/opt/oracle/oradata
    ports:
      - "1521:1521"
    networks:
      - clyvoloop-net
    healthcheck:
      test: ["CMD-SHELL", "healthcheck.sh"]
      interval: 30s
      timeout: 10s
      retries: 10
      start_period: 120s

  migrations:
    image: mcr.microsoft.com/dotnet/sdk:8.0
    working_dir: /src/ClyvoLoop
    volumes:
      - .:/src
    environment:
      ConnectionStrings__Oracle: "User Id=rm563230;Password=201106;Data Source=oracle:1521/XEPDB1;"
    command: >
      bash -c "dotnet tool install --global dotnet-ef &&
               export PATH=$$PATH:/root/.dotnet/tools &&
               dotnet restore &&
               dotnet ef database update"
    depends_on:
      oracle:
        condition: service_healthy
    networks:
      - clyvoloop-net

  api:
    build:
      context: .
      dockerfile: Dockerfile
    image: clyvoloop-api:latest
    container_name: clyvoloop-api
    restart: unless-stopped
    ports:
      - "8080:8080"
    environment:
      ASPNETCORE_ENVIRONMENT: Development
      ASPNETCORE_URLS: http://+:8080
      ConnectionStrings__Oracle: "User Id=rm563230;Password=201106;Data Source=oracle:1521/XEPDB1;"
    depends_on:
      migrations:
        condition: service_completed_successfully
    networks:
      - clyvoloop-net

volumes:
  oracle-data:
    name: oracle-data
    driver: local

networks:
  clyvoloop-net:
    driver: bridge
```

---

## ☁️ Script Azure CLI

O script `vm/setup-azure.sh` realiza as 4 tarefas em sequência:

- **Tarefa 1** — Provisiona a VM Linux no Azure (Ubuntu 24.04, Standard_D2s_v3, canadacentral)
- **Tarefa 2** — Abre as portas necessárias (22, 80, 8080, 1521)
- **Tarefa 3** — Instala o Docker Engine na VM
- **Tarefa 4** — Instala Git, nano, curl e demais ferramentas

---

## 👨‍💻 Integrantes

| Nome | RM |
|---|---|
| Enzo Monteiro Maciel | RM563734 |
| Gabriel Cabral Mendes Mariano | RM563230 |
| Matheus de Almeida Sousa | RM563557 |

---

## 📁 Estrutura do Repositório

```
devops-clyvoloop/

├── Docker/
│   ├── Dockerfile             ← Build multi-stage da API
│   └── docker-compose.yml     ← Sobe API + Oracle XE + migrations
├── Images/
│   └── image.png         ← Imagem da arquitetura
├── Script/
│   └── prov-VM.sh        ← Cria a VM, abre portas, instala Docker e Git
└── README.md
```
