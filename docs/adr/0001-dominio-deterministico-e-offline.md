# ADR 0001 — Domínio determinístico e offline como base

- **Estado:** Accepted
- **Data:** 2026-12-12

## Contexto

O jogo deve funcionar integralmente offline e futuramente permitir cooperativo online. Regras duplicadas entre cliente, servidor e apresentação aumentariam divergência, bugs e custo de teste.

## Decisão

As regras de combate, progressão e estado das criaturas vivem em um domínio determinístico, independente de cenas e transporte. O modo offline usa as mesmas regras e uma implementação local de sessão. Rede futura transportará comandos e estados sem redefinir resultados.

## Consequências

### Positivas

- testes rápidos sem renderização;
- multiplayer futuro pode reaproveitar o núcleo;
- campanha offline não depende de serviços;
- replay e diagnóstico tornam-se possíveis.

### Custos

- exige disciplina entre camadas;
- animações precisam representar resultados já resolvidos;
- aleatoriedade deve ser controlada por seed.

## Alternativas rejeitadas

- regras diretamente nas cenas: simples no início, difíceis de testar e sincronizar;
- lógica separada para offline e online: alto risco de comportamentos divergentes.

