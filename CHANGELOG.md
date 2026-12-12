# Changelog

Todas as mudanças relevantes serão registradas aqui. O projeto segue o formato de [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) e adotará versionamento semântico quando houver a primeira versão distribuível.

## [Unreleased]

### Added

- Reconstrução integral do GDD e das decisões aprovadas.
- Fundação Godot 4 em arquitetura por camadas.
- Laboratório offline com movimentação placeholder.
- Núcleo determinístico de turnos, HP, MP, técnicas e recargas.
- Triângulo Vacina > Vírus > Informação > Vacina com modificadores 120/100/80%.
- Fórmulas de dano físico e especial, defesa, IA provisória e seleção de alvos por mouse/toque.
- Resultado de batalha e relatório determinístico serializável de ações.
- Ação de item em batalha, com recuperação configurável, seleção de aliado e inventário consumível.
- Interação de exploração por proximidade e transição entre cenas técnicas separadas.
- Gatilho de encontro, cena de batalha isolada e retorno à posição anterior da exploração.
- Menu manual de três slots para salvar e carregar cena e posição durante a exploração.
- Checkpoint técnico com autosave independente dos três slots manuais.
- Inventário geral orientado a dados e migração compatível do save versão 1 para versão 2.
- Estado persistente genérico de condição, vínculo, personalidade e memórias das criaturas.
- Equipamentos, fabricação, missões, XP individual e treinamento com políticas configuráveis.
- Seguidor de exploração, inventário visual, item de campo e autosave pós-batalha.
- Joystick virtual reutilizando as ações de movimento da exploração.
- Pipeline Python para validar spritesheets e manifestos de animação.
- IA estratégica configurável e animação automática de ação, impacto e retorno.
- Fundação cooperativa local em memória, envelopes versionados e contrato online sem provedor definido.
- Preset Android arm64 e verificador automatizado de exportação debug.
- Gatilho de missão integrado à sessão e persistência de missões no save versão 3.
- Condições de combate orientadas a dados e dano periódico no fim do turno afetado.
- Salvamento local versionado com múltiplos slots e escrita por arquivo temporário.
- Smoke tests headless e ferramenta PowerShell de verificação.
- Estrutura Python para validação de dados do projeto.

### Pending

- Identidade Git local para criar o primeiro commit.
- Definições de crítico, precisão/esquiva, desempate e ciclo definitivo de recarga.

