- [BuildKit Cache Avançado para Maven (Docker)](#buildkit-cache-avançado-para-maven-docker)
  - [Problema Clássico](#problema-clássico)
  - [Ativar BuildKit](#ativar-buildkit)
  - [Estratégia 1 — Cache Maven com --mount=type=cache](#estratégia-1--cache-maven-com---mounttypecache)
  - [Como Ver Cache Sendo Reutilizado](#como-ver-cache-sendo-reutilizado)
  - [Estratégia 2 — Cache com ID Nomeado](#estratégia-2--cache-com-id-nomeado)
  - [Estratégia 3 — Cache Remoto (CI/CD)](#estratégia-3--cache-remoto-cicd)
  - [Estratégia 4 — Separar Dependências do Código](#estratégia-4--separar-dependências-do-código)
  - [Estratégia 5 — Cache de Wrapper Maven](#estratégia-5--cache-de-wrapper-maven)
  - [Estratégia 6 — Multi-Stage Final Limpo](#estratégia-6--multi-stage-final-limpo)
  - [Comparação de Tempo](#comparação-de-tempo)
  - [Limpeza de Cache](#limpeza-de-cache)
  - [Integração com JLink](#integração-com-jlink)
  - [Modelo Mental Correto](#modelo-mental-correto)
  - [Estratégia Enterprise Recomendada](#estratégia-enterprise-recomendada)
  - [Exemplo Final Completo](#exemplo-final-completo)


---

# BuildKit Cache Avançado para Maven (Docker)

Objetivo: reduzir drasticamente tempo de build de imagens Java, evitando baixar dependências Maven a cada docker build.

Base oficial:
- BuildKit → [https://docs.docker.com/build/buildkit/](https://docs.docker.com/build/buildkit/)
- Cache mounts → [https://docs.docker.com/build/cache/](https://docs.docker.com/build/cache/)
- Dockerfile frontend syntax → [https://github.com/moby/buildkit](https://github.com/moby/buildkit)

## Problema Clássico

Dockerfile tradicional:
```dockerfile
FROM maven:3.9-eclipse-temurin-21
WORKDIR /app
COPY . .
RUN mvn clean package
```
Problema:
- Toda vez que qualquer arquivo muda → invalida cache
- Maven baixa dependências novamente
- Build lento

## Ativar BuildKit

BuildKit precisa estar ativo.

Temporary:
```bash
DOCKER_BUILDKIT=1 docker build .
```
Ou permanente em /etc/docker/daemon.json:
```json
{
  "features": {
    "buildkit": true
  }
}
```
Reiniciar:
```bash
systemctl restart docker
```

## Estratégia 1 — Cache Maven com --mount=type=cache

Dockerfile moderno:
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copia apenas pom primeiro
COPY pom.xml .

# Cache Maven local
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -ntp dependency:resolve

# Copia código depois
COPY src ./src

RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -ntp clean package -DskipTests
```

🔎 O que acontece internamente?

`--mount=type=cache`:
- Cria diretório persistente no host
- Não vira layer da imagem
- Reutilizado entre builds
- Separado do filesystem final

Sem isso:
- `.m2` fica dentro da layer → invalida sempre

## Como Ver Cache Sendo Reutilizado

Build inicial:
```bash
docker build -t app .
```
Segundo build:

Você verá:
```
CACHED
```
E Maven não baixa dependências novamente.

## Estratégia 2 — Cache com ID Nomeado

Para builds paralelos:
```dockerfile
RUN --mount=type=cache,id=maven-cache,target=/root/.m2 \
    mvn clean package
```
`id=` permite compartilhar cache entre builds diferentes.

## Estratégia 3 — Cache Remoto (CI/CD)

BuildKit suporta export/import de cache.

Build com export:
```bash
docker buildx build \
  --cache-to=type=registry,ref=repo/app:buildcache,mode=max \
  --cache-from=type=registry,ref=repo/app:buildcache \
  -t repo/app:latest .
```
Explicação:
- `--cache-to` → envia cache para registry
- `--cache-from` → reutiliza cache existente
- `mode=max` → exporta todas camadas

Ideal para CI distribuído.

## Estratégia 4 — Separar Dependências do Código

Dockerfile otimizado:
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
COPY .mvn .mvn
COPY mvnw .

RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -ntp dependency:go-offline

COPY src ./src

RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw -B -ntp package -DskipTests
```

Por que usar `dependency:go-offline`?
- Baixa todas dependências antecipadamente
- Maximiza cache quando apenas código muda

## Estratégia 5 — Cache de Wrapper Maven

Se usar `mvnw`, também pode cachear:
```dockerfile
RUN --mount=type=cache,target=/root/.m2 \
    --mount=type=cache,target=/root/.cache \
    ./mvnw package
```

## Estratégia 6 — Multi-Stage Final Limpo

Imagem final não deve conter `.m2`.
```dockerfile
FROM eclipse-temurin:21-jre

WORKDIR /app
COPY --from=build /app/target/app.jar app.jar

ENTRYPOINT ["java","-jar","app.jar"]
```
Cache fica apenas no stage build.

## Comparação de Tempo

Projeto médio:

|Estratégia|Tempo médio|
|--|--|
|Sem cache|2–5 min|
|Cache local|20–40s|
|Cache remoto CI|30–60s|

## Limpeza de Cache

Ver caches:
```bash
docker builder prune
```
Remover cache antigo:
```bash
docker builder prune -a
```

## Integração com JLink

Cache + jdeps + jlink:

```dockerfile
RUN --mount=type=cache,target=/root/.m2 \
    mvn package -DskipTests

RUN jdeps --print-module-deps target/app.jar > modules.txt

RUN jlink \
  --add-modules $(cat modules.txt) \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre
```
Cache não interfere no runtime final.

## Modelo Mental Correto

BuildKit Cache:
- Não vira layer
- Persistente entre builds
- Compartilhável via registry
- Ideal para .m2, node_modules, apt cache

Camadas Docker:
- Imutáveis
- Baseadas em hash
- Invalidadas facilmente

## Estratégia Enterprise Recomendada

Para projetos Spring Boot:
1. Ativar BuildKit globalmente
2. Usar cache mount para .m2
3. Separar pom.xml de src
4. Usar dependency:go-offline
5. Exportar cache no CI
6. Multi-stage com runtime mínimo

## Exemplo Final Completo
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

FROM gcr.io/distroless/java21-debian12

WORKDIR /app
COPY --from=build /app/target/app.jar app.jar

USER nonroot

ENTRYPOINT ["java","-jar","app.jar"]
```
---
[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)
