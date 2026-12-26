# Ficha BBSIA — RAGFlow PT-BR v1.1.0

Ficha resumida para catalogação interna de solução de apoio à implantação
do RAGFlow em português do Brasil na administração pública. Esta ficha
**não** constitui inscrição, homologação nem endosso em qualquer catálogo
oficial.

## Identificação

| Campo | Valor |
| --- | --- |
| Nome do kit | RAGFlow PT-BR — kit de implantação v1.1.0 |
| Repositório do kit | https://github.com/helloliueunice/ragflow-ptbr |
| Software de origem | RAGFlow |
| Repositório de origem | https://github.com/infiniflow/ragflow |
| Versão de origem | v1.1.0 |
| Licença | Apache License 2.0 |
| Idioma do kit | Português do Brasil (PT-BR) |
| Idioma da interface nativa | Parcialmente traduzida para pt-BR no RAGFlow v1.1.0 |

## Natureza

Kit independente de implantação Docker Compose, documentação, script de
validação de ambiente e modelos de prompt para uso institucional. Não é
produto oficial da InfiniFlow e não representa o Governo brasileiro.

## Finalidade sugerida

Apoiar órgãos e entidades na implantação local do RAGFlow v1.1.0 para:

- consulta a normas e legislação, com citação de fonte;
- leitura de editais, ETP e Termo de Referência (Lei nº 14.133/2021);
- apoio à ouvidoria e ao atendimento, com base em cartas de serviços.

## Componentes técnicos (padrão v1.1.0)

- Imagem: `infiniflow/ragflow:v1.1.0` (`ragflow-cpu`)
- Elasticsearch 8.11.3
- MySQL 8.0.40
- MinIO (`pgsty/silo`)
- Kvrocks 2.16.0
- NATS 2.14.2
- Overlay opcional: Ollama em `127.0.0.1`, modelos `qwen2.5:7b` e `bge-m3`

## Requisitos oficiais mínimos

- Linux x86-64 ou ARM64 (macOS não suportado pelo backend Go v1.1.0)
- Docker >= 24.0.0, Docker Compose >= 2.26.1
- 4 vCPUs, 16 GB RAM, 50 GB de disco
- `vm.max_map_count >= 262144` quando usar Elasticsearch
- Com Ollama local: recomendado 32 GB RAM e 80 GB de disco

## Controles de governança previstos no kit

- Segredos com marcadores de substituição; sem senhas padrão de produção
- Cadastro aberto desabilitado no `.env.example`
- Orientação de firewall, HTTPS e restrição da porta Admin `9381`
- Diretrizes LGPD (arts. 11 e 20) e revisão humana obrigatória
- Ver `docs/governanca-lgpd-sisp.md`

## Limitações

- A interface nativa do RAGFlow v1.1.0 não está integralmente em pt-BR.
- O kit não inclui modelos de linguagem; o operador configura o provedor
  (API institucional ou Ollama local).
- Respostas do assistente não substituem análise jurídica, julgamento de
  certame nem decisão de ouvidoria.

## Referências

- Kit: https://github.com/helloliueunice/ragflow-ptbr
- Upstream: https://github.com/infiniflow/ragflow (tag v1.1.0)
- Licença Apache 2.0: arquivo `LICENSE` deste repositório
- Atribuição: arquivo `NOTICE` deste repositório
