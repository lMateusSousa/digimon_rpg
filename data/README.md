# Dados de jogo

Criaturas, técnicas, evoluções, itens, missões e balanceamento serão recursos orientados a dados.

Nenhum conteúdo canônico existe ainda. Os futuros arquivos devem usar identificadores técnicos estáveis e manter nomes de exibição separados, permitindo localização e mudanças narrativas sem alterar código.

## Contrato comum JSON

Todo registro futuro deve começar com:

```json
{
    "schema_version": 1,
    "type": "tipo_do_registro",
    "id": "identificador_estavel"
}
```

`type` e `id` usam `lower_snake_case`. A ferramenta Python valida esse envelope sem impor conteúdo narrativo ainda inexistente.

