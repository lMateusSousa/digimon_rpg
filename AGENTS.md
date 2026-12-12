# Projeto Aurora — regras de trabalho

Estas instruções valem para todo o workspace.

## Fonte de verdade

1. Leia `docs/GDD.md`, `docs/DECISOES_APROVADAS.md`, `docs/HISTORIA_E_CANONE.md` e `docs/PLANO_IMPLEMENTACAO.md` antes de alterar o projeto.
2. Preserve decisões aprovadas. Não as substitua, simplifique ou amplie sem autorização explícita do usuário.
3. Não transforme propostas, exemplos, valores ilustrativos ou conteúdo específico de Digimon em regras definitivas.
4. Quando documentos divergirem, prevalece a decisão mais recente explicitamente aprovada pelo usuário. Se a precedência não estiver clara, registre a contradição e peça decisão.
5. História, personagens, diálogos e cânone entram no jogo somente quando estiverem documentados e aprovados nos arquivos de narrativa.

## Estado atual

- O jogo usa provisoriamente o identificador `Projeto Aurora`; o nome comercial/oficial não foi aprovado.
- A direção atual é criar criaturas originais.
- Mecânicas concebidas na fase Digimon devem ser preservadas como referência, mas termos e propriedades intelectuais da franquia não devem entrar na implementação atual sem confirmação específica.
- Godot 4, RPG 2D em pixel art, campanha offline completa e cooperativo online de até quatro jogadores são decisões confirmadas.
- Não existe protótipo verificável neste workspace na data da reconstrução documental.

## Fluxo obrigatório

1. Antes de uma funcionalidade, identifique a decisão aprovada que a autoriza e as pendências relacionadas.
2. Para uma pendência que altere design, narrativa, escopo de rede ou modelo de dados, pare e solicite decisão.
3. Implemente em fatias testáveis, mantendo a campanha offline independente de serviços online.
4. Diferencie sempre: planejado, implementado, testado e aprovado.
5. Atualize a documentação quando o usuário aprovar uma decisão nova.

## Qualidade e segurança

- Não invente nomes de criaturas, lugares, itens, atributos ou fórmulas definitivas.
- Dados de criaturas, técnicas, evoluções, itens e missões devem ser orientados a dados, não espalhados em scripts.
- A lógica de combate deve ser determinística e separada da apresentação, para suportar testes e sincronização multiplayer.
- O anfitrião/autoridade de rede, persistência cooperativa, reconexão e tratamento de divergências ainda são decisões técnicas pendentes; não consolide uma arquitetura irreversível antes de defini-las.
- Arte provisória deve ser marcada como placeholder. Uma imagem visualmente boa não é automaticamente uma spritesheet utilizável.

