# Contribuindo

Este repositório é desenvolvido como projeto de portfólio e segue práticas de engenharia verificáveis.

## Antes de alterar código

1. Leia `AGENTS.md` e os documentos em `docs/`.
2. Confirme se a mudança é técnica, aprovada ou ainda uma decisão de design.
3. Não transforme placeholders em cânone.
4. Prefira alterações pequenas, testáveis e com responsabilidade única.

## Fluxo local

```powershell
powershell -ExecutionPolicy Bypass -File tools/quality.ps1
```

Enquanto Python não estiver instalado, execute ao menos:

```powershell
powershell -ExecutionPolicy Bypass -File tools/verify.ps1
```

## Commits

Use Conventional Commits:

- `feat:` funcionalidade;
- `fix:` correção;
- `refactor:` reorganização sem mudança de comportamento;
- `test:` testes;
- `docs:` documentação;
- `chore:` manutenção e ferramentas.

Um commit deve explicar uma unidade coerente de trabalho e manter os testes passando.

## Pull requests

- Descreva problema, decisão e solução.
- Liste testes executados.
- Identifique decisões pendentes e limitações.
- Inclua imagem ou vídeo quando houver mudança visual.
- Não misture refatoração ampla com funcionalidade não relacionada.

## Definição de pronto

- comportamento implementado conforme decisão aprovada;
- testes relevantes presentes e passando;
- documentação atualizada;
- placeholders identificados;
- sem dependência online para a campanha offline;
- sem regra duplicada entre domínio e apresentação.

