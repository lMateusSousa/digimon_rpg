# Registro de decisões técnicas

## ADR-001 — Godot 4

**Estado:** aprovado pelo usuário no planejamento anterior.  
**Decisão:** usar Godot 4 para o jogo 2D e o alvo mobile.

## ADR-002 — Offline como base

**Estado:** aprovado.  
**Decisão:** toda campanha funciona sem rede. Serviços online são opcionais e compostos sobre o núcleo local.

## ADR-003 — Domínio determinístico separado da apresentação

**Estado:** decisão de engenharia derivada do requisito de combate por turnos e multiplayer.  
**Decisão:** regras de combate/progressão não dependem de cenas ou animações; isso permite testes, replay de comandos e sincronização futura.

## ADR-004 — Conteúdo orientado a dados

**Estado:** regra de engenharia do projeto.  
**Decisão:** criaturas, técnicas, formas, itens e missões serão recursos externos ao código.

## ADR-005 — Renderização compatível e filtro nearest

**Estado:** decisão reversível de fundação.  
**Decisão:** iniciar com renderer `gl_compatibility` e filtro nearest para cobertura mobile e pixel art. Resolução, proporção e orientação não foram fixadas.

## ADR-006 — Sem arquitetura online definitiva nesta fase

**Estado:** obrigatório devido a pendências de design.  
**Decisão:** criar somente contrato de transporte e implementação offline. Não escolher P2P, servidor dedicado, relay ou modelo de autoridade antes da consulta ao usuário.

## ADR-007 — Mecânicas pendentes entram como políticas configuráveis

**Estado:** decisão de engenharia reversível.  
**Decisão:** ordem por Velocidade, recursos e ciclo de rodada já existem no domínio. Desempate, fórmula de dano e momento de reduzir recarga não serão embutidos até aprovação; o laboratório usa somente comportamento determinístico explicitamente marcado como temporário.

