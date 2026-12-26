# RAGFlow v1.1.0 PT-BR — kit de implantação para a administração pública

Kit independente para implantar o [RAGFlow](https://github.com/infiniflow/ragflow)
**v1.1.0** em português do Brasil, com Docker Compose oficial, validação de
ambiente, prompts institucionais e orientação de governança.

Este repositório **não** é um produto oficial da InfiniFlow e **não**
constitui endosso do Governo brasileiro, de órgão público, do SISP ou da SGD.

Repositório do kit: [https://github.com/helloliueunice/ragflow-ptbr](https://github.com/helloliueunice/ragflow-ptbr)

## Aviso sobre o idioma da interface

A interface nativa do RAGFlow v1.1.0 está **apenas parcialmente traduzida**
para pt-BR. Este kit, os prompts, os guias e a documentação estão **100% em
português do Brasil**. Planeje capacitação dos servidores para os trechos da
interface que permanecerem em outro idioma.

## O que este kit contém

| Caminho | Função |
| --- | --- |
| `docker/` | Arquivos oficiais da tag v1.1.0 de `infiniflow/ragflow` |
| `docker-compose.yml` | Entrada na raiz, alinhada a `infiniflow/ragflow:v1.1.0` |
| `docker-compose.ollama.yml` | Overlay opcional para execução local com Ollama |
| `.env.example` | Variáveis oficiais comentadas em PT-BR, com marcadores de segredo |
| `scripts/validar-ambiente.sh` | Checagem de SO, Docker, recursos, `vm.max_map_count` e portas |
| `templates/` | Prompts e guia de chunking para documentos públicos brasileiros |
| `docs/` | Governança, LGPD, SISP/SGD e ficha BBSIA |

Pilha padrão da v1.1.0: Elasticsearch 8.11.3, MySQL 8.0.40, MinIO
(`pgsty/silo`), Kvrocks 2.16.0, NATS 2.14.2 e `ragflow-cpu`.

## Requisitos

- Linux x86-64 ou ARM64. O backend Go da v1.1.0 **não suporta macOS**.
- Docker >= 24.0.0
- Docker Compose >= 2.26.1
- Mínimo oficial: 4 vCPUs, 16 GB de RAM, 50 GB de disco
- Com Ollama local: recomendado 32 GB de RAM e 80 GB de disco
- Elasticsearch: `vm.max_map_count >= 262144`

Valide o ambiente:

```bash
bash scripts/validar-ambiente.sh
# se for usar o overlay Ollama:
bash scripts/validar-ambiente.sh --ollama
```

Se o Elasticsearch for o mecanismo de documentos:

```bash
sudo sysctl -w vm.max_map_count=262144
```

Para persistir após reinício, inclua `vm.max_map_count=262144` em
`/etc/sysctl.conf`.

## Início rápido

```bash
git clone https://github.com/helloliueunice/ragflow-ptbr.git
cd ragflow-ptbr

cp .env.example .env
# Edite .env e substitua TODOS os marcadores __SUBSTITUA_*__
# Gere segredos com: openssl rand -hex 32
# RAGFLOW_CONNECTOR_KEY: openssl rand -base64 32

cp .env docker/.env

docker compose --env-file .env up -d
```

Acompanhe a subida:

```bash
docker ps
docker logs --tail 100 ragflow-cpu
curl -f http://localhost/api/v1/system/healthz
```

Abra `http://IP_DO_SERVIDOR` (a porta 80 pode ser omitida). No primeiro
acesso, use o superusuário inicial e a senha definida em
`ADMIN_DEFAULT_PASSWORD`. Troque essa senha imediatamente.

Cadastre o provedor de modelo (conversação e embeddings) na interface.
A imagem oficial **não** inclui modelos de embedding.

## Execução local com Ollama

O overlay sobe o Ollama com a porta publicada em `127.0.0.1` por padrão.

```bash
cp .env.example .env
# substitua os marcadores __SUBSTITUA_*__
cp .env docker/.env

docker compose --env-file .env -f docker-compose.yml -f docker-compose.ollama.yml up -d

docker compose --env-file .env -f docker-compose.yml -f docker-compose.ollama.yml exec ollama ollama pull qwen2.5:7b
docker compose --env-file .env -f docker-compose.yml -f docker-compose.ollama.yml exec ollama ollama pull bge-m3
```

Modelos multilíngues documentados neste kit:

- conversação: `qwen2.5:7b`
- embeddings: `bge-m3`

No RAGFlow, configure o provedor Ollama com URL base `http://ollama:11434`
(rede interna do Compose). Não publique a porta `11434` em `0.0.0.0`.

## Checklist de segurança

- [ ] Todos os `__SUBSTITUA_*__` foram trocados por segredos fortes
- [ ] `.env` e `docker/.env` não estão no Git
- [ ] Cadastro aberto desabilitado (`REGISTER_ENABLED=0`)
- [ ] Portas internas (1200, 3306, 9000, 9001, 6379, 4222, 8222, 9380) fechadas no firewall
- [ ] Porta Admin `9381` restrita a administradores
- [ ] HTTPS quando o acesso sair da rede interna
- [ ] Ollama apenas em `127.0.0.1`, se o overlay for usado
- [ ] `ALLOW_ANY_HOST=0`
- [ ] Revisão humana definida antes de qualquer ato administrativo

Detalhes: [docs/governanca-lgpd-sisp.md](docs/governanca-lgpd-sisp.md).

## Modelos de uso institucional

- [Consulta a normas e legislação](templates/prompt-normas-legislacao.md)
- [Licitações, ETP e TR — Lei nº 14.133/2021](templates/prompt-licitacoes-lei-14133.md)
- [Ouvidoria e atendimento](templates/prompt-ouvidoria-atendimento.md)
- [Chunking de PDFs públicos brasileiros](templates/guia-chunking-pdfs-br.md)

## Documentação complementar

- [Governança, LGPD e SISP/SGD](docs/governanca-lgpd-sisp.md)
- [Ficha BBSIA](docs/ficha-bbsia.md)
- [Guia Docker oficial da v1.1.0](docker/README.md) (em inglês, arquivo upstream)
- [Origem dos arquivos `docker/`](docker/ORIGEM.md)

## Licença e atribuição

Este kit é distribuído sob a [Apache License 2.0](LICENSE).

Os arquivos em `docker/` provêm do RAGFlow v1.1.0
([infiniflow/ragflow](https://github.com/infiniflow/ragflow)), também
Apache-2.0. A atribuição completa está em [NOTICE](NOTICE).

O RAGFlow é marca e projeto da InfiniFlow. Este kit é independente.
