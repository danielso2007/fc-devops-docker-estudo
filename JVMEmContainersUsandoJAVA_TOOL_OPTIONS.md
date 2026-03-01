- [JVM em Containers usando JAVA\_TOOL\_OPTIONS](#jvm-em-containers-usando-java_tool_options)
    - [Guia Completo, Configurações, Exemplos e Referências](#guia-completo-configurações-exemplos-e-referências)
  - [O que é JAVA\_TOOL\_OPTIONS](#o-que-é-java_tool_options)
  - [Por que usar em containers?](#por-que-usar-em-containers)
  - [Configuração Base Recomendada (Microservices)](#configuração-base-recomendada-microservices)
  - [Explicação Técnica de Cada Flag](#explicação-técnica-de-cada-flag)
    - [`-XX:+UseContainerSupport`](#-xxusecontainersupport)
      - [🔹 `-XX:InitialRAMPercentage=50`](#--xxinitialrampercentage50)
      - [🔹 `-XX:MaxRAMPercentage=75`](#--xxmaxrampercentage75)
      - [🔹 `-XX:+UseG1GC`](#--xxuseg1gc)
      - [🔹 `-XX:MaxGCPauseMillis=200`](#--xxmaxgcpausemillis200)
      - [🔹 `-XX:+TieredCompilation`](#--xxtieredcompilation)
      - [🔹 `-XX:TieredStopAtLevel=1`](#--xxtieredstopatlevel1)
      - [🔹 `-XX:+ExitOnOutOfMemoryError`](#--xxexitonoutofmemoryerror)
  - [Como Definir em Docker](#como-definir-em-docker)
  - [Perfis Prontos](#perfis-prontos)
    - [🔹 Container 512MB](#-container-512mb)
    - [🔹 Container 1GB](#-container-1gb)
    - [🔹 Alta Performance (heap maior)](#-alta-performance-heap-maior)
  - [Logging de GC](#logging-de-gc)
  - [Verificando Aplicação das Flags](#verificando-aplicação-das-flags)
  - [Boas Práticas Críticas](#boas-práticas-críticas)
  - [Modelo Mental Correto](#modelo-mental-correto)
  - [Arquitetura Recomendada Final](#arquitetura-recomendada-final)


---

# JVM em Containers usando JAVA_TOOL_OPTIONS
### Guia Completo, Configurações, Exemplos e Referências

Objetivo:
- Padronizar configuração JVM em containers
- Garantir compatibilidade universal
- Evitar dependência de ENTRYPOINT customizado
- Permitir override simples em Docker/Kubernetes

Base oficial:
- Java Launcher Docs (Java 21):
[https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html](https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html)

(seção: JAVA_TOOL_OPTIONS Environment Variable)

## O que é JAVA_TOOL_OPTIONS

JAVA_TOOL_OPTIONS é uma variável de ambiente reconhecida automaticamente pela JVM.

Quando definida:
- É processada pelo launcher java
- Aplica flags antes dos argumentos da linha de comando
- Não precisa modificar ENTRYPOINT
- Funciona em qualquer imagem (inclusive distroless)

Ao iniciar a aplicação, a JVM imprime:
```bash
Picked up JAVA_TOOL_OPTIONS: ...
```

## Por que usar em containers?

Porque:
- ENTRYPOINT pode ser imutável
- Imagens distroless não têm shell
- Facilita configuração via Kubernetes
- Permite padronização em ambientes diferentes

Evita depender de:
```bash
java $JAVA_OPTS -jar app.jar
```

## Configuração Base Recomendada (Microservices)
```bash
-XX:+UseContainerSupport
-XX:InitialRAMPercentage=50
-XX:MaxRAMPercentage=75
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
-XX:+ExitOnOutOfMemoryError
```

## Explicação Técnica de Cada Flag
### `-XX:+UseContainerSupport`

Ativa leitura de cgroups.

Permite que JVM:
- Detecte memória limitada
- Detecte CPU limitada
- Ajuste GC dinamicamente

Desde Java 10 é default, mas manter explícito é boa prática.

#### 🔹 `-XX:InitialRAMPercentage=50`

Define heap inicial como 50% da memória do container.

Reduz realocação inicial.

#### 🔹 `-XX:MaxRAMPercentage=75`

Define heap máximo como 75% da memória do container.

Exemplo:
- Container com 512MB:
- Heap máximo ≈ 384MB
- Evita OOMKilled.

#### 🔹 `-XX:+UseG1GC`

GC default moderno.

Boa escolha para:

- APIs REST
- Aplicações com heap > 512MB

Alternativa para serviço pequeno:
```bash
-XX:+UseSerialGC
```
#### 🔹 `-XX:MaxGCPauseMillis=200`

Define meta de pausa GC.

Não é garantia, mas orienta heurística.

#### 🔹 `-XX:+TieredCompilation`
#### 🔹 `-XX:TieredStopAtLevel=1`

Reduz profundidade de compilação JIT.

Benefício:
- Startup mais rápido
- Ideal para microservices
- Leve perda de throughput steady-state

#### 🔹 `-XX:+ExitOnOutOfMemoryError`

Força encerramento do processo em OOM.

Permite que:
- Kubernetes reinicie pod
- Docker restart policy funcione

Evita estado degradado.

## Como Definir em Docker
Runtime:
```bash
docker run \
  --memory=512m \
  -e JAVA_TOOL_OPTIONS="\
    -XX:+UseContainerSupport \
    -XX:InitialRAMPercentage=50 \
    -XX:MaxRAMPercentage=75 \
    -XX:+UseG1GC \
    -XX:MaxGCPauseMillis=200 \
    -XX:+TieredCompilation \
    -XX:TieredStopAtLevel=1 \
    -XX:+ExitOnOutOfMemoryError" \
  imagem
```
Em Dockerfile:
```bash
ENV JAVA_TOOL_OPTIONS="\
 -XX:+UseContainerSupport \
 -XX:InitialRAMPercentage=50 \
 -XX:MaxRAMPercentage=75 \
 -XX:+UseG1GC \
 -XX:MaxGCPauseMillis=200 \
 -XX:+TieredCompilation \
 -XX:TieredStopAtLevel=1 \
 -XX:+ExitOnOutOfMemoryError"
```

6️⃣ Como Definir em Kubernetes
```yaml
env:
  - name: JAVA_TOOL_OPTIONS
    value: >
      -XX:+UseContainerSupport
      -XX:InitialRAMPercentage=50
      -XX:MaxRAMPercentage=75
      -XX:+UseG1GC
      -XX:MaxGCPauseMillis=200
      -XX:+TieredCompilation
      -XX:TieredStopAtLevel=1
      -XX:+ExitOnOutOfMemoryError
```

## Perfis Prontos
### 🔹 Container 512MB
```bash
-XX:+UseContainerSupport
-XX:MaxRAMPercentage=70
-XX:+UseSerialGC
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
-XX:+ExitOnOutOfMemoryError
```
### 🔹 Container 1GB
```bash
-XX:+UseContainerSupport
-XX:InitialRAMPercentage=50
-XX:MaxRAMPercentage=75
-XX:+UseG1GC
-XX:MaxGCPauseMillis=200
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
-XX:+ExitOnOutOfMemoryError
```
### 🔹 Alta Performance (heap maior)
```bash
-XX:+UseContainerSupport
-XX:MaxRAMPercentage=80
-XX:+UseG1GC
-XX:MaxGCPauseMillis=100
-XX:+AlwaysPreTouch
-XX:+ExitOnOutOfMemoryError
```

`AlwaysPreTouch`:
- Pre-aloca heap
- Reduz page faults
- Aumenta tempo de startup

## Logging de GC

Java 17+:
```bash
-Xlog:gc*:file=/logs/gc.log:time,level,tags
```

Permite análise posterior com:
- JDK Mission Control
- GCViewer

## Verificando Aplicação das Flags

Dentro do container:
```bash
java -XX:+PrintFlagsFinal -version
```
Ou:
```bash
jcmd <pid> VM.flags
```
Ou observar log inicial:
```
Picked up JAVA_TOOL_OPTIONS: ...
```

## Boas Práticas Críticas

1. Sempre limitar memória do container:
```bash
docker run --memory=512m
```
2. Nunca usar 100% do container para heap.
3. Evitar misturar com `_JAVA_OPTIONS`.
4. Evitar `-Xmx` fixo em ambientes dinâmicos.

## Modelo Mental Correto

Memória do container ≠ heap.

Memória total inclui:
- Heap
- Metaspace
- Threads stack
- Off-heap
- Native libs
- GC structures

Por isso:

`MaxRAMPercentage` é mais seguro que `-Xmx`.

## Arquitetura Recomendada Final
```
Container
 ├── Limite de memória (Docker/K8s)
 ├── JAVA_TOOL_OPTIONS
 ├── JVM container-aware
 ├── GC ajustado
 └── ExitOnOutOfMemoryError
```

📌 Conclusão Técnica

Para microservices Spring Boot em containers modernos:

- ✔ Use JAVA_TOOL_OPTIONS
- ✔ Use percentuais de memória
- ✔ Ajuste GC conforme heap
- ✔ Use TieredStopAtLevel=1 para startup
- ✔ Limite memória do container

---
[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[BuildKitCacheAvançadoparaMaven.md](BuildKitCacheAvançadoparaMaven.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)
