# Guia prático de parser e chunking para PDFs públicos brasileiros

Este guia orienta a ingestão, no RAGFlow v1.1.0, de PDFs típicos da
administração pública brasileira: Diário Oficial, leis compiladas, editais,
estudos técnicos preliminares, termos de referência e anexos com tabelas.

O objetivo é preservar a unidade normativa (artigo, item, cláusula) e a
rastreabilidade da citação.

## 1. Antes de indexar

1. Prefira o PDF oficial publicado pelo órgão, não uma cópia reformatada.
2. Confirme se o arquivo tem camada de texto. PDF só imagem exige OCR
   (DeepDoc no RAGFlow v1.1.0 executa OCR em CPU).
3. Remova anexos irrelevantes (capas de processo, comprovantes com dados
   pessoais, planilhas de folha de pagamento).
4. Não indexe dados pessoais ou sensíveis sem base legal. Consulte
   `docs/governanca-lgpd-sisp.md`.
5. Separe bases por finalidade: legislação, contratações, atendimento.

## 2. Escolha do parser

| Tipo de PDF | Parser sugerido | Observação |
| --- | --- | --- |
| Lei, decreto, IN com texto selecionável | Parser geral / naive com layout | Preserve artigos e parágrafos |
| Diário Oficial com várias colunas | DeepDoc (layout + OCR se preciso) | Colunas misturadas geram citações falsas |
| Edital e TR com tabelas | DeepDoc | Tabelas de itens e habilitação precisam de estrutura |
| PDF escaneado | DeepDoc com OCR | Revise amostra de páginas antes do lote |
| Planilha exportada em PDF | Evite, se houver XLSX/CSV original | PDF de planilha perde tipos e totais |

No RAGFlow v1.1.0, DeepDoc (análise de layout, OCR e reconhecimento de
tabelas) roda no próprio servidor, em CPU.

## 3. Chunking por tipo documental

### Leis, decretos e atos normativos

- Unidade preferencial: **artigo**.
- Não corte um artigo ao meio se o tamanho do chunk permitir mantê-lo.
- Inclua no metadado: tipo do ato, número, ano, órgão e, se houver,
  data de publicação.
- Evite chunks que misturem ementa, articulado e anexos.
- Se o texto consolidado trouxer notas de alteração, mantenha a nota no
  mesmo chunk do dispositivo alterado ou em chunk imediatamente seguinte,
  nunca em outro documento.

Tamanho inicial sugerido: 400–800 tokens, com sobreposição pequena
(50–80 tokens) só quando o artigo for longo.

### Diário Oficial

- Separe por **matéria publicada**, não por página.
- Descarte cabeçalho, rodapé, número da página e expediente repetido.
- Uma portaria não deve compartilhar chunk com outra portaria.
- Guarde no metadado: veículo, data, seção, página e órgão emissor.

### Editais, ETP e Termo de Referência

- Unidade preferencial: **item numerado** (1, 1.1, 1.1.1) ou cláusula.
- Tabelas de itens, quantitativos e habilitação devem permanecer íntegras
  no mesmo chunk sempre que couberem.
- Não misture o ETP com o TR: são peças distintas e podem divergir.
- Metadados úteis: número do processo, modalidade, órgão, ano, tipo da
  peça (edital, ETP, TR, anexo).

### Manuais e cartas de serviços

- Unidade preferencial: seção do serviço (requisitos, prazo, canal).
- Mantenha listas de documentos exigidos no mesmo chunk da descrição do
  serviço.

## 4. Tabelas

- Prefira o parser com reconhecimento de estrutura de tabela.
- Depois da ingestão, abra a visualização de chunks e confira se colunas
  não foram linearizadas de forma ambígua (`Item 3 12 meses` sem cabeçalho).
- Se a tabela for decisiva (preço, prazo, índice), valide uma amostra
  manualmente antes de liberar o assistente.
- Quando o PDF da tabela for ruim, indexe também o anexo em planilha,
  se o órgão puder fornecê-lo sem dados pessoais.

## 5. Qualidade e citação

Após o parse:

1. Busque um artigo ou item conhecido e confirme se o chunk traz o
   identificador (art. X, item Y).
2. Faça uma pergunta cuja resposta **não** está na base e verifique se o
   assistente recusa, em vez de inventar.
3. Confira se a citação aponta para o arquivo e o dispositivo corretos.
4. Reindexe o documento se o OCR tiver trocado números de artigo, valores
   ou prazos.

## 6. O que não fazer

- Não use um único tamanho de chunk para Diário Oficial e lei compilada.
- Não indexe processo administrativo completo “por precaução”.
- Não misture minutas internas com o texto oficial publicado.
- Não desative a revisão humana dos chunks em bases que fundamentam
  atendimento, contratação ou orientação normativa.
