- [Estratégia de Versionamento de Imagens Docker (Produção)](#estratégia-de-versionamento-de-imagens-docker-produção)
  - [Princípio Fundamental](#princípio-fundamental)
  - [Estrutura Recomendada de Tags](#estrutura-recomendada-de-tags)
  - [SemVer + Commit SHA (Recomendado)](#semver--commit-sha-recomendado)
  - [Build com Versionamento Dinâmico](#build-com-versionamento-dinâmico)
  - [Imutabilidade Real (Digest)](#imutabilidade-real-digest)
  - [Estratégias Comuns](#estratégias-comuns)
    - [🔹 Estratégia 1 — SemVer puro](#-estratégia-1--semver-puro)
    - [🔹 Estratégia 2 — SemVer + SHA (recomendado)](#-estratégia-2--semver--sha-recomendado)
    - [🔹 Estratégia 3 — Data baseada](#-estratégia-3--data-baseada)
    - [🔹 Estratégia 4 — SHA only](#-estratégia-4--sha-only)
  - [Política de Tags Recomendada](#política-de-tags-recomendada)
  - [Política de Branch](#política-de-branch)
  - [Controle de Imutabilidade no Registry](#controle-de-imutabilidade-no-registry)
  - [Estratégia para Spring Boot Microservices](#estratégia-para-spring-boot-microservices)
  - [Rollback Seguro](#rollback-seguro)
  - [Labels OCI (Metadata Importante)](#labels-oci-metadata-importante)
  - [Estratégia CI/CD Profissional](#estratégia-cicd-profissional)
  - [Erros Críticos Comuns](#erros-críticos-comuns)
  - [Versionamento de Base Image](#versionamento-de-base-image)
  - [Estratégia Enterprise Recomendada](#estratégia-enterprise-recomendada)
  - [Modelo Mental Correto](#modelo-mental-correto)

---

# Estratégia de Versionamento de Imagens Docker (Produção)

Objetivo: garantir imutabilidade, rastreabilidade, rollback seguro e compatibilidade **CI/CD** para imagens de microservices (ex: Spring Boot).

Base oficial:
- Docker Image Tagging: [https://docs.docker.com/engine/reference/commandline/tag/](https://docs.docker.com/engine/reference/commandline/tag/)
- OCI Image Spec: [https://github.com/opencontainers/image-spec](https://github.com/opencontainers/image-spec)
- Docker Distribution Spec: [https://github.com/opencontainers/distribution-spec](https://github.com/opencontainers/distribution-spec)

## Princípio Fundamental

Imagem Docker deve ser:
- Imutável
- Identificável unicamente
- Reproduzível
- Auditável

Nunca usar apenas:
```
latest
```
`latest` é apenas um alias mutável.

## Estrutura Recomendada de Tags

Estratégia profissional usa múltiplas tags por build:
```
app:1.4.2
app:1.4
app:1
app:1.4.2-abc1234
app:sha-abc1234
app:latest
```

## SemVer + Commit SHA (Recomendado)

Formato ideal:
```
<major>.<minor>.<patch>-<git-sha>
```
Exemplo:
```
1.4.2-a83f19c
```
Benefícios:
- Versão funcional (SemVer)
- Rastreabilidade exata do commit
- Rollback simples

## Build com Versionamento Dinâmico

Exemplo em CI:
```bash
VERSION=1.4.2
GIT_SHA=$(git rev-parse --short HEAD)

docker build -t repo/app:${VERSION}-${GIT_SHA} .
docker tag repo/app:${VERSION}-${GIT_SHA} repo/app:${VERSION}
docker tag repo/app:${VERSION}-${GIT_SHA} repo/app:latest
```
Push:
```bash
docker push repo/app:${VERSION}-${GIT_SHA}
docker push repo/app:${VERSION}
docker push repo/app:latest
```

## Imutabilidade Real (Digest)

Cada imagem possui digest SHA256:
```bash
docker inspect --format='{{index .RepoDigests 0}}' repo/app:1.4.2
```
Exemplo:
```
repo/app@sha256:98ac7f3...
```
Produção ideal usa:
```yaml
image: repo/app@sha256:98ac7f3...
```
Benefício:
- Totalmente imutável
- Protege contra retagging malicioso

## Estratégias Comuns
### 🔹 Estratégia 1 — SemVer puro
```
1.4.2
```
Simples, mas não rastreia commit.

### 🔹 Estratégia 2 — SemVer + SHA (recomendado)
```
1.4.2-a83f19c
```
Equilíbrio ideal.

### 🔹 Estratégia 3 — Data baseada
```
2025.01.20
```
Usado em ambientes enterprise tradicionais.

### 🔹 Estratégia 4 — SHA only
```
sha-a83f19c
```
Muito rastreável, pouco amigável.

## Política de Tags Recomendada
|Ambiente|Tag usada|
|--|--|
|Dev|branch-name|
|Homolog|1.4.2-rc1|
|Produção|1.4.2|
|Produção (deploy real)|digest|

## Política de Branch

Sugestão:
```
main → versões estáveis
develop → snapshots
feature/* → branch tag
```
Build feature branch:
```bash
docker build -t repo/app:feature-login-abc123 .
```
## Controle de Imutabilidade no Registry

Em registries corporativos:
- Habilitar “immutable tags”
- Bloquear overwrite de tag existente

Exemplo (Harbor, ECR, GitLab Registry).

## Estratégia para Spring Boot Microservices

Fluxo ideal:
```
Commit
  ↓
CI Build
  ↓
Tag SemVer+SHA
  ↓
Push registry
  ↓
Deploy via digest
```

## Rollback Seguro

Se versão anterior:
```
1.4.1-b72f19c
```
Rollback é apenas:
```yaml
image: repo/app:1.4.1-b72f19c
```
Sem rebuild.

## Labels OCI (Metadata Importante)

Adicionar metadata:
```dockerfile
LABEL org.opencontainers.image.version="1.4.2"
LABEL org.opencontainers.image.revision="a83f19c"
LABEL org.opencontainers.image.source="https://github.com/org/repo"
```
Spec OCI:
[https://github.com/opencontainers/image-spec/blob/main/annotations.md](https://github.com/opencontainers/image-spec/blob/main/annotations.md)

Permite auditoria e compliance.

## Estratégia CI/CD Profissional

Build com buildx:
```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t repo/app:${VERSION}-${GIT_SHA} \
  -t repo/app:${VERSION} \
  --push .
```
Multi-arch com tag única.

## Erros Críticos Comuns

- ❌ Usar apenas latest
- ❌ Reescrever tag de produção
- ❌ Deploy por tag mutável
- ❌ Não usar digest
- ❌ Não versionar base image

## Versionamento de Base Image

Nunca usar:
```dockerfile
FROM eclipse-temurin:21
```
Preferir:
```dockerfile
FROM eclipse-temurin:21.0.2_13-jre-jammy
```
Ou digest:
```dockerfile
FROM eclipse-temurin@sha256:...
```

## Estratégia Enterprise Recomendada

Para microservices Spring Boot:
```
Tag principal:
  1.4.2-a83f19c

Alias:
  1.4.2
  1.4
  1
  latest (somente produção)

Deploy:
  sempre via digest
```

## Modelo Mental Correto

Tag ≠ Imutável
Digest = Imutável

SemVer = compatibilidade funcional
SHA = rastreabilidade técnica

Ambos juntos = estratégia profissional.

---
[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

[BuildKit Cache Avançado para Maven (Docker)](BuildKitCacheAvançadoparaMaven.md)

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)

[Estratégia de Versionamento de Imagens Docker (Produção)](EstratégiaVersionamentoImagensDocker.md)

[Voltar](README.md)

