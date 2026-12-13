# Estado técnico

## Entrega atual

- Projeto Godot 4 criado.
- Laboratório usa conceito visual provisório original em pixel art detalhada, com colisões alinhadas às grandes áreas e iluminação ambiental pulsante; ainda não é um tileset final.
- `Crie seu Tamer` permite nome e aparência em camadas, mostra caminhada nas quatro direções, aplica o avatar imediatamente à exploração e persiste o perfil no save versão 4.
- Cena principal de laboratório offline.
- Personagem placeholder com movimento por `WASD` e setas.
- Interação de exploração por `E`, `Enter` ou botão clicável/toque, com seleção por proximidade.
- Transição funcional entre o laboratório e um interior técnico em cena separada, com passagem de retorno.
- Encontro técnico no mapa abre uma cena de batalha separada e retorna o jogador à exploração após o resultado.
- Fluxo de cenas preserva a posição de retorno sem acoplar o mapa às regras de combate.
- Câmera e limites do laboratório.
- Entrada desacoplada do controlador para futuro joystick virtual.
- Joystick virtual de toque/mouse alimenta as mesmas ações de movimento do teclado, sem acoplar o personagem ao dispositivo.
- Contrato de transporte e implementação offline.
- Hub cooperativo em memória permanece como test double rápido para quatro participantes; a autoridade real foi definida no ADR 0002.
- Transporte ENet real permite hospedar e entrar por IP/porta entre processos, com anfitrião autoritativo, limite de quatro participantes, handshake versionado e permissão Android de internet.
- Reconexão usa identidade estável, token temporário, janela configurável, snapshot e sequência antirrepetição; teste automatizado derruba e reconecta um processo cliente.
- Presença de exploração é enviada ao anfitrião, validada e retransmitida; jogadores remotos aparecem como marcadores técnicos no mesmo mapa.
- Passagens e encontros são iniciados somente pelo anfitrião; todos os processos carregam a mesma cena, confirmam prontidão e recebem um commit antes de iniciar a batalha.
- Persistência híbrida grava campanha pelo fluxo normal do anfitrião e perfil local separado de parceiro/inventário para convidados, sem permitir que convidados gravem a campanha.
- Conector online abstrato reserva convite/relay sem escolher provedor; IP direto depende de alcance UDP/NAT.
- Estrutura em camadas e smoke test headless.
- Núcleo inicial de combate: elencos de 1–4 por lado, estado de HP/MP, técnicas com custo/recarga, ordem por Velocidade e ciclo de rodadas.
- Testes de limite do elenco, iniciativa, remoção de derrotados, MP, recarga e recuperação.
- Resultado explícito de batalha e relatório determinístico serializável de todas as ações resolvidas.
- Teste de integração simula uma batalha completa até a vitória e verifica o relatório produzido.
- Simulador visual de ordem de turnos em cena de batalha separada do laboratório.
- Laboratório de batalha por turnos com botões clicáveis/toque: Atacar, Técnica e Defender; ações ofensivas exigem seleção explícita do alvo pelo mouse ou toque.
- Ação Item com seleção de aliado, recuperação configurável de HP/MP e quantidade consumível no laboratório.
- Rodadas avançam automaticamente no laboratório; toda a batalha pode ser operada somente por mouse ou toque.
- Atalhos `J`, `K` e `L` permanecem apenas como conveniência de desenvolvimento.
- Lado adversário executa turnos automaticamente com estratégia determinística provisória: prioriza alvo mais vulnerável e técnica de maior dano disponível.
- Perfil estratégico configurável avalia dano, golpe final, custo de MP e defesa por limiar de HP sem acessar informação oculta.
- Cena técnica anima aproximação, impacto e retorno antes de avançar o turno; marcadores permanecem placeholders.
- Base orientada a dados para queimadura, congelamento, paralisia, envenenamento, confusão, selamento e corrupção.
- Ciclo de duração, dano periódico, persistência pós-batalha, selamento de técnicas e purificação cobertos por testes.
- Dano periódico integrado ao encerramento do turno; o início do turno permanece livre desse processamento.
- Técnicas aceitam aplicações de status orientadas a dados, com chance individual e aleatoriedade determinística por seed.
- Salvamento local versionado com múltiplos slots, snapshots, escrita por arquivo temporário e validação de identificadores.
- Menu de exploração permite salvar e carregar cena e posição em três slots; não aparece durante batalhas.
- Checkpoint técnico grava um autosave separado, carregável pelo menu sem sobrescrever slots manuais.
- Inventário geral persistente com categorias aprovadas e quantidades determinísticas, sem conteúdo ou limites de balanceamento inventados.
- Contrato de save evoluído para versão 2, mantendo carregamento compatível de snapshots da versão 1.
- Estado persistente de criatura preparado para fadiga, estresse, motivação, confiança, afeto, respeito, personalidade dinâmica e memórias individuais.
- Equipamentos usam slots e compatibilidades definidos em dados; fabricação usa receitas atômicas com exigência opcional de oficina.
- Oficina técnica no mapa permite fabricar por receita, selecionar criatura, equipar, trocar e remover equipamento com devolução ao inventário; receita, slot e modificadores são recursos de dados placeholder.
- Missões genéricas aceitam objetivos por eventos/contadores e preservam progresso.
- Gatilho técnico no mapa registra evento de missão; progresso integra o save versão 3 com compatibilidade anterior.
- XP individual usa tabela configurável; treinamento aplica atributos, condição, vínculo e personalidade por políticas de eficiência orientadas a dados.
- Batalhas distribuem XP individual por participação auditável; ação, dano, suporte, defesa, derrota de alvo e vitória possuem pesos configuráveis, e o resultado é persistido antes do autosave.
- Estação técnica no mapa permite selecionar cada criatura, executar uma atividade comum ou descanso e acompanhar condição, vínculo, XP, nível, eficiência e ganhos treinados; definições e pesos vivem em recursos de dados.
- Seguidor técnico acompanha o jogador nas duas áreas sem definir criatura canônica.
- Inventário visual de exploração permite usar item de condição configurável fora da batalha.
- Encerramento da batalha técnica grava autosave antes do retorno à exploração.
- Testes cobrem serialização, gravação, carregamento, listagem e exclusão de slot isolado.
- Triângulo de atributos implementado e testado: Vacina > Vírus > Informação > Vacina.
- Fórmula de dano físico/especial, resolvedor de ataque/técnica, consumo de MP, recarga, defesa e derrota implementados no domínio.
- Padrões de portfólio: EditorConfig, guia de contribuição, changelog, ADRs e estratégia de engenharia.
- Ferramentas Python para validar contratos JSON, acompanhadas de testes unitários.
- Pipeline Python valida manifestos de sprites, transparência PNG, dimensões de quadros, animações obrigatórias e índices.

## Não implementado

- conteúdo canônico, criaturas e arte final;
- crítico, precisão/esquiva e apresentação final do combate;
- evolução, conteúdo de treinamento/equipamentos/receitas e checkpoints narrativos definitivos;
- validação em dispositivo Android físico;
- implementação real de multiplayer, convites, relay ou servidor;
- resolução/orientação final;
- integração opcional com ferramentas externas de arte.

## Estado de validação

- Importação headless com Godot 4.7.2: **aprovada**.
- Smoke test de carregamento e instanciação: **aprovado**.
- Inspeção visual/interativa: laboratório aberto para validação do usuário.
- Exportação Android: APK debug arm64 gerado e assinatura v2/v3 verificada; identificador, título e ícone são técnicos/provisórios.
- Python 3.14 instalado; testes unitários e validação de dados executados com sucesso.

## Regras técnicas temporárias

- Empates de Velocidade usam ordem de registro apenas para garantir determinismo no laboratório. A regra final depende de aprovação.
- `CooldownTracker` conta ticks, mas quem dispara o tick ainda não foi definido; isso evita fixar se a recarga reduz por turno próprio, rodada ou outro evento.
- O laboratório avança recarga no começo do turno próprio apenas como política temporária e centralizada.
- Defender usa 50% de dano no laboratório e termina no começo do próximo turno do combatente; o percentual permanece configurável.
- A vantagem de atributo é resolvida e aplicada ao dano-base: 120% em vantagem, 100% neutro e 80% em desvantagem, arredondando ao inteiro mais próximo.

