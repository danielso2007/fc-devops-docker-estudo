- [Startup Otimizado para Microservices Spring Boot (Container-Aware)](#startup-otimizado-para-microservices-spring-boot-container-aware)
  - [Problema Real de Startup](#problema-real-de-startup)
  - [JVM Otimizada para Containers](#jvm-otimizada-para-containers)
  - [Reduzindo Tempo de Compilação JIT](#reduzindo-tempo-de-compilação-jit)
  - [Class Data Sharing (CDS)](#class-data-sharing-cds)
    - [4.1 Gerar archive](#41-gerar-archive)
  - [Spring Boot — Lazy Initialization](#spring-boot--lazy-initialization)
  - [Desativar Autoconfigurações Desnecessárias](#desativar-autoconfigurações-desnecessárias)
  - [Spring Boot 3 + AOT (Ahead-of-Time)](#spring-boot-3--aot-ahead-of-time)
  - [JLink + Microservice](#jlink--microservice)
  - [Build Layered para Melhor Cache](#build-layered-para-melhor-cache)
  - [Desabilitar Logging Excessivo](#desabilitar-logging-excessivo)
  - [HikariCP Otimizado](#hikaricp-otimizado)
  - [JVM Flags Recomendadas para Microservices](#jvm-flags-recomendadas-para-microservices)
  - [GC Otimizado para Serviços Pequenos](#gc-otimizado-para-serviços-pequenos)
  - [Comparação de Estratégias](#comparação-de-estratégias)
  - [Estratégia Enterprise Recomendada](#estratégia-enterprise-recomendada)
  - [Arquitetura Otimizada Final](#arquitetura-otimizada-final)
  - [Métricas Esperadas](#métricas-esperadas)
  - [Modelo Mental Correto](#modelo-mental-correto)
  - [Runtime Java Customizado](#runtime-java-customizado)


---

# Startup Otimizado para Microservices Spring Boot (Container-Aware)

Objetivo: reduzir cold start, consumo inicial de memória e tempo até readiness, mantendo previsibilidade em ambiente Docker/Kubernetes.

Base técnica:

- JVM tuning container-aware
- Class loading & JIT
- Spring Boot lazy/init optimizations
- Layered JAR + CDS
- AOT (Spring Boot 3)
- JLink runtime

## Problema Real de Startup

Microservice Java tradicional:

- Inicialização do contexto Spring
- Classpath scanning
- Reflection
- Proxy generation
- JIT warmup
- Autoconfiguração excessiva

Resultado: 3–15 segundos facilmente.

## JVM Otimizada para Containers

Desde Java 10:
```bash
-XX:+UseContainerSupport
```
(Ativo por padrão no Java 17+)

Limitar heap proporcional:
```bash
-XX:MaxRAMPercentage=75
-XX:InitialRAMPercentage=50
```
Evita crescimento agressivo inicial.

## Reduzindo Tempo de Compilação JIT

Para microservices com vida curta:
```bash
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
```
Explicação:
- Compila apenas até nível C1 (mais rápido)
- Evita otimização profunda C2
- Melhor para cold start

Tradeoff:
- Leve perda de performance steady-state

## Class Data Sharing (CDS)

CDS permite pré-carregar classes já compiladas.

### 4.1 Gerar archive
```bash
java -Xshare:dump
```

Ou para aplicação específica:
```bash
java -Xshare:off \
     -XX:ArchiveClassesAtExit=app-cds.jsa \
     -jar app.jar
```
Depois iniciar com:
```bash
java -Xshare:on \
     -XX:SharedArchiveFile=app-cds.jsa \
     -jar app.jar
```
Benefício:
- Reduz tempo de class loading
- Reduz uso de memória

## Spring Boot — Lazy Initialization
```yaml
spring:
  main:
    lazy-initialization: true
```
Efeito:
- Beans instanciados apenas quando usados
- Startup mais rápido
- Pode atrasar primeira requisição

## Desativar Autoconfigurações Desnecessárias

Evitar starters desnecessários.

Exemplo:
```java
@SpringBootApplication(
  exclude = {
     SecurityAutoConfiguration.class
  }
)
```
Ou no `application.yml`:
```yaml
spring:
  autoconfigure:
    exclude: org.springframework.boot.autoconfigure.security.servlet.SecurityAutoConfiguration
```
Menos autoconfig → menos reflection.

## Spring Boot 3 + AOT (Ahead-of-Time)

Gerar otimizações AOT:
```bash
mvn -Pnative spring-boot:process-aot
```
Isso:
- Remove reflection dinâmica
- Gera código estático
- Reduz scanning
- Não é GraalVM, ainda roda na JVM.

## JLink + Microservice

Runtime menor → menos classes → startup mais rápido.

Fluxo:
```bash
jdeps --print-module-deps app.jar > modules.txt
jlink --add-modules $(cat modules.txt) ...
```
Menos módulos carregados → menos overhead.

## Build Layered para Melhor Cache

Separar dependências do código:
```dockerfile
COPY dependencies/ ./
COPY application/ ./
```
Quando só código muda:
- Container rebuild rápido
- Deploy mais rápido

## Desabilitar Logging Excessivo

Startup pode ser impactado por log.

No `application.yml`:
```yaml
logging:
  level:
    root: WARN
```
Menos I/O inicial.

## HikariCP Otimizado

Evitar inicialização agressiva:
```yaml
spring:
  datasource:
    hikari:
      minimum-idle: 0
      initialization-fail-timeout: 0
```
Não abrir conexões desnecessárias no boot.

## JVM Flags Recomendadas para Microservices
```dockerfile
ENTRYPOINT ["java",
 "-XX:+UseContainerSupport",
 "-XX:MaxRAMPercentage=75",
 "-XX:+TieredCompilation",
 "-XX:TieredStopAtLevel=1",
 "-XX:+UseG1GC",
 "-XX:MaxGCPauseMillis=200",
 "-jar","app.jar"]
```

## GC Otimizado para Serviços Pequenos

Para <2GB RAM:
```bash
-XX:+UseG1GC
```
Para muito baixo heap:
```bash
-XX:+UseSerialGC
```
SerialGC pode iniciar mais rápido em serviços pequenos.

## Comparação de Estratégias
|Estratégia|Impacto Startup|
|--|--|
|Lazy init|Alto|
|TieredStopAtLevel=1|Alto|
|CDS|Médio|
|JLink|Médio|
|AOT|Alto|
|Logging reduzido|Baixo|

## Estratégia Enterprise Recomendada

Combinação equilibrada:
- Spring Boot 3
- Lazy initialization
- JLink runtime
- TieredStopAtLevel=1
- G1GC
- Layered JAR
- Hikari mínimo-idle=0
- Distroless

## Arquitetura Otimizada Final
```
Build:
  Maven → Layered JAR → jdeps → jlink

Runtime:
  Distroless
  JVM container-aware
  Lazy beans
  Tiered C1
```

## Métricas Esperadas

Startup típico:

|Configuração|Tempo|
|--|--|
|Padrão|5–12s|
|Lazy + Tiered|2–5s|
|AOT + JLink|1–3s|

## Modelo Mental Correto

Startup Java depende de:
- Class loading
- Reflection
- JIT
- Bean initialization
- Database connection
- Logging

Otimização = reduzir ou postergar esses custos.

## Runtime Java Customizado

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)