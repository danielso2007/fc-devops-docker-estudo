- [Otimização Adicional de JVM para Microservices (Spring Boot em Containers)](#otimização-adicional-de-jvm-para-microservices-spring-boot-em-containers)
  - [Container Awareness (Obrigatório)](#container-awareness-obrigatório)
  - [Heap Baseado em Percentual (Recomendado)](#heap-baseado-em-percentual-recomendado)
    - [Configuração recomendada:](#configuração-recomendada)
    - [O que fazem:](#o-que-fazem)
  - [GC Otimizado para Microservices](#gc-otimizado-para-microservices)
    - [3.1 G1GC (default Java 17+)](#31-g1gc-default-java-17)
    - [Ajuste de pausa:](#ajuste-de-pausa)
  - [3.2 SerialGC (para serviços pequenos)](#32-serialgc-para-serviços-pequenos)
    - [3.3 ZGC (latência ultra baixa)](#33-zgc-latência-ultra-baixa)
  - [Startup Otimizado (Cold Start)](#startup-otimizado-cold-start)
    - [4.1 Tiered Compilation Reduzida](#41-tiered-compilation-reduzida)
    - [4.2 Class Data Sharing (CDS)](#42-class-data-sharing-cds)
  - [Redução de Metaspace](#redução-de-metaspace)
  - [Limitação de Threads](#limitação-de-threads)
  - [GC Logging (Produção)](#gc-logging-produção)
  - [Ajuste para Spring Boot Web](#ajuste-para-spring-boot-web)
- [Memory Safety (Evitar OOM Killed)](#memory-safety-evitar-oom-killed)
  - [Off-Heap Considerações](#off-heap-considerações)
  - [Flags Recomendadas para Microservice Padrão](#flags-recomendadas-para-microservice-padrão)
  - [Perfil para Serviço Muito Pequeno (\<512MB)](#perfil-para-serviço-muito-pequeno-512mb)
  - [Perfil para Serviço de Alta Performance](#perfil-para-serviço-de-alta-performance)
  - [Monitoramento Importante](#monitoramento-importante)
  - [Comparação de Impacto](#comparação-de-impacto)
  - [Modelo Mental Correto](#modelo-mental-correto)


---

# Otimização Adicional de JVM para Microservices (Spring Boot em Containers)

Objetivo: configurar a JVM para:

Respeitar cgroups (CPU/memória)
- Melhorar cold start
- Controlar GC
- Reduzir footprint
- Ajustar comportamento para ambiente Docker/K8s

Base oficial:
- JVM Options Reference: [https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html](https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html)
- G1 GC Tuning: [https://docs.oracle.com/en/java/javase/21/gctuning/](https://docs.oracle.com/en/java/javase/21/gctuning/)
- Container awareness (JEP 343 / 351 / 444)

## Container Awareness (Obrigatório)

Desde Java 10, JVM entende cgroups automaticamente.

Verificar:
```bash
java -XX:+PrintFlagsFinal -version | grep UseContainerSupport
```
Deve estar:
```
bool UseContainerSupport = true
```
Se quiser forçar:
```bash
-XX:+UseContainerSupport
```
Função:
- Lê limites de /sys/fs/cgroup
- Ajusta heap e GC baseado na memória disponível

## Heap Baseado em Percentual (Recomendado)

Evitar usar `-Xmx` fixo em containers.

### Configuração recomendada:
```bash
-XX:InitialRAMPercentage=50
-XX:MaxRAMPercentage=75
```

### O que fazem:
- InitialRAMPercentage → tamanho inicial do heap
- MaxRAMPercentage → limite máximo proporcional

Exemplo:

Container com 1GB RAM:
- Heap máximo ≈ 750MB

## GC Otimizado para Microservices
### 3.1 G1GC (default Java 17+)
```bash
-XX:+UseG1GC
```

Recomendado para:
- Serviços com heap > 512MB
- Workloads web

### Ajuste de pausa:
```bash
-XX:MaxGCPauseMillis=200
```

Indica meta de pausa (não garantia).

## 3.2 SerialGC (para serviços pequenos)

Se heap < 512MB:
```bash
-XX:+UseSerialGC
```
Benefícios:
- Startup mais rápido
- Menos overhead
- Simples

### 3.3 ZGC (latência ultra baixa)

Para heap grande:
```bash
-XX:+UseZGC
```
Baixa latência (<10ms).

Requer:
- Java 17+
- Mais CPU disponível

## Startup Otimizado (Cold Start)
### 4.1 Tiered Compilation Reduzida
```bash
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
```

Explicação:
- Compila apenas até C1
- Evita otimizações profundas C2
- Startup mais rápido
- Ideal para microservices

### 4.2 Class Data Sharing (CDS)

Criar archive:
```bash
java -Xshare:off \
     -XX:ArchiveClassesAtExit=app-cds.jsa \
     -jar app.jar
```
Executar com:
```bash
java -Xshare:on \
     -XX:SharedArchiveFile=app-cds.jsa \
     -jar app.jar
```
Benefícios:
- Menos class loading
- Menor memória

## Redução de Metaspace

Controlar metaspace:
```bash
-XX:MaxMetaspaceSize=256m
```
Evita crescimento ilimitado.

## Limitação de Threads

Reduzir threads paralelas:
```bash
-XX:ActiveProcessorCount=2
```
Útil se container tem CPU limitada.

## GC Logging (Produção)

Java 17+:
```bash
-Xlog:gc*:file=/logs/gc.log:time,level,tags
```
Permite análise com GCViewer ou JDK Mission Control.

## Ajuste para Spring Boot Web

Configuração comum:
```bash
-XX:+UseContainerSupport
-XX:MaxRAMPercentage=75
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
-XX:+ExitOnOutOfMemoryError
```

Explicação adicional:

`ExitOnOutOfMemoryError`:
- Força container encerrar
- Permite orquestrador reiniciar

# Memory Safety (Evitar OOM Killed)

Nunca usar 100% da memória do container.

Exemplo Docker:
```bash
docker run \
  --memory=512m \
  app
```
JVM:
```bash
-XX:MaxRAMPercentage=75
```
Heap máximo ≈ 384MB.

Resto reservado para:
- Metaspace
- Threads
- Off-heap
- Native libs

## Off-Heap Considerações

Spring + Netty podem usar off-heap.

Controlar:
```bash
-XX:MaxDirectMemorySize=128m
```

## Flags Recomendadas para Microservice Padrão
```bash
java \
 -XX:+UseContainerSupport \
 -XX:InitialRAMPercentage=50 \
 -XX:MaxRAMPercentage=75 \
 -XX:+UseG1GC \
 -XX:MaxGCPauseMillis=200 \
 -XX:+TieredCompilation \
 -XX:TieredStopAtLevel=1 \
 -XX:+ExitOnOutOfMemoryError \
 -jar app.jar
```

## Perfil para Serviço Muito Pequeno (<512MB)
```bash
java \
 -XX:+UseContainerSupport \
 -XX:MaxRAMPercentage=70 \
 -XX:+UseSerialGC \
 -XX:+TieredCompilation \
 -XX:TieredStopAtLevel=1 \
 -jar app.jar
```

## Perfil para Serviço de Alta Performance
```bash
java \
 -XX:+UseContainerSupport \
 -XX:MaxRAMPercentage=80 \
 -XX:+UseG1GC \
 -XX:MaxGCPauseMillis=100 \
 -XX:+AlwaysPreTouch \
 -jar app.jar
```

AlwaysPreTouch:
- Aloca heap antecipadamente
- Evita page faults em runtime
- Aumenta startup

## Monitoramento Importante

Habilitar JFR:
```bash
-XX:StartFlightRecording=duration=5m,
filename=recording.jfr
```

Ferramenta:
- JDK Mission Control

## Comparação de Impacto

|Ajuste|Startup|Latência|Memória|
|--|--|--|--|
|TieredStopAtLevel=1|↑|↓ levemente|=|
|SerialGC|↑|↓|↓|
|G1GC|=|↑|=|
|ZGC|↓|↑↑|↑|
|MaxRAMPercentage|=|=|controlado|

## Modelo Mental Correto

Em container:
- Heap não é a única memória
- Off-heap importa
- Threads consomem stack
- GC precisa respeitar CPU limitada
- Orquestrador reinicia container em OOM

Otimização = equilíbrio entre:
- Startup
- Throughput
- Latência
- Consumo

---
[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[BuildKitCacheAvançadoparaMaven.md](BuildKitCacheAvançadoparaMaven.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)