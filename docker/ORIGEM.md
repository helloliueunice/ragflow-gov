# Origem dos arquivos em `docker/`

Os arquivos deste diretório, com exceção deste `ORIGEM.md`, foram copiados
da tag pública **v1.1.0** de [infiniflow/ragflow](https://github.com/infiniflow/ragflow)
(commit `43ee1ef65c11b15f6979c7a487fed7cc47a3da98`).

O arquivo oficial `docker/.env` **não** é versionado neste kit: ele contém
senhas de exemplo inadequadas para produção. Use `.env.example` na raiz,
substitua todos os marcadores `__SUBSTITUA_*__` e copie o resultado para
`.env` e `docker/.env`.

Este kit é independente. Não é um produto oficial da InfiniFlow.
