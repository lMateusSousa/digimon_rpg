# Matriz de implementação

Estado consolidado em 13/12/2026. `Implementado` significa fundação funcional e testada com conteúdo técnico; não significa conteúdo final ou balanceamento aprovado.

| Sistema solicitado | Estado técnico | Ainda configurável ou pendente |
|---|---|---|
| Equipamentos | Implementados, testados e integrados à oficina jogável | Slots, compatibilidades, efeitos e conteúdo final |
| Fabricação | Implementada, testada e integrada à oficina jogável | Receitas, oficinas, custos e conteúdo final |
| Missões, objetivos e gatilhos | Implementados e persistentes | Missões narrativas, recompensas, textos e consequências |
| XP e progressão individual | Implementados por tabela e integrados ao fim da batalha por participação | Curva, limite de nível e pesos finais de cada contribuição |
| Treinamento e condição | Implementados por definições e integrados a uma estação jogável de atividade/descanso | Atividades, valores e minigames finais |
| Vínculo afetando sistemas | Política configurável aplicada ao treino | Pesos e outros sistemas afetados |
| Seguidores | Seguidor técnico funcional | Formação, escolha por história, animações e autonomia |
| Inventário visual e item de campo | Implementados | Layout final, catálogo, alvos e efeitos finais |
| Autosave | Checkpoint e pós-batalha implementados | Marcos narrativos e política final de retenção |
| Joystick virtual | Implementado sobre `InputMap` | Layout, escala, orientação e acessibilidade finais |
| Pipeline de arte | Validador Python implementado | Assets aprovados e integração opcional com ferramentas externas |
| Exportação Android | APK debug arm64 gerado e assinado | Teste em dispositivo, ícones finais, orientação e pacote oficial |
| IA estratégica | Perfil determinístico implementado | Perfis por inimigo, chefes, memória e balanceamento |
| Animações de batalha | Aproximação, impacto e retorno implementados | Sprites, tempos e efeitos finais |
| Multiplayer local | ENet real entre processos, host autoritativo, quatro vagas, presença, reconexão e entrada/transição de batalha testados | Comandos e resultados dos turnos, missões cooperativas e testes de latência |
| Multiplayer online | IP direto e contrato substituível de convite/relay implementados | Provedor de relay/NAT, autenticação pública e custos operacionais |

## Limites preservados

- Nenhuma criatura, missão, item, receita, região ou personagem técnico é canônico.
- Valores do laboratório são placeholders e não constituem balanceamento aprovado.
- A base online não escolhe P2P, servidor dedicado ou relay.
- Evolução original, quinto recurso especial, crítico, precisão, esquiva, desempate e recarga definitiva continuam aguardando decisão.
