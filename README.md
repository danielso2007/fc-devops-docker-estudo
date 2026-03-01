# Fundamentos de Containers

- [Fundamentos de Containers](#fundamentos-de-containers)
  - [1. Containers vs Virtualização](#1-containers-vs-virtualização)
    - [Virtualização (Hypervisor)](#virtualização-hypervisor)
    - [Containers](#containers)
  - [2. Fundamentos do Kernel Linux](#2-fundamentos-do-kernel-linux)
  - [3. Namespaces (Isolamento)](#3-namespaces-isolamento)
    - [Tipos principais](#tipos-principais)
    - [Exemplo prático (sem Docker)](#exemplo-prático-sem-docker)
    - [Funcionamento interno](#funcionamento-interno)
  - [4. cgroups (Control Groups)](#4-cgroups-control-groups)
    - [Recursos controláveis](#recursos-controláveis)
    - [Exemplo manual (cgroup v2)](#exemplo-manual-cgroup-v2)
    - [Funcionamento interno](#funcionamento-interno-1)
  - [5. Union Filesystem (OverlayFS)](#5-union-filesystem-overlayfs)
    - [Conceito](#conceito)
    - [Copy-on-Write](#copy-on-write)
  - [6. OCI (Open Container Initiative)](#6-oci-open-container-initiative)
    - [Componentes reais no Docker](#componentes-reais-no-docker)
  - [7. Como um Container é Criado (Internamente)](#7-como-um-container-é-criado-internamente)
  - [8. Conceito Crítico: Container = Processo Isolado](#8-conceito-crítico-container--processo-isolado)
- [Construção Detalhada de Imagens — Dockerfile Internamente](#construção-detalhada-de-imagens--dockerfile-internamente)
  - [Conceito Formal de Imagem](#conceito-formal-de-imagem)
  - [O Que Acontece Durante `docker build`](#o-que-acontece-durante-docker-build)
  - [Cada Instrução Gera Uma Layer?](#cada-instrução-gera-uma-layer)
    - [Instruções que geram layer:](#instruções-que-geram-layer)
    - [Instruções que geram apenas metadata:](#instruções-que-geram-apenas-metadata)
  - [Exemplo Prático](#exemplo-prático)
  - [OverlayFS Durante Build](#overlayfs-durante-build)
  - [Cache de Build](#cache-de-build)
  - [BuildKit (Arquitetura Moderna)](#buildkit-arquitetura-moderna)
    - [Diferenças:](#diferenças)
    - [Exemplo avançado com BuildKit](#exemplo-avançado-com-buildkit)
  - [Multi-Stage Build](#multi-stage-build)
  - [Estrutura OCI Gerada](#estrutura-oci-gerada)
  - [ADD vs COPY (Internamente)](#add-vs-copy-internamente)
  - [CMD vs ENTRYPOINT](#cmd-vs-entrypoint)
  - [Como Docker Gera o ID da Imagem](#como-docker-gera-o-id-da-imagem)
  - [Melhorias Técnicas Importantes](#melhorias-técnicas-importantes)
  - [Segurança Durante Build](#segurança-durante-build)
  - [Resumo Interno](#resumo-interno)
- [Bind Mounts — Funcionamento Interno e Estudos Técnicos](#bind-mounts--funcionamento-interno-e-estudos-técnicos)
  - [Conceito](#conceito-1)
  - [Como Docker Implementa](#como-docker-implementa)
  - [Diferença: Bind Mount vs Volume](#diferença-bind-mount-vs-volume)
  - [Exemplo Técnico Controlado](#exemplo-técnico-controlado)
    - [Criar diretório no host](#criar-diretório-no-host)
    - [Executar container](#executar-container)
  - [Verificando no Kernel](#verificando-no-kernel)
  - [Tipos de Bind Mount](#tipos-de-bind-mount)
    - [Recursivo (rbind)](#recursivo-rbind)
  - [Problema Clássico: Sobrescrever Camadas](#problema-clássico-sobrescrever-camadas)
  - [Bind Mount em Arquivo Específico](#bind-mount-em-arquivo-específico)
  - [Bind Mount e Permissões (UID/GID)](#bind-mount-e-permissões-uidgid)
  - [Bind Mount e SELinux (Importante)](#bind-mount-e-selinux-importante)
  - [Performance](#performance)
  - [Segurança — Risco Crítico](#segurança--risco-crítico)
  - [Docker Compose](#docker-compose)
  - [Bind Propagation (Avançado)](#bind-propagation-avançado)
  - [Melhor Prática Técnica](#melhor-prática-técnica)
- [Estratégias Avançadas de Persistência com Volumes no Docker](#estratégias-avançadas-de-persistência-com-volumes-no-docker)
  - [Conceito Interno](#conceito-interno)
- [Lifecycle](#lifecycle)
- [Estratégia 1 — Volume Nomeado para Banco de Dados](#estratégia-1--volume-nomeado-para-banco-de-dados)
  - [Estratégia 2 — Separação por Tipo de Dados](#estratégia-2--separação-por-tipo-de-dados)
  - [Estratégia 3 — Volume com Driver Específico](#estratégia-3--volume-com-driver-específico)
  - [Estratégia 4 — Backup Seguro](#estratégia-4--backup-seguro)
  - [Estratégia 5 — Volume Read-Only Compartilhado](#estratégia-5--volume-read-only-compartilhado)
  - [Estratégia 6 — Performance](#estratégia-6--performance)
  - [Estratégia 7 — Volume + Docker Compose](#estratégia-7--volume--docker-compose)
  - [Estratégia 8 — Volume Externo (Ambiente Multi-Host)](#estratégia-8--volume-externo-ambiente-multi-host)
  - [Volume Drivers](#volume-drivers)
  - [Problemas Comuns](#problemas-comuns)
    - [Volume órfão](#volume-órfão)
    - [Permissões incorretas](#permissões-incorretas)
  - [Segurança](#segurança)
  - [Arquitetura Recomendada para Produção](#arquitetura-recomendada-para-produção)
  - [Resumo Técnico](#resumo-técnico)
- [Hardening de Imagens Docker para Produção (Deep Technical)](#hardening-de-imagens-docker-para-produção-deep-technical)
  - [Princípios Fundamentais](#princípios-fundamentais)
  - [Base de Imagem Mínima](#base-de-imagem-mínima)
  - [Multi-Stage Build (Obrigatório)](#multi-stage-build-obrigatório)
  - [Rodar como Usuário Não Root](#rodar-como-usuário-não-root)
  - [Read-Only Root Filesystem](#read-only-root-filesystem)
  - [Limitar Recursos (cgroups)](#limitar-recursos-cgroups)
  - [Remover Shell e Ferramentas](#remover-shell-e-ferramentas)
  - [Scan de Vulnerabilidades](#scan-de-vulnerabilidades)
  - [Não Embutir Secrets](#não-embutir-secrets)
  - [Fixar Versões](#fixar-versões)
  - [Minimizar Layers](#minimizar-layers)
  - [Exemplo Completo Hardened](#exemplo-completo-hardened)
  - [Checklist de Produção](#checklist-de-produção)
- [Arquitetura Segura para Microservices com Docker](#arquitetura-segura-para-microservices-com-docker)
  - [Modelo Arquitetural Recomendado](#modelo-arquitetural-recomendado)
  - [Segmentação de Redes (Bridge Custom)](#segmentação-de-redes-bridge-custom)
  - [Reverse Proxy como Único Ponto Público](#reverse-proxy-como-único-ponto-público)
  - [Princípio do Menor Privilégio](#princípio-do-menor-privilégio)
  - [Arquitetura Final Hardened](#arquitetura-final-hardened)
  - [Modelo Mental Correto](#modelo-mental-correto)
- [Docker Networking — Fundamentos até Internals](#docker-networking--fundamentos-até-internals)
- [Conceito Fundamental](#conceito-fundamental)
  - [Componentes Internos](#componentes-internos)
  - [veth Pair](#veth-pair)
  - [Bridge docker0](#bridge-docker0)
  - [iptables NAT](#iptables-nat)
  - [Drivers de Rede](#drivers-de-rede)
  - [Bridge (Customizada)](#bridge-customizada)
  - [DNS Interno Docker](#dns-interno-docker)
  - [Host Driver](#host-driver)
  - [None Driver](#none-driver)
  - [Overlay Network (Multi-Host)](#overlay-network-multi-host)
  - [Macvlan](#macvlan)
  - [Publicação de Porta](#publicação-de-porta)
  - [Binding Seguro](#binding-seguro)
  - [Controle de Egress](#controle-de-egress)
  - [Isolamento Entre Redes](#isolamento-entre-redes)
  - [Debug Avançado](#debug-avançado)
  - [Performance](#performance-1)
  - [Arquitetura Segura Recomendada](#arquitetura-segura-recomendada)
  - [Modelo Mental Correto](#modelo-mental-correto-1)
- [Otimização de Imagens Docker para Java / Spring Boot](#otimização-de-imagens-docker-para-java--spring-boot)
  - [Problema Clássico](#problema-clássico)
  - [Estratégia 1 — Layered JAR (Spring Boot)](#estratégia-1--layered-jar-spring-boot)
  - [Dockerfile com Camadas Otimizadas](#dockerfile-com-camadas-otimizadas)
    - [Por que funciona?](#por-que-funciona)
  - [Estratégia 2 — Multi-Stage Build](#estratégia-2--multi-stage-build)
    - [O que cada etapa faz:](#o-que-cada-etapa-faz)
  - [Estratégia 3 — JLink (Runtime Customizado)](#estratégia-3--jlink-runtime-customizado)
    - [5.1 Descobrir módulos usados](#51-descobrir-módulos-usados)
  - [5.2 Gerar runtime custom](#52-gerar-runtime-custom)
    - [5.3 Dockerfile com JLink](#53-dockerfile-com-jlink)
  - [Estratégia 4 — Distroless (Superfície mínima)](#estratégia-4--distroless-superfície-mínima)
  - [Comparação de Tamanho](#comparação-de-tamanho)
  - [JVM Flags para Produção](#jvm-flags-para-produção)
  - [Startup Optimization](#startup-optimization)
  - [Segurança + Performance Ideal](#segurança--performance-ideal)
  - [Exemplo Final Enterprise](#exemplo-final-enterprise)
  - [Modelo Mental Correto](#modelo-mental-correto-2)
  - [Runtime Java Customizado](#runtime-java-customizado)
  - [Startup Otimizado para Microservices Spring Boot (Container-Aware)](#startup-otimizado-para-microservices-spring-boot-container-aware)
  - [BuildKit Cache Avançado para Maven (Docker)](#buildkit-cache-avançado-para-maven-docker)
  - [Otimização para Aplicações Java (Spring Boot)](#otimização-para-aplicações-java-spring-boot)
  - [Otimização Adicional de JVM para Microservices (Spring Boot em Containers)](#otimização-adicional-de-jvm-para-microservices-spring-boot-em-containers)
  - [JVM em Containers usando JAVA\_TOOL\_OPTIONS](#jvm-em-containers-usando-java_tool_options)


---
## 1. Containers vs Virtualização

### Virtualização (Hypervisor)

Arquitetura:
```shell
Hardware
 └── Hypervisor (KVM, Xen, VMware)
      └── VM (Guest OS + Kernel próprio)
            └── App
```

- Cada VM possui kernel próprio.
- Overhead maior (memória + boot).
- Isolamento via virtualização de hardware.

### Containers

Arquitetura:
```shell
Hardware
 └── Host OS (Kernel Linux)
      └── Container Runtime
            └── Container (App + libs)
```
- Compartilham o mesmo kernel do host.
- Isolamento via recursos do kernel.
- Startup em milissegundos.
- Menor consumo de memória.

📚 Referência:
[https://docs.docker.com/get-started/overview/](https://docs.docker.com/get-started/overview/)

## 2. Fundamentos do Kernel Linux

Docker é essencialmente um orquestrador de recursos do kernel.
Os pilares são:

- Namespaces
- cgroups
- Union Filesystem
- Capabilities
- Seccomp

## 3. Namespaces (Isolamento)

Permitem que processos tenham visões isoladas do sistema.

Documentação oficial do kernel:
[https://man7.org/linux/man-pages/man7/namespaces.7.html](https://man7.org/linux/man-pages/man7/namespaces.7.html)

### Tipos principais
|Namespace|Isola|
|--|--|
|pid|Processos|
|net|Rede|
|mnt|Pontos de montagem|
|ipc|Memória compartilhada|
|uts|Hostname|
|user|UID/GID|

### Exemplo prático (sem Docker)

Criar namespace de PID:
```bash
sudo unshare --fork --pid --mount-proc bash
```
Dentro do shell:
```bash
ps aux
```
Você verá apenas processos do namespace.

### Funcionamento interno

O kernel cria uma nova estrutura `nsproxy` associada ao processo.
Cada namespace mantém suas próprias tabelas internas (ex: tabela de PID começa do 1).

## 4. cgroups (Control Groups)

Permitem limitar e monitorar recursos.

Documentação oficial:

[https://www.kernel.org/doc/html/latest/admin-guide/cgroup-v2.html](https://www.kernel.org/doc/html/latest/admin-guide/cgroup-v2.html)

### Recursos controláveis

- CPU
- Memória
- I/O
- PIDs
- Network bandwidth

### Exemplo manual (cgroup v2)

Criar grupo:
```bash
sudo mkdir /sys/fs/cgroup/teste
echo 200000000 > /sys/fs/cgroup/teste/memory.max
```
Adicionar processo:
```bash
echo <PID> | sudo tee /sys/fs/cgroup/teste/cgroup.procs
```

### Funcionamento interno

- Kernel mantém estrutura hierárquica.
- Cada controller aplica limites.
- Scheduler respeita limites durante runtime.

## 5. Union Filesystem (OverlayFS)

Docker usa OverlayFS para montar camadas.

Documentação:

[https://docs.kernel.org/filesystems/overlayfs.html](https://docs.kernel.org/filesystems/overlayfs.html)

### Conceito

Imagem Docker:
```code
Layer 1 (base OS)
Layer 2 (libs)
Layer 3 (app)
```
Container adiciona:
```code
Writable Layer (copy-on-write)
```
### Copy-on-Write
Quando um arquivo é alterado:

1. Arquivo é copiado para camada gravável.
2. Alteração ocorre somente nela.
3. Layers originais permanecem imutáveis.

## 6. OCI (Open Container Initiative)

Define padrões para:

- Runtime
- Image format

Especificação oficial:

[https://github.com/opencontainers/runtime-spec](https://github.com/opencontainers/runtime-spec)

### Componentes reais no Docker

- dockerd → daemon
- containerd → gerenciador
- runc → runtime OCI
- kernel → executa isolamento

Fluxo simplificado:
```
docker run
 → dockerd
 → containerd
 → runc
 → clone() + namespaces + cgroups
```

## 7. Como um Container é Criado (Internamente)

Quando executamos:
```
docker run nginx
```
Internamente ocorre:
1. Pull da imagem (se necessário)
2. Criação de filesystem via OverlayFS
3. Criação de namespaces
4. Aplicação de cgroups
5. Execução via runc
6. Processo PID 1 inicia dentro do namespace

## 8. Conceito Crítico: Container = Processo Isolado

Um container não é uma VM.

Ele é:
| 
> Um processo Linux com isolamento + limites de recursos + filesystem empilhado.

---

# Construção Detalhada de Imagens — Dockerfile Internamente

Objetivo: entender como o Docker transforma um Dockerfile em uma imagem OCI, camada por camada, incluindo cache, metadata e snapshotter.

📚 Referências oficiais:

- [https://docs.docker.com/engine/reference/builder/](https://docs.docker.com/engine/reference/builder/)
- [https://docs.docker.com/build/](https://docs.docker.com/build/)
- [https://github.com/opencontainers/image-spec](https://github.com/opencontainers/image-spec)


## Conceito Formal de Imagem

Uma imagem Docker é:

> Um conjunto imutável de camadas + metadata JSON compatível com OCI Image Spec.

Estrutura lógica:
```
Image
 ├── manifest.json
 ├── config.json
 └── layers/
      ├── layer1.tar
      ├── layer2.tar
      └── layerN.tar
```
## O Que Acontece Durante `docker build`

Executando:
```bash
docker build -t minha-app .
```

Fluxo interno:
```
1. CLI envia contexto (tar) para dockerd
2. dockerd usa BuildKit (se habilitado)
3. Cada instrução do Dockerfile vira uma etapa
4. Cada etapa gera:
   - alteração filesystem
   - novo layer (snapshot)
5. Metadata é gerada (config.json)
6. Manifest é criado
7. Imagem registrada localmente
```

## Cada Instrução Gera Uma Layer?

Nem sempre.

### Instruções que geram layer:

- RUN
- COPY
- ADD

### Instruções que geram apenas metadata:

- ENV
- CMD
- ENTRYPOINT
- WORKDIR
- EXPOSE
- LABEL

Essas alteram config.json, não filesystem.

## Exemplo Prático

Dockerfile:
```dockerfile
FROM ubuntu:22.04
RUN apt update
RUN apt install -y curl
COPY app.sh /app.sh
CMD ["bash", "/app.sh"]
```

Camadas geradas:
```
Layer 1 → ubuntu base
Layer 2 → resultado apt update
Layer 3 → resultado apt install
Layer 4 → arquivo app.sh
```
Ver histórico:
```bash
docker history minha-app
```

## OverlayFS Durante Build

Build usa snapshotter (overlay2).

Para cada RUN:
```
lowerdir = imagem anterior
upperdir = alterações do comando
```

Após commit:
```
upperdir → vira nova layer imutável
```

Diretório real:
```bash
/var/lib/docker/overlay2/
```

## Cache de Build

Docker calcula hash baseado em:

- Instrução
- Contexto envolvido (ex: arquivos copiados)
- Estado anterior

Se hash igual → reutiliza layer.

Exemplo:
```dockerfile
COPY pom.xml .
RUN mvn dependency:resolve
```
Se pom.xml não muda → layer cache reutilizado.

📚 Build cache:
[https://docs.docker.com/build/cache/](https://docs.docker.com/build/cache/)

## BuildKit (Arquitetura Moderna)

Ativado por padrão em versões recentes.

Ativar manualmente:
```bash
DOCKER_BUILDKIT=1 docker build .
```
### Diferenças:
|Build clássico|BuildKit|
|--|--|
|Sequencial|Grafo DAG|
|Cache simples|Cache avançado|
|Sem secrets|Secrets mount|
|Sem SSH forwarding|SSH mount|

📚 [https://docs.docker.com/build/buildkit/](https://docs.docker.com/build/buildkit/)

### Exemplo avançado com BuildKit
```dockerfile
# syntax=docker/dockerfile:1.6

FROM ubuntu:22.04

RUN --mount=type=cache,target=/var/cache/apt \
    apt update && apt install -y curl
```
Aqui:
- `--mount=type=cache` não vira layer permanente.
- Cache armazenado separadamente.

## Multi-Stage Build

Permite gerar imagens menores.

Exemplo:
```dockerfile
FROM maven:3.9 AS build
WORKDIR /app
COPY . .
RUN mvn package

FROM eclipse-temurin:21-jre
COPY --from=build /app/target/app.jar /app.jar
ENTRYPOINT ["java","-jar","/app.jar"]
```
Fluxo:
```
Stage 1 → build completo
Stage 2 → copia apenas artefato
Imagem final contém apenas Stage 2
```
Benefício:
- Redução de superfície de ataque
- Redução de tamanho
- Melhor segurança

## Estrutura OCI Gerada

Após build:
```bash
docker image inspect minha-app
```

Veremos:
- RootFS (diff_ids)
- Config
- History

Formato segue:
OCI Image Spec
```json
{
  "rootfs": {
    "type": "layers",
    "diff_ids": [...]
  }
}
```

## ADD vs COPY (Internamente)
|COPY|ADD|
|--|--|
|Copia arquivos|Copia + extrai tar|
|Determinístico|Pode baixar URL|
|Recomendado|Evitar se possível|

ADD pode alterar hash inesperadamente.

## CMD vs ENTRYPOINT

Internamente ambos viram:
```json
"Config": {
  "Cmd": [...],
  "Entrypoint": [...]
}
```
Diferença é semântica de execução:
```
ENTRYPOINT → fixo
CMD → argumentos default
```


## Como Docker Gera o ID da Imagem

Image ID = SHA256 do config.json

Layer ID = SHA256 do conteúdo da layer

Ver:
```bash
docker inspect --format='{{.Id}}' minha-app
```

## Melhorias Técnicas Importantes
Ordem das instruções importa

Coloque instruções menos mutáveis primeiro.

Errado:
```
COPY . .
RUN mvn package
```
Correto:
```
COPY pom.xml .
RUN mvn dependency:resolve
COPY . .
RUN mvn package
```
Maximiza cache.

## Segurança Durante Build

- Não usar root final
- Remover pacotes de build
- Usar imagens slim
- Scan com:
```
docker scan minha-app
```

## Resumo Interno

Dockerfile → interpretado → gera layers → snapshotter overlay2 → metadata OCI → imagem imutável.

Imagem = artefato declarativo reproduzível.

---

# Bind Mounts — Funcionamento Interno e Estudos Técnicos

Objetivo: entender como bind mounts funcionam no nível do kernel, diferenças para volumes e implicações em produção.

📚 Referência oficial:
[https://docs.docker.com/storage/bind-mounts/](https://docs.docker.com/storage/bind-mounts/)

## Conceito

Bind mount = montagem direta de um diretório/arquivo do host dentro do namespace de mount do container.

Não passa pelo storage driver (overlay2).
É um `mount --bind` do Linux.

Equivalente manual:
```bash
mount --bind /host/path /container/path
```
📚 man: [https://man7.org/linux/man-pages/man8/mount.8.html](https://man7.org/linux/man-pages/man8/mount.8.html)

## Como Docker Implementa

Quando executamos:
```bash
docker run -v /home/user/app:/app nginx
```
Fluxo interno:
```
1. dockerd valida path no host
2. containerd cria spec OCI
3. runc configura mount namespace
4. runc executa mount(MS_BIND)
```

No `config.json` OCI:
```json
{
  "mounts": [
    {
      "destination": "/app",
      "type": "bind",
      "source": "/home/user/app",
      "options": ["rbind","rw"]
    }
  ]
}
```

## Diferença: Bind Mount vs Volume
|Característica|Bind Mount|Volume|
|--|--|--|
Localização|Path explícito do host|/var/lib/docker/volumes|
|Gerenciado pelo Docker|Não|Sim|
|Portabilidade|Baixa|Alta|
|Performance|Nativa|Nativa|
|Ideal para|Dev|Produção|


## Exemplo Técnico Controlado
### Criar diretório no host
```bash
mkdir ~/teste-bind
echo "host file" > ~/teste-bind/test.txt
```
### Executar container
```bash
docker run -it --rm \
  -v ~/teste-bind:/data \
  alpine sh
```

Dentro do container:
```bash
cat /data/test.txt
echo "alterado" >> /data/test.txt
```
Sair e verificar no host:
```bash
cat ~/teste-bind/test.txt
```
Alteração refletida imediatamente.

## Verificando no Kernel

Descobrir PID do container:
```bash
docker inspect -f '{{.State.Pid}}' <container_id>
```
Inspecionar mounts:
```bash
cat /proc/<PID>/mounts | grep data
```
Você verá algo como:
```
/dev/sda1 /data ext4 rw,bind
```

## Tipos de Bind Mount
- ### Simples
```bash
-v /host:/container
```
- ### Read-only
```bash
-v /host:/container:ro
```

Internamente:

```
MS_BIND + MS_RDONLY
```

### Recursivo (rbind)

Docker usa `rbind`  para incluir submounts.

## Problema Clássico: Sobrescrever Camadas

Se você fizer:
```bash
docker run -v /host/app:/app imagem
```

E a imagem já possui /app com arquivos, o bind mount:

> sobrescreve a visualização do diretório original.

OverlayFS não é utilizado nesse path.

## Bind Mount em Arquivo Específico
```bash
docker run \
  -v /etc/hosts:/custom-hosts:ro \
  alpine cat /custom-hosts
```
Docker não exige que seja diretório.

## Bind Mount e Permissões (UID/GID)

Problema comum:

- Container roda como UID 1000
- Host tem diretório root:root

Resultado:

- Permission denied.

Solução:
- Ajustar UID no container
- Usar --user
- Alinhar ownership no host

Exemplo:
```bash
docker run -u $(id -u):$(id -g) \
  -v $(pwd):/app \
  imagem
```

## Bind Mount e SELinux (Importante)

Em sistemas com SELinux:
```bash
-v /host:/container:Z
```
ou
```bash
-v /host:/container:z
```
Isso altera contexto SELinux.

📚 [https://docs.docker.com/storage/bind-mounts/#configure-the-selinux-label](https://docs.docker.com/storage/bind-mounts/#configure-the-selinux-label)

## Performance

Bind mount:

- Sem layer copy-on-write
- Acesso direto ao filesystem do host
- Ideal para hot reload em dev

Volumes:

- Também nativo
- Mas isolado do path físico direto

## Segurança — Risco Crítico

Bind mount permite:
```bash
-v /:/host
```
Container pode acessar todo host.

Por isso:
- Evitar em produção
- Usar read-only quando possível
- Nunca montar /var/run/docker.sock sem necessidade

## Docker Compose
```yaml
services:
  app:
    image: nginx
    volumes:
      - ./app:/usr/share/nginx/html:ro
```
Mesmo comportamento.

## Bind Propagation (Avançado)

Docker suporta:
- rprivate (default)
- rshared
- rslave

Exemplo:
```bash
--mount type=bind,source=/host,target=/container,bind-propagation=rshared
```
Relaciona com mount namespaces aninhados.

📚 [https://docs.docker.com/storage/bind-mounts/#configure-bind-propagation](https://docs.docker.com/storage/bind-mounts/#configure-bind-propagation)

## Melhor Prática Técnica

Use bind mount para:
- Código fonte em desenvolvimento
- Arquivos de configuração locais
- Logs em ambiente dev

Evite em produção para:
- Dados persistentes críticos
- Ambientes multi-host

Prefira volumes ou storage externo.

---

# Estratégias Avançadas de Persistência com Volumes no Docker

Objetivo: entender arquitetura, drivers, backup, performance e padrões para produção.

📚 Referência oficial:
[https://docs.docker.com/storage/volumes/](https://docs.docker.com/storage/volumes/)

## Conceito Interno

Volume ≠ bind mount.

Volume é:

> Diretório gerenciado pelo Docker Engine, fora do Union FS.

Local padrão:
```bash
/var/lib/docker/volumes/<volume_name>/_data
```

Arquitetura:
```
Container
   ↓ mount namespace
Volume mountpoint
   ↓
Filesystem real do host
```

Não passa por overlay2.

# Lifecycle

Criar:
```bash
docker volume create meuvolume
```
Inspecionar:
```bash
docker volume inspect meuvolume
```
Saída relevante:
```json
{
  "Mountpoint": "/var/lib/docker/volumes/meuvolume/_data",
  "Driver": "local"
}
```
Remover:
```bash
docker volume rm meuvolume
```

Volumes não são removidos automaticamente ao remover container (a menos que `--rm -v`).

# Estratégia 1 — Volume Nomeado para Banco de Dados

Exemplo com PostgreSQL:
```bash
docker run -d \
  --name pg \
  -e POSTGRES_PASSWORD=123 \
  -v pgdata:/var/lib/postgresql/data \
  postgres:16
```

Por que volume?

- Banco precisa persistência independente do container.
- Volume evita perda ao recriar container.
- Melhor isolamento que bind mount.

## Estratégia 2 — Separação por Tipo de Dados

Arquitetura recomendada:
```
Container
 ├── /data        → volume banco
 ├── /logs        → volume logs
 └── /cache       → tmpfs
```
Exemplo:
```bash
docker run \
  -v dbdata:/data \
  -v logsdata:/logs \
  --tmpfs /cache \
  imagem
```
Benefícios:
- Logs e dados não misturados
- Cache não persiste
- Backup seletivo possível

## Estratégia 3 — Volume com Driver Específico

Por padrão: `local`

Mas pode usar:
- NFS
- CIFS
- block storage
- cloud drivers

Exemplo NFS:
```bash
docker volume create \
  --driver local \
  --opt type=nfs \
  --opt o=addr=192.168.1.10,rw \
  --opt device=:/export/data \
  nfsvolume
```
Uso:
```bash
docker run -v nfsvolume:/data imagem
```

## Estratégia 4 — Backup Seguro

Nunca copiar diretamente `/var/lib/docker/volumes` com container ativo.

Forma correta:
```bash
docker run --rm \
  -v meuvolume:/data \
  -v $(pwd):/backup \
  alpine \
  tar czf /backup/backup.tar.gz -C /data .
```
Restore:
```bash
docker run --rm \
  -v meuvolume:/data \
  -v $(pwd):/backup \
  alpine \
  tar xzf /backup/backup.tar.gz -C /data
```
Motivo:
- Evita inconsistência
- Garante snapshot lógico

## Estratégia 5 — Volume Read-Only Compartilhado

Exemplo:
```bash
docker run -v sharedvol:/data:ro imagem
```
Cenário:
- Configuração compartilhada
- Artefatos imutáveis
- Dados públicos

## Estratégia 6 — Performance

Volumes têm:
- Performance nativa do filesystem
- Sem copy-on-write
- Ideal para I/O intenso (DB, logs)

Bind mount tem desempenho semelhante, mas:
- Menos controle
- Dependente do path externo

## Estratégia 7 — Volume + Docker Compose
```yaml
services:
  db:
    image: postgres:16
    volumes:
      - dbdata:/var/lib/postgresql/data

volumes:
  dbdata:
    driver: local
```
Volumes definidos no final são gerenciados automaticamente.

## Estratégia 8 — Volume Externo (Ambiente Multi-Host)

Em ambientes distribuídos (Swarm/K8s):
- Volume deve ser acessível por múltiplos nós.
- Usar NFS ou storage cloud.

Exemplo em Swarm:
```bash
docker service create \
  --mount type=volume,source=dbdata,target=/data \
  postgres
```

📚 [https://docs.docker.com/engine/swarm/](https://docs.docker.com/engine/swarm/)

## Volume Drivers

Ver drivers disponíveis:
```bash
docker info | grep Plugins
```
Arquitetura:
```
dockerd
   ↓
Volume Plugin API
   ↓
Driver externo
```
Interface baseada em HTTP.

## Problemas Comuns

### Volume órfão
```bash
docker volume ls
```
Limpar:
```bash
docker volume prune
```
### Permissões incorretas

Solução:
- Rodar container com UID correto
- Ajustar ownership no volume

## Segurança

Volume é mais seguro que bind mount porque:

- Caminho não é arbitrário
- Não expõe filesystem inteiro
- Docker controla mountpoint

Mas ainda:
- Container pode ler/escrever tudo dentro do volume
- Use read-only quando possível

## Arquitetura Recomendada para Produção

Para aplicações Java/Spring:
```
Container
 ├── /app        → read-only
 ├── /logs       → volume
 ├── /data       → volume
 └── /tmp        → tmpfs
```
Evitar:
- Persistência dentro da camada overlay
- Bind mount para dados críticos

## Resumo Técnico

Volume Docker:
- Montado via mount namespace
- Não usa overlay2
- Gerenciado pelo Docker Engine
- Ideal para dados persistentes
- Compatível com drivers externos

---

# Hardening de Imagens Docker para Produção (Deep Technical)

Objetivo: reduzir superfície de ataque, remover privilégios desnecessários e garantir previsibilidade operacional.

Referências oficiais:
- [https://docs.docker.com/engine/security/](https://docs.docker.com/engine/security/)
- [https://docs.docker.com/develop/develop-images/dockerfile_best-practices/](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [OCI Runtime Spec: https://github.com/opencontainers/runtime-spec](OCI Runtime Spec: https://github.com/opencontainers/runtime-spec)

## Princípios Fundamentais

Imagem segura deve:
- Ser mínima
- Rodar como usuário não-root
- Ter filesystem read-only
- Não conter ferramentas desnecessárias
- Não conter secrets
- Ter dependências fixadas (version pinning)

## Base de Imagem Mínima

❌ Errado
```dockerfile
FROM ubuntu:latest
```
Problemas:
- Grande superfície de ataque
- latest é não determinístico

✅ Correto (mínimo)
```dockerfile
FROM eclipse-temurin:21-jre-jammy
```
Ou mais seguro ainda:
```dockerfile
FROM gcr.io/distroless/java21-debian12
```

Distroless remove shell e package manager.

## Multi-Stage Build (Obrigatório)

Remove ferramentas de build da imagem final.
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -ntp dependency:resolve
COPY . .
RUN mvn clean package -DskipTests

FROM gcr.io/distroless/java21-debian12
WORKDIR /app
COPY --from=build /app/target/app.jar app.jar
USER nonroot
ENTRYPOINT ["java","-jar","app.jar"]
```
Benefício:
- Reduz CVEs
- Remove compiladores
- Remove shell

## Rodar como Usuário Não Root

Nunca deixar container como root.

Criar usuário:
```dockerfile
RUN addgroup --system appgroup \
 && adduser --system --ingroup appgroup appuser

USER appuser
```
Verificar:
```bash
docker run imagem id
```
Internamente:
- OCI spec define UID
- Kernel aplica namespace user

## Read-Only Root Filesystem

No runtime:
```bash
docker run \
  --read-only \
  --tmpfs /tmp \
  -v appdata:/data \
  imagem
```
Efeito:
- Overlay upperdir não recebe escrita
- Apenas volumes e tmpfs são graváveis

## Limitar Recursos (cgroups)

Evita DoS interno.
```bash
docker run \
  --memory=512m \
  --memory-swap=512m \
  --cpus=1 \
  --pids-limit=200 \
  imagem
```
Internamente:
- memory.max
- cpu.max
- pids.max

## Remover Shell e Ferramentas

Evitar instalar:
- curl
- bash
- gcc
- netcat

Se necessário, usar apenas em stage build.

Verificar imagem:
```bash
docker run --rm imagem which bash
```
Se retornar algo → superfície aumentada.

## Scan de Vulnerabilidades
```bash
docker scan imagem
```
Ou usar:
```bash
docker scout quickview imagem
```
Analisa CVEs via base de dados.

## Não Embutir Secrets

❌ Errado:
```dockerfile
ENV DB_PASSWORD=123
```
Correto:
```bash
docker run \
  -e DB_PASSWORD=secret \
  imagem
```
Ou melhor:
```bash
docker run \
  --env-file .env \
  imagem
```
Ou secrets (Swarm):
```bash
docker secret create dbpass secret.txt
```

## Fixar Versões

Nunca usar:
```dockerfile
RUN apt install curl
```
Correto:
```dockerfile
RUN apt-get update \
 && apt-get install -y curl=7.81.0-1ubuntu1 \
 && rm -rf /var/lib/apt/lists/*
```
Evita drift de dependência.

## Minimizar Layers

Combine comandos:
```dockerfile
RUN apt-get update \
 && apt-get install -y curl \
 && rm -rf /var/lib/apt/lists/*
```
Evita layer intermediária com cache do apt.

## Exemplo Completo Hardened
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -ntp dependency:resolve
COPY . .
RUN mvn package -DskipTests

FROM gcr.io/distroless/java21-debian12
WORKDIR /app
COPY --from=build /app/target/app.jar app.jar
USER nonroot
EXPOSE 8080
ENTRYPOINT ["java","-jar","app.jar"]
```
Runtime seguro:
```bash
docker run -d \
  --read-only \
  --cap-drop ALL \
  --memory=512m \
  --cpus=1 \
  --pids-limit=200 \
  --tmpfs /tmp \
  -v logs:/logs \
  imagem
```

## Checklist de Produção
- Multi-stage
- Usuário não-root
- Base mínima
- Read-only rootfs
- Capabilities reduzidas
- Seccomp ativo
- Recursos limitados
- Sem secrets na imagem
- Scan executado
- HEALTHCHECK configurado

---

# Arquitetura Segura para Microservices com Docker

Objetivo: definir modelo de rede, isolamento, secrets, identidade e observabilidade para ambiente produtivo.

Baseado em:
- Docker Engine Security
- Princípios Zero Trust
- Segmentação por domínio
- Menor privilégio

## Modelo Arquitetural Recomendado
```
                Internet
                   │
            [Reverse Proxy / WAF]
                   │
        ┌──────── frontend_net ────────┐
        │                               │
     API Gateway                    Auth Service
        │
   ┌────┴──────── backend_net ──────────────┐
   │            │              │             │
 Service A   Service B     Service C     Message Broker
   │
 data_net (isolada)
   │
 Database
```

Princípios:
- Banco nunca exposto
- Backend isolado da internet
- Rede interna dedicada para dados
- Segmentação por domínio

## Segmentação de Redes (Bridge Custom)

Criar redes separadas:
```bash
docker network create --driver bridge frontend_net
docker network create --driver bridge --internal backend_net
docker network create --driver bridge --internal data_net
```
`--internal` remove rota externa.

Containers conectados explicitamente:
```bash
docker run --network frontend_net nginx
docker run --network backend_net app
docker run --network data_net postgres
```
Evitar rede bridge default.

## Reverse Proxy como Único Ponto Público

Nunca expor microservices diretamente.

Exemplo seguro:
```bash
docker run -d \
  -p 443:443 \
  --network frontend_net \
  nginx
```
Demais serviços sem `-p`.

## Princípio do Menor Privilégio

Runtime seguro:
```bash
docker run \
  --read-only \
  --cap-drop ALL \
  --memory=512m \
  --cpus=1 \
  --pids-limit=200 \
  --security-opt no-new-privileges \
  app
```
Evitar:
- `--privileged`
- `--network host`
- Montar `/var/run/docker.sock`

## Arquitetura Final Hardened
```
Internet
   │
Reverse Proxy (TLS + WAF)
   │
frontend_net
   │
API Gateway
   │
backend_net (internal)
   │
data_net (internal)
   │
Database (volume dedicado)
```

Controle adicional:
- iptables DOCKER-USER restritiva
- Rootless Docker se possível
- Cgroups limitados
- Capabilities removidas

## Modelo Mental Correto

Microservices seguros =
- Segmentação de rede
- Identidade forte
- Superfície mínima
- Dados isolados
- Controle de egress
- Monitoramento contínuo

---

# Docker Networking — Fundamentos até Internals

Objetivo: entender modelo de rede, drivers, namespace, veth, bridge, NAT e isolamento, com visão interna do kernel.

📚 Referências:

[https://docs.docker.com/network/](https://docs.docker.com/network/)

Netfilter: [https://www.netfilter.org/documentation/](https://www.netfilter.org/documentation/)

Linux namespaces: [https://man7.org/linux/man-pages/man7/network_namespaces.7.html](https://man7.org/linux/man-pages/man7/network_namespaces.7.html)

# Conceito Fundamental

Cada container possui:
- Network namespace próprio
- Interface eth0 virtual
- Stack TCP/IP isolada
- Tabela de roteamento própria

Container = processo + namespace de rede.

Ver namespace:
```bash
ls -l /proc/<PID>/ns
```

## Componentes Internos

Quando Docker cria um container (driver bridge):
```
Container (netns)
   │
 vethX  ←→  vethY
   │
 docker0 (bridge Linux)
   │
 iptables NAT
   │
 eth0 host
```

## veth Pair

veth = virtual ethernet pair.

Criado automaticamente.

Ver no host:
```bash
ip link
```

Mover manualmente (conceito):
```bash
ip link set vethX netns <PID>
```

## Bridge docker0

Criada no startup do daemon.

Ver:
```bash
ip addr show docker0
```
Default:
```
172.17.0.1/16
```
Containers recebem IP nessa subnet.

## iptables NAT

Docker cria regras automaticamente.

Ver:
```bash
iptables -t nat -L -n
```
Regra típica:
```
MASQUERADE all -- 172.17.0.0/16 anywhere
```
Permite saída para internet.

## Drivers de Rede

Listar:
```bash
docker network ls
```
Drivers principais:

|Driver|Uso|
|--|--|
|bridge|padrão local|
|host|usa rede do host|
|none|sem rede|
|overlay|multi-host|
|macvlan|IP real na LAN|

## Bridge (Customizada)

Criar rede isolada:
```bash
docker network create minha_rede
```
Executar:
```bash
docker run --network minha_rede nginx
```
DNS interno disponível.

## DNS Interno Docker

Docker roda DNS embutido.

Container resolve pelo nome:
```
http://service-a:8080
```
Sem necessidade de IP fixo.

Ver:
```bash
docker network inspect minha_rede
```

## Host Driver
```bash
docker run --network host nginx
```

Container usa rede do host diretamente.

⚠️ Remove isolamento.

Evitar em produção.

## None Driver
```bash
docker run --network none nginx
```
Container sem interface.

Útil para batch isolado.

## Overlay Network (Multi-Host)

Requer cluster (Swarm).
```bash
docker network create \
  --driver overlay \
  minha_overlay
```
Usa VXLAN.

Encapsula tráfego L2 sobre L3.

## Macvlan

Container recebe IP real da rede.
```bash
docker network create -d macvlan \
  --subnet=192.168.1.0/24 \
  --gateway=192.168.1.1 \
  -o parent=eth0 \
  macvlan_net
```
Sem NAT.

## Publicação de Porta
```bash
docker run -p 8080:80 nginx
```
Internamente cria regra DNAT:
```bash
iptables -t nat -L -n
```
Equivalente:
```
PREROUTING → DNAT 0.0.0.0:8080 → 172.17.0.X:80
```

## Binding Seguro

Evitar:
```bash
-p 8080:80
```
Preferir:
```bash
-p 127.0.0.1:8080:80
```

## Controle de Egress

Bloquear saída:
```bash
iptables -I DOCKER-USER -o eth0 -j DROP
```
Liberar apenas destinos necessários.

## Isolamento Entre Redes

Docker cria:
```
DOCKER-ISOLATION-STAGE-1
```
Bloqueia tráfego entre bridges diferentes.

Ver:
```bash
iptables -L DOCKER-ISOLATION-STAGE-1
```

## Debug Avançado

Ver namespace:
```bash
nsenter -t <PID> -n ip a
```
Capturar tráfego:
```bash
tcpdump -i docker0
```
Ver conexões:
```bash
ss -tulnp
```

## Performance

Bridge + NAT:
- Leve overhead
- Adequado para maioria dos casos
Macvlan:
- Melhor latência
- Sem NAT
Overlay:
- Encapsulamento VXLAN
- Overhead maior

## Arquitetura Segura Recomendada
```
Internet
   │
Reverse Proxy
   │
frontend_net
   │
backend_net (internal)
   │
data_net (internal)
```
Sem usar bridge default.

## Modelo Mental Correto

Docker networking =
- Namespace isolado
- veth pair
- Bridge Linux
- Netfilter NAT
- Conntrack

Cada container é um host virtual.

---

# Otimização de Imagens Docker para Java / Spring Boot

(Layers inteligentes, JLink e Distroless — detalhado)

Objetivo: reduzir tamanho da imagem, tempo de build, tempo de startup e superfície de ataque.

Base técnica:
- Multi-stage build
- Layered JAR (Spring Boot)
- JLink (runtime mínimo)
- Distroless (imagem sem shell)

## Problema Clássico

Imagem tradicional:
```dockerfile
FROM openjdk:21
COPY target/app.jar app.jar
ENTRYPOINT ["java","-jar","app.jar"]
```
Problemas:
- Imagem grande
- Sem cache eficiente
- Contém ferramentas desnecessárias
- JVM completa (inclui módulos não usados)

## Estratégia 1 — Layered JAR (Spring Boot)

Spring Boot 2.3+ suporta camadas internas.

Build com Maven:
```bash
mvn clean package -DskipTests
```
Extrair camadas:
```bash
java -Djarmode=layertools -jar target/app.jar extract
```
Isso gera:
```
dependencies/
spring-boot-loader/
snapshot-dependencies/
application/
```
Cada diretório representa uma layer lógica.

## Dockerfile com Camadas Otimizadas
```dockerfile
# syntax=docker/dockerfile:1.6

FROM eclipse-temurin:21-jre AS runtime
WORKDIR /app

# 1. Dependências estáveis
COPY dependencies/ ./dependencies/
COPY spring-boot-loader/ ./spring-boot-loader/
COPY snapshot-dependencies/ ./snapshot-dependencies/

# 2. Código da aplicação (muda mais)
COPY application/ ./application/

ENTRYPOINT ["java","org.springframework.boot.loader.JarLauncher"]
```

### Por que funciona?

Docker calcula hash por instrução `COPY`.

Se apenas `application/` mudar:
- Reutiliza cache das layers anteriores
- Build muito mais rápido

## Estratégia 2 — Multi-Stage Build

Remove ferramentas de build da imagem final.
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copia apenas pom primeiro (melhor cache)
COPY pom.xml .
RUN mvn -B -ntp dependency:resolve

# Copia código depois
COPY src ./src
RUN mvn clean package -DskipTests

# Extrai camadas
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
### O que cada etapa faz:

- `COPY pom.xml` → maximiza cache
- `dependency:resolve` → baixa deps antes do código
- `extract` → gera camadas separadas
- `--from=build` → copia apenas artefatos finais

## Estratégia 3 — JLink (Runtime Customizado)

JLink cria uma JVM mínima contendo apenas módulos necessários.

### 5.1 Descobrir módulos usados
```bash
jdeps --print-module-deps target/app.jar
```
Exemplo saída:
```
java.base,java.sql,java.logging
```

## 5.2 Gerar runtime custom
```bash
jlink \
  --add-modules java.base,java.sql,java.logging \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre
```
Explicação:
- `--add-modules` → inclui apenas módulos necessários
- `--strip-debug` → remove debug info
- `--no-man-pages` → remove docs
- `--no-header-files` → remove headers
- `--compress=2` → compressão ZIP
- `--output` → diretório final

Resultado: runtime muito menor (~35-50MB).

### 5.3 Dockerfile com JLink
```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app
COPY pom.xml .
RUN mvn -B -ntp dependency:resolve
COPY src ./src
RUN mvn package -DskipTests

RUN jdeps --print-module-deps target/*.jar > modules.txt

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
COPY --from=build /app/target/app.jar app.jar

ENV PATH="/app/jre/bin:${PATH}"

ENTRYPOINT ["java","-jar","app.jar"]
```

## Estratégia 4 — Distroless (Superfície mínima)

Imagem sem:
- bash
- apt
- curl
- shell

Exemplo:
```dockerfile
FROM gcr.io/distroless/java21-debian12

WORKDIR /app
COPY app.jar app.jar

USER nonroot

ENTRYPOINT ["java","-jar","app.jar"]
```
Benefícios:
- Menos CVEs
- Sem shell (difícil exploração)
- Não-root por padrão

## Comparação de Tamanho
|Estratégia|Tamanho aproximado|
|--|--|
|openjdk full|400MB|
|temurin jre|200MB|
|JLink custom|70–120MB|
|Distroless + JLink|~60MB|

## JVM Flags para Produção

Adicionar no ENTRYPOINT:
```dockerfile
ENTRYPOINT ["java",
 "-XX:+UseContainerSupport",
 "-XX:MaxRAMPercentage=75",
 "-XX:+UseG1GC",
 "-jar","app.jar"]
```

Explicação:
- UseContainerSupport → JVM respeita cgroups
- MaxRAMPercentage → limita heap proporcional
- UseG1GC → GC moderno

## Startup Optimization

Adicionar:
```bash
-XX:+TieredCompilation
-XX:TieredStopAtLevel=1
```
Melhora cold start (microservices).

## Segurança + Performance Ideal

Combinação ideal:
- Multi-stage
- Layered JAR
- JLink runtime
- Distroless
- Não-root
- Read-only filesystem

## Exemplo Final Enterprise
```dockerfile
# syntax=docker/dockerfile:1.6

FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app
COPY pom.xml .
RUN mvn -B -ntp dependency:resolve
COPY src ./src
RUN mvn clean package -DskipTests

RUN jdeps --print-module-deps target/*.jar > modules.txt

RUN jlink \
  --add-modules $(cat modules.txt) \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output custom-jre

FROM gcr.io/distroless/base-debian12

WORKDIR /app

COPY --from=build /app/custom-jre ./jre
COPY --from=build /app/target/app.jar app.jar

USER nonroot

ENV PATH="/app/jre/bin:${PATH}"

ENTRYPOINT ["java",
 "-XX:+UseContainerSupport",
 "-XX:MaxRAMPercentage=75",
 "-XX:+UseG1GC",
 "-jar","app.jar"]
```

## Modelo Mental Correto

Otimizar Java em Docker significa:
- Separar camadas inteligentes
- Reduzir runtime
- Minimizar superfície
- Ajustar JVM para cgroups
- Evitar rebuild desnecessário

---

## Runtime Java Customizado

[Mais detalhes sobre Runtime Java Customizado](RuntimeJavaCustomizado.md)

## Startup Otimizado para Microservices Spring Boot (Container-Aware)

[Startup Otimizado para Microservices Spring Boot (Container-Aware)](StartupOtimizadoparaMicroservicesSpringBoot.md)

## BuildKit Cache Avançado para Maven (Docker)

[BuildKit Cache Avançado para Maven (Docker)](BuildKitCacheAvançadoparaMaven.md)

## Otimização para Aplicações Java (Spring Boot)
[Otimização para Aplicações Java (Spring Boot)](OtimizaçãoparaAplicaçõesJava.md)

## Otimização Adicional de JVM para Microservices (Spring Boot em Containers)

[Otimização Adicional de JVM para Microservices (Spring Boot em Containers)](OtimizaçãoAdicionalJVMMicroservices.md)

## JVM em Containers usando JAVA_TOOL_OPTIONS

[JVM em Containers usando JAVA_TOOL_OPTIONS](JVMEmContainersUsandoJAVA_TOOL_OPTIONS.md)
