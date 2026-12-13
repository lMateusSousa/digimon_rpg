# ADR 0002 — Autoridade e persistência cooperativa

- **Estado:** Accepted
- **Data:** 2026-12-13

## Contexto

A campanha pertence ao anfitrião, cada jogador controla e desenvolve seu parceiro, e o jogo precisa continuar integralmente offline. Rede real exige uma fonte única de verdade, política de desconexão e limites claros de persistência.

## Decisão

- O anfitrião da campanha é a autoridade da sessão e valida comandos de exploração, combate e recursos.
- A persistência é híbrida: o anfitrião salva mundo, campanha e consequências; cada jogador salva seu parceiro e inventário individual.
- Reconexões usam identidade estável, token temporário, janela configurável, snapshot autoritativo e sequência de comandos.
- Se o anfitrião cair, a sessão cooperativa termina com segurança. Migração de anfitrião fica adiada.
- A primeira implementação real usa ENet entre processos. A escolha de relay/provedor para atravessar NAT permanece substituível por uma interface de transporte.

## Consequências

### Positivas

- uma única autoridade reduz divergências;
- convidados não podem sobrescrever a campanha do anfitrião;
- progresso individual pode retornar à campanha própria;
- modo offline permanece independente;
- relay futuro não exige reescrever regras de jogo.

### Custos

- a sessão depende da presença do anfitrião;
- comandos de clientes precisam ser validados;
- snapshots e versões precisam permanecer compatíveis;
- conflitos de progresso individual ainda exigirão política de mesclagem por tipo de dado.

## Alternativas adiadas

- servidor dedicado como autoridade permanente;
- migração automática de anfitrião;
- topologia totalmente distribuída;
- escolha definitiva de serviço de relay, autenticação ou convite.
