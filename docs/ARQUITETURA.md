# Arquitetura técnica

## Objetivo

Manter as regras de jogo testáveis e determinísticas, permitindo que o mesmo núcleo funcione offline e, posteriormente, sob uma autoridade de rede.

## Camadas

### Domínio — `src/domain`

Regras puras e dados essenciais: combate, progressão, criaturas, vínculos e evolução. Não acessa cenas, entrada, arquivos ou rede.

### Aplicação — `src/application`

Orquestra casos de uso e transições: iniciar exploração, entrar em combate, aplicar resultado, salvar e carregar. Depende do domínio e de contratos, não de detalhes de UI.

### Infraestrutura — `src/infrastructure`

Implementações de persistência, transporte de rede e integrações externas. O modo offline deve funcionar sem inicializar serviços online.

### Apresentação — `src/presentation`

Cenas, UI, controle, câmera, animação e feedback. Converte entrada humana em comandos de aplicação e representa resultados do domínio.

## Dependências permitidas

```text
presentation ──> application ──> domain
      │                │
      └──────> infrastructure (por composição/contratos)
```

- Domínio não depende das demais camadas.
- Regras de combate não podem existir duplicadas em UI e rede.
- Transporte não decide resultados; apenas leva comandos/estados segundo a autoridade que ainda será escolhida.

## Entrada

`MovementInput` define a fonte de movimento. A implementação atual usa o `InputMap` local. Um joystick virtual poderá acionar as mesmas ações, sem alterar o controlador do personagem.

## Rede

`SessionTransport` é um ponto de extensão, não uma arquitetura online definida. `OfflineSessionTransport` garante que o jogo local não dependa de servidor. Autoridade, relay, convites, reconexão e persistência cooperativa continuam pendentes.

`LocalSessionHub` e `InMemorySessionTransport` exercitam até quatro participantes no mesmo processo e validam envelopes versionados. São infraestrutura de teste, não uma escolha de topologia online. `OnlineSessionConnector` permanece indisponível até a aprovação de provedor, autoridade e política de persistência.

## Persistência

O contrato usa snapshots versionados, migração compatível, três slots manuais e autosave JSON local. A gravação passa por arquivo temporário antes da substituição do slot. A versão 3 persiste exploração, inventário, criaturas e missões. Checkpoints narrativos definitivos e política de retenção continuam pendentes.

## Conteúdo

- Código expressa capacidades; recursos de dados expressam conteúdo e balanceamento.
- Placeholders nunca recebem nomes canônicos.
- Sistemas específicos de Digimon não entram como dependências do domínio atual.

