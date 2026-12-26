# Governança, segurança, LGPD e SISP/SGD

Este documento orienta a implantação do RAGFlow v1.1.0 com o kit PT-BR em
órgãos e entidades da administração pública brasileira. Não substitui a
política de segurança da informação do órgão, o parecer da área jurídica
nem as normas do SISP e da SGD.

## 1. Endurecimento de segurança

Antes de qualquer uso além de laboratório isolado:

1. **Troque todas as senhas e segredos.** Substitua cada marcador
   `__SUBSTITUA_*__` em `.env` e copie o arquivo para `docker/.env`.
   Inclui Elasticsearch, MySQL, MinIO, Kvrocks (`REDIS_PASSWORD`),
   superusuário inicial (`ADMIN_DEFAULT_PASSWORD`) e
   `RAGFLOW_CONNECTOR_KEY`.
2. **Desabilite o cadastro aberto de usuários.** Este kit define
   `REGISTER_ENABLED=0` e `ENABLE_REGISTER=0`. Crie contas somente pelo
   fluxo administrativo do órgão.
3. **Feche portas internas no firewall.** Publique para a rede apenas o
   necessário (em geral 80/443 atrás de proxy reverso). Bloqueie acesso
   externo a Elasticsearch (`1200`), MySQL (`3306`), MinIO (`9000`/`9001`),
   Kvrocks (`6379`), NATS (`4222`/`8222`) e à API (`9380`) quando a
   interface web já estiver publicada.
4. **Restrinja a porta de administração `9381`.** A API Admin não deve
   ficar acessível à internet nem à rede geral de usuários. Limite a
   administradores, VPN ou jump host.
5. **Use HTTPS fora da rede interna.** Em qualquer acesso que atravesse
   rede não confiável, termine TLS em proxy reverso institucional ou
   configure os certificados conforme `docker/README.md`.
6. **Mantenha o Ollama em `127.0.0.1`.** O overlay
   `docker-compose.ollama.yml` publica a porta `11434` apenas em loopback
   por padrão (`OLLAMA_BIND_ADDR=127.0.0.1`). O RAGFlow alcança o serviço
   pela rede interna do Compose (`http://ollama:11434`).
7. **Não habilite `ALLOW_ANY_HOST=1` em produção.**
8. **Guarde `.env` e `docker/.env` fora do controle de versão** e com
   permissão restrita no servidor.

Execute `bash scripts/validar-ambiente.sh` (e `--ollama` quando usar o
overlay) antes da primeira subida.

## 2. LGPD — Lei nº 13.709/2018

O RAGFlow indexa documentos e gera respostas a partir deles. Isso pode
constituir tratamento de dados pessoais.

### Art. 11 — dados pessoais sensíveis

Não indexe dados pessoais sensíveis (origem racial ou étnica, convicção
religiosa, opinião política, filiação sindical, dado referente à saúde ou
à vida sexual, dado genético ou biométrico) **sem base legal específica**
e sem avaliação da área de proteção de dados do órgão.

Na dúvida, não indexe. Prefira bases com legislação, manuais e editais
já públicos e desprovidos de dados pessoais.

### Art. 20 — decisões automatizadas

O art. 20 trata de decisões tomadas unicamente com base em tratamento
automatizado que afetem interesses do titular, inclusive decisões
destinadas a definir perfil pessoal, profissional, de consumo e de crédito
ou aspectos de personalidade.

**É vedado usar este kit para decisão automatizada que afete cidadão**,
servidor ou licitante. Exemplos vedados:

- deferir ou indeferir benefício, licença, matrícula ou pedido de LAI;
- classificar risco de pessoa para fiscalização ou sanção;
- habilitar ou inabilitar licitante;
- produzir resposta final de ouvidoria sem revisão humana.

O assistente pode localizar trechos e redigir minuta de apoio. A decisão
permanece com o agente público competente.

### Minimização e bases públicas

- Indexe o mínimo necessário à finalidade declarada.
- Separe bases por finalidade e por nível de acesso.
- Não envie documentos com dados pessoais a provedores externos de modelo
  sem contrato, cláusulas de proteção de dados e avaliação de transferência
  internacional, quando couber.
- Para execução 100% local, use o overlay Ollama e modelos na própria
  infraestrutura.

## 3. Revisão humana obrigatória

Toda saída do assistente que possa instruir, fundamentar ou acompanhar
ato administrativo deve passar por **revisão humana prévia**. Isso inclui:

- orientação normativa usada em parecer, despacho ou nota técnica;
- leitura de edital usada em impugnação, julgamento ou recurso;
- resposta de ouvidoria ou atendimento que gere expediente;
- qualquer texto que o cidadão possa razoavelmente tomar como decisão
  do órgão.

Registre o responsável pela revisão e a fonte citada. A visualização de
chunks do RAGFlow deve ser usada para conferir se a citação corresponde
ao documento oficial.

## 4. Considerações SISP e SGD

Órgãos do Sistema de Administração dos Recursos de Tecnologia da
Informação (SISP) devem alinhar a implantação às orientações da Secretaria
de Governo Digital (SGD), às normas internas de TIC e à política de
segurança da informação do órgão.

Pontos de atenção:

- **Inventário e catalogação.** Se o órgão for submeter a solução a
  catálogo interno ou a levantamento de software, use a ficha em
  `docs/ficha-bbsia.md`. Este kit não é homologação oficial.
- **Hospedagem.** Prefira infraestrutura do próprio órgão ou nuvem
  contratada com cláusulas de localização, confidencialidade e
  auditabilidade compatíveis com a classificação da informação.
- **Identidade e acesso.** Integre, quando houver, o provedor de
  identidade institucional. Desabilite cadastro aberto.
- **Registros e auditoria.** Preserve logs de acesso e de ingestão pelo
  prazo da tabela de temporalidade aplicável.
- **Continuidade.** Faça cópia de segurança dos volumes Docker (MySQL,
  Elasticsearch, MinIO, Kvrocks, NATS) e teste a restauração.
- **Software livre.** O RAGFlow upstream é Apache-2.0. Mantenha o aviso
  de licença e o arquivo `NOTICE`.
- **Acessibilidade e idioma.** A interface nativa do RAGFlow v1.1.0 está
  apenas parcialmente traduzida para pt-BR. Os prompts, o guia e esta
  documentação do kit estão em português do Brasil. Avalie o impacto
  disso no atendimento a servidores e cidadãos.

## 5. Checklist resumido

- [ ] Segredos substituídos; nenhum `__SUBSTITUA_*__` restante
- [ ] Cadastro aberto desabilitado
- [ ] Portas internas e `9381` filtradas
- [ ] HTTPS fora da rede interna
- [ ] Ollama em `127.0.0.1`, se usado
- [ ] Base legal avaliada antes de indexar dados pessoais
- [ ] Dados sensíveis fora da base, salvo hipótese legal específica
- [ ] Nenhuma decisão automatizada com efeito sobre cidadão
- [ ] Revisão humana definida para atos administrativos
- [ ] Alinhamento com a área de TIC, proteção de dados e SISP/SGD
