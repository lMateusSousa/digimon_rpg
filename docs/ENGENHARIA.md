# Guia de engenharia

## Objetivos de qualidade

- Código legível e demonstrável em entrevista.
- Regras determinísticas e cobertas por testes.
- Dependências apontam para o domínio, nunca o contrário.
- Conteúdo pode evoluir sem recompilar regras.
- Campanha offline funciona sem serviços externos.
- Decisões arquiteturais são documentadas com contexto e consequências.

## Estratégia de linguagens

### GDScript

Responsável pelo runtime Godot: domínio do jogo, aplicação, cenas, UI, persistência local e integração multiplayer.

### Python

Responsável por ferramentas fora do runtime:

- validação de conteúdo e contratos de dados;
- importação e processamento de assets;
- simulações de balanceamento;
- geração de relatórios;
- migrações e auditorias de save;
- automação de pipeline.

Regras autoritativas não devem ser copiadas manualmente para duas linguagens. Quando Python precisar simular regras, ele consumirá especificações de dados versionadas ou resultados exportados do domínio.

### PowerShell

Ponto de entrada local no Windows para executar verificações e localizar ferramentas instaladas.

- `tools/quality.ps1`: Godot, domínio, smoke tests e validadores Python.
- `tools/test-android.ps1`: exporta APK arm64 debug e verifica sua assinatura.

## Pipeline de arte

Spritesheets usam PNG transparente e manifesto `*.sprite.json`. O comando `python -m aurora_tools validate-sprites --root .` confere dimensões, quadros e animações exigidas pelo próprio manifesto, sem presumir conteúdo canônico.

## Princípios

### Domínio determinístico

O mesmo estado inicial e a mesma sequência de comandos devem gerar o mesmo resultado. Aleatoriedade futura precisará de seed explícita.

### Conteúdo orientado a dados

Nomes, técnicas, atributos, formas e missões ficam fora dos scripts. Cada registro possui `schema_version`, `type` e `id` técnico estável.

### Portas e adaptadores

Persistência e rede implementam contratos. Offline é uma implementação completa, não um caso especial espalhado pelo código.

### Observabilidade

Falhas retornam erros ou resultados explícitos. O laboratório exibe estados técnicos; builds futuros terão logs estruturados sem dados sensíveis.

### Evolução segura

Saves e dados terão versão e migrações. Alterações incompatíveis exigirão ADR e estratégia de transição.

## Testes

- **Domínio:** testes rápidos de regras e invariantes.
- **Smoke:** carregamento e instanciação de recursos/cenas.
- **Integração:** exploração, combate, save e rede quando existirem.
- **Python:** validação de ferramentas e contratos de conteúdo.
- **Dispositivo:** desempenho, toque e ciclo de vida no Android.

## Revisão arquitetural

Uma decisão recebe ADR quando:

- altera dependências entre camadas;
- escolhe tecnologia ou serviço externo;
- afeta save, rede ou compatibilidade;
- cria custo difícil de reverter;
- resolve contradição relevante do GDD.

