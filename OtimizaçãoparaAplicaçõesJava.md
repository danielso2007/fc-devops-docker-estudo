- [Otimização para Aplicações Java (Spring Boot)](#otimização-para-aplicações-java-spring-boot)
    - [Layered JAR + Cache Inteligente no Docker (explicação detalhada)](#layered-jar--cache-inteligente-no-docker-explicação-detalhada)
  - [Conceito: Por que Layered JAR?](#conceito-por-que-layered-jar)
  - [Gerando Layered JAR](#gerando-layered-jar)
    - [Build padrão:](#build-padrão)
    - [O que esse comando faz?](#o-que-esse-comando-faz)
  - [Dockerfile Otimizado com Camadas](#dockerfile-otimizado-com-camadas)
    - [🔎 Por que essa ordem importa?](#-por-que-essa-ordem-importa)
  - [Multi-Stage Build Inteligente](#multi-stage-build-inteligente)
    - [Explicação detalhada](#explicação-detalhada)
  - [Cache Inteligente com BuildKit](#cache-inteligente-com-buildkit)
    - [O que faz `--mount=type=cache`?](#o-que-faz---mounttypecache)
  - [Dockerfile Final Enterprise](#dockerfile-final-enterprise)
  - [Por que `dependency:go-offline`?](#por-que-dependencygo-offline)
  - [Resultado de Performance](#resultado-de-performance)
  - [Modelo Mental Correto](#modelo-mental-correto)
  - [Estratégia Ideal para Microservices](#estratégia-ideal-para-microservices)
  - [Erros Comuns](#erros-comuns)
  - [Arquitetura Final Recomendada](#arquitetura-final-recomendada)


---

# Otimização para Aplicações Java (Spring Boot)

### Layered JAR + Cache Inteligente no Docker (explicação detalhada)

Objetivo:
- Minimizar rebuild
- Maximizar cache do Docker
- Reduzir tempo de CI
- Manter imagem final enxuta

Base técnica:
- Spring Boot Layered JAR
- Docker layer cache
- BuildKit cache mount
- Multi-stage build

## Conceito: Por que Layered JAR?

Spring Boot gera um fat jar:
```
app.jar
 ├── BOOT-INF/classes
 ├── BOOT-INF/lib
 └── org/springframework/boot/loader
```
Problema:

Se qualquer classe muda → JAR inteiro muda → Docker invalida layer → rebuild completo.

Solução:

> Separar dependências do código da aplicação.

## Gerando Layered JAR

Spring Boot 2.3+ já suporta camadas.

### Build padrão:
```bash
mvn clean package -DskipTests
```
Extrair camadas:
```bash
java -Djarmode=layertools -jar target/app.jar extract
```
### O que esse comando faz?
- `-Djarmode=layertools` ativa modo especial do Spring Boot loader
- extract extrai camadas internas
- Cria diretórios:
```
dependencies/
spring-boot-loader/
snapshot-dependencies/
application/
```

Explicação:

|Diretório|Conteúdo|
|--|--|
|dependencies|libs estáveis|
|snapshot-dependencies|libs SNAPSHOT|
|spring-boot-loader|boot loader|
|application|seu código|

## Dockerfile Otimizado com Camadas
```dockerfile
# syntax=docker/dockerfile:1.6

FROM eclipse-temurin:21-jre AS runtime
WORKDIR /app

COPY dependencies/ ./dependencies/
COPY spring-boot-loader/ ./spring-boot-loader/
COPY snapshot-dependencies/ ./snapshot-dependencies/
COPY application/ ./application/

ENTRYPOINT ["java","org.springframework.boot.loader.JarLauncher"]
```

### 🔎 Por que essa ordem importa?

Docker calcula hash por instrução `COPY`.

Se você alterar apenas código:

- Apenas application/ muda
- As layers de dependências continuam cacheadas
- Build muito mais rápido

## Multi-Stage Build Inteligente

Separar build de runtime:
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copia pom primeiro
COPY pom.xml .

RUN mvn -B -ntp dependency:resolve

# Copia código depois
COPY src ./src

RUN mvn clean package -DskipTests

RUN java -Djarmode=layertools \
    -jar target/*.jar extract
```

### Explicação detalhada

`COPY pom.xml .`
- Se apenas código mudar, pom não muda
- Cache de dependências preservado

`mvn dependency:resolve`
- Baixa dependências antes do código
- Maximiza reutilização de cache

`COPY src`
- Apenas esta etapa invalida quando código muda

## Cache Inteligente com BuildKit

Ativar BuildKit:
```bash
DOCKER_BUILDKIT=1 docker build .
```
Dockerfile com cache Maven:
```dockerfile
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -ntp clean package -DskipTests
```

### O que faz `--mount=type=cache`?
- Cria diretório persistente fora da imagem
- Não vira layer
- Sobrevive entre builds
- Evita redownload de dependências

Sem isso:
- `.m2` fica dentro da layer
- Invalida a cada build

## Dockerfile Final Enterprise
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
COPY mvnw .
COPY .mvn .mvn

RUN --mount=type=cache,id=maven-cache,target=/root/.m2 \
    ./mvnw -B -ntp dependency:go-offline

COPY src ./src

RUN --mount=type=cache,id=maven-cache,target=/root/.m2 \
    ./mvnw -B -ntp clean package -DskipTests

RUN java -Djarmode=layertools \
    -jar target/*.jar extract


FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/dependencies/ ./
COPY --from=build /app/spring-boot-loader/ ./
COPY --from=build /app/snapshot-dependencies/ ./
COPY --from=build /app/application/ ./

ENTRYPOINT ["java","org.springframework.boot.loader.JarLauncher"]
```

## Por que `dependency:go-offline`?
```bash
mvn dependency:go-offline
```
Ele:
- Resolve dependências
- Baixa plugins
- Prepara build offline
- Melhora cache quando código muda

## Resultado de Performance

Projeto médio:

|Configuração|Build Time|
|--|--|
|Sem cache|3–5 min|
|Layered + pom first|1–2 min|
|+ BuildKit cache|20–40s|

## Modelo Mental Correto

Docker cache depende de:
- Ordem das instruções
- Mudança de arquivos copiados
- Hash do contexto

Maven cache depende de:
- `.m2`
- pom.xml
- versão das dependências

Spring layered jar depende de:
- Separação de libs vs código

## Estratégia Ideal para Microservices

Para times grandes:
- BuildKit ativado
- Cache Maven com id compartilhado
- Layered JAR
- Multi-stage
- Runtime mínimo (JRE ou JLink)
- Distroless opcional

## Erros Comuns

- ❌ `COPY . .` antes do `mvn dependency:resolve`
- ❌ Não usar BuildKit
- ❌ Não separar pom do código
- ❌ Usar imagem JDK em produção

## Arquitetura Final Recomendada
```
Stage Build
  ├── Cache Maven
  ├── Layered JAR
  └── Multi-stage

Stage Runtime
  ├── JRE mínimo
  ├── Apenas camadas necessárias
  └── ENTRYPOINT JarLauncher
```
---
[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[BuildKitCacheAvançadoparaMaven.md](BuildKitCacheAvançadoparaMaven.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)