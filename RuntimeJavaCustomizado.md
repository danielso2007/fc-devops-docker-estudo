- [JDeps e JLink — Análise e Criação de Runtime Java Customizado](#jdeps-e-jlink--análise-e-criação-de-runtime-java-customizado)
  - [Contexto Técnico](#contexto-técnico)
  - [JDeps — Análise de Dependências](#jdeps--análise-de-dependências)
    - [2.1 Análise básica](#21-análise-básica)
    - [2.2 Gerar lista de módulos](#22-gerar-lista-de-módulos)
    - [2.3 Análise Recursiva](#23-análise-recursiva)
  - [JLink — Criando Runtime Customizado](#jlink--criando-runtime-customizado)
    - [3.1 Exemplo Simples](#31-exemplo-simples)
    - [3.2 Flags Importantes](#32-flags-importantes)
  - [Fluxo Completo (jdeps + jlink)](#fluxo-completo-jdeps--jlink)
  - [Docker Multi-Stage com JLink](#docker-multi-stage-com-jlink)
- [syntax=docker/dockerfile:1.6](#syntaxdockerdockerfile16)
  - [Ganho Real de Tamanho](#ganho-real-de-tamanho)
  - [Cuidados Importantes](#cuidados-importantes)
    - [Dependências Dinâmicas](#dependências-dinâmicas)
    - [Verificar módulos no runtime criado](#verificar-módulos-no-runtime-criado)
    - [Aplicações Spring Boot](#aplicações-spring-boot)
  - [Segurança](#segurança)
  - [Integração com Distroless](#integração-com-distroless)
  - [Limitações](#limitações)
  - [Modelo Mental Correto](#modelo-mental-correto)
  - [Startup Otimizado para Microservices Spring Boot (Container-Aware)](#startup-otimizado-para-microservices-spring-boot-container-aware)


---

# JDeps e JLink — Análise e Criação de Runtime Java Customizado

Objetivo: reduzir tamanho do runtime, remover módulos desnecessários e criar imagem mínima para produção.

Base oficial:

- jdeps — [https://docs.oracle.com/en/java/javase/21/docs/specs/man/jdeps.html](https://docs.oracle.com/en/java/javase/21/docs/specs/man/jdeps.html)
- jlink — [https://docs.oracle.com/en/java/javase/21/docs/specs/man/jlink.html](https://docs.oracle.com/en/java/javase/21/docs/specs/man/jlink.html)
- JEP 220 (Modular Runtime)
- JEP 261 (Java Platform Module System)

## Contexto Técnico

Desde Java 9 (JPMS), o JDK é modular.

Exemplo:
```
java.base
java.sql
java.logging
java.xml
...
```

Aplicação normalmente usa apenas parte disso.

Problema:

> Runtime completo contém módulos não utilizados → aumenta tamanho e superfície de ataque.

## JDeps — Análise de Dependências

`jdeps` analisa bytecode e identifica dependências de módulos.

### 2.1 Análise básica
```bash
jdeps target/app.jar
```
Saída simplificada:
```
app.jar -> java.base
app.jar -> java.sql
app.jar -> java.logging
```

### 2.2 Gerar lista de módulos
```bash
jdeps \
  --print-module-deps \
  --ignore-missing-deps \
  target/app.jar
```
Exemplo saída:
```
java.base,java.sql,java.logging
```

Explicação dos parâmetros:
- `--print-module-deps` → imprime lista no formato adequado para jlink
- `--ignore-missing-deps` → ignora libs externas fora do módulo path

### 2.3 Análise Recursiva

Se sua aplicação usa dependências externas:
```bash
jdeps \
  --multi-release 21 \
  --recursive \
  --print-module-deps \
  target/app.jar
```
- `--recursive` → analisa dependências transitivas
- `--multi-release` → considera versão correta de classes

## JLink — Criando Runtime Customizado

`jlink` constrói uma imagem Java mínima contendo apenas módulos necessários.

### 3.1 Exemplo Simples
```bash
jlink \
  --add-modules java.base,java.sql,java.logging \
  --output custom-jre
```
Isso cria:
```
custom-jre/
 ├── bin/
 ├── lib/
 └── release
```
Tamanho reduzido drasticamente.

### 3.2 Flags Importantes
```bash
jlink \
  --add-modules java.base,java.sql \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre
```

Explicação:
- `--strip-debug` → remove debug symbols
- `--no-man-pages` → remove documentação
- `--no-header-files` → remove headers C
- `--compress=2` → compressão ZIP
- `--output` → diretório destino

## Fluxo Completo (jdeps + jlink)
```bash
jdeps \
  --recursive \
  --multi-release 21 \
  --print-module-deps \
  target/app.jar > modules.txt
```
Depois:
```bash
jlink \
  --add-modules $(cat modules.txt) \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre
```
Resultado:

Runtime mínimo específico da aplicação.

## Docker Multi-Stage com JLink
# syntax=docker/dockerfile:1.6
```dockerfile
FROM eclipse-temurin:21-jdk AS build

WORKDIR /app
COPY target/app.jar app.jar

RUN jdeps \
  --recursive \
  --multi-release 21 \
  --print-module-deps app.jar > modules.txt

RUN jlink \
  --add-modules $(cat modules.txt) \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre

FROM debian:bookworm-slim

WORKDIR /app

COPY --from=build /app/custom-jre ./jre
COPY target/app.jar app.jar

ENV PATH="/app/jre/bin:${PATH}"

ENTRYPOINT ["java","-jar","app.jar"]
```

## Ganho Real de Tamanho

Comparação típica:

|Runtime|Tamanho|
|--|--|
|JDK completo|~400MB|
|JRE padrão|~200MB|
|JLink custom|50–120MB|

## Cuidados Importantes
### Dependências Dinâmicas

Se biblioteca usa reflection (Spring, Hibernate), pode exigir módulos extras:

- java.naming
- java.xml
- jdk.unsupported

Teste sempre runtime final.

### Verificar módulos no runtime criado
```bash
./custom-jre/bin/java --list-modules
```
### Aplicações Spring Boot

Frequentemente exigem:
```
java.base
java.logging
java.sql
java.naming
java.management
java.xml
jdk.unsupported
```

## Segurança

Menos módulos →
- Menor superfície de ataque
- Menos código carregado
- Menos CVEs possíveis

## Integração com Distroless

Depois de gerar custom-jre, usar base mínima:
```dockerfile
FROM gcr.io/distroless/base-debian12

COPY custom-jre /jre
COPY app.jar /app.jar

ENV PATH="/jre/bin:${PATH}"

USER nonroot

ENTRYPOINT ["java","-jar","/app.jar"]
```

## Limitações

- Não funciona com Java 8
- Não remove dependências da aplicação
- Não substitui tuning de JVM
- Não é AOT

## Modelo Mental Correto
- `jdeps` → descobre módulos usados
- `jlink` → constrói runtime minimalista
- Docker multi-stage → remove JDK da imagem final
- Distroless → remove shell e ferramentas

## Startup Otimizado para Microservices Spring Boot (Container-Aware)

[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)