# GDD — Projeto Aurora

**Status:** reconstrução de planejamento; aguardando validação do usuário  
**Nome:** `Projeto Aurora` é identificador provisório, não título oficial  
**Engine:** Godot 4  
**Gênero:** RPG 2D de criaturas, por turnos, campanha narrativa offline e cooperativo online  
**Jogadores:** 1 offline; 1–4 em cooperativo privado  
**Direção criativa atual:** criaturas originais; mecânicas da fase Digimon preservadas como referência

## 1. Origem e visão

O projeto começou como um RPG mobile de criaturas, passou brevemente por uma proposta de ROM para GBA e depois retornou ao celular. Na fase seguinte, tornou-se um RPG particular de Digimon e acumulou regras detalhadas de combate, evolução, treinamento, vínculos, exploração e narrativa. Dificuldades para criar sprites fiéis e consistentes levaram à exploração de uma propriedade original.

A direção atual é construir um jogo completo com criaturas originais, sem apagar o trabalho mecânico anterior. Elementos diretamente ligados a Digimon devem ser tratados como referências a adaptar, não como conteúdo automaticamente confirmado para o universo novo.

### Pilares

1. **Criaturas como personagens:** personalidade, emoções, memórias, relações e autonomia com causalidade compreensível.
2. **Desenvolvimento com consequências:** treinamento, escolhas e vínculos importam mais que simples ganho de nível.
3. **Evolução significativa:** caminhos ramificados refletem desenvolvimento físico, emocional e narrativo.
4. **Combate estratégico legível:** turnos por Velocidade, recursos, recargas, status, terreno, combinações e IA justa.
5. **Campanha completa solo:** nenhum progresso exige conexão ou outros jogadores.
6. **Cooperação opcional:** até quatro pessoas entram na campanha do anfitrião para explorar e lutar juntas.
7. **Pixel art de alta consistência:** detalhe não pode sacrificar anatomia, proporção ou continuidade de animação.

## 2. Público, plataforma e experiência

- Projeto inicialmente destinado ao próprio usuário, sem venda ou distribuição planejada.
- Alvo histórico: celular/Android. Outros alvos não foram aprovados.
- Interface em tela única.
- Exploração e controles têm PokeMMO como referência de ergonomia mobile.
- Pixel art e profundidade visual têm Pokémon Black/White como referência de acabamento.
- O jogo não é MMO e não exige mundo persistente.

## 3. Loop principal

O loop pretendido, ainda sem valores finais, é:

1. explorar região disponível;
2. conversar, investigar, cumprir missão ou descobrir caminho;
3. decidir, interagir com criaturas e administrar recursos;
4. treinar, descansar, fabricar ou equipar;
5. entrar em batalha por encontro visível, evento especial ou história;
6. resolver combate por turnos;
7. registrar XP individual, memórias, emoções, vínculos, relações e consequências;
8. desbloquear técnicas, regiões e possíveis evoluções;
9. salvar manualmente ou em checkpoint/autosave.

## 4. Estrutura de jogo e exploração

### 4.1 Forma de apresentação

- Exploração livre em mapas selecionados.
- Cenas, diálogos e batalhas assumem controle em momentos narrativos.
- Regiões grandes/conectadas coexistem com interiores e instalações em mapas separados.
- Regiões principais abrem pela história; segredos e áreas opcionais podem depender de exploração, decisões e capacidades de criaturas.

### 4.2 Personagem controlado e acompanhantes

- Sistema misto: protagonista humano na maior parte da exploração; criaturas controláveis em capítulos/momentos específicos.
- Criaturas presentes podem acompanhar visualmente o protagonista, conforme a história.
- Elas reagem ao ambiente, conversam, investigam ou discordam de forma coerente com personalidade e estado.
- Habilidades de exploração podem ser solicitadas manualmente ou usadas espontaneamente.
- Ações espontâneas não eliminam a participação do jogador nem resolvem todos os enigmas.

### 4.3 Encontros

- Inimigos visíveis podem patrulhar, perseguir, conversar ou ser evitados.
- Encontros especiais podem depender de local, clima, hora ou decisões.
- Batalhas da história podem ser obrigatórias e não permitem fuga.
- NPCs comuns e encontros opcionais permitem fuga.
- Não há captura como regra histórica; sua permanência na propriedade original precisa de validação final.

### 4.4 Tempo e clima

- Ciclo natural de dia/noite, independente do relógio real.
- História pode fixar ou avançar o horário.
- Conteúdo essencial não é perdido apenas pela passagem do tempo.
- Clima muda por dinâmica regional, eventos e poderes de criaturas.
- Clima afeta técnicas, terreno, rotas, missões, fadiga, estresse e motivação de forma específica por criatura.

### 4.5 Estrutura dos mundos

Na fase Digimon, foram aprovados Mundo Humano e Mundo Digital completos, com viagens determinadas pela história. Para o universo original, ainda é preciso decidir se haverá dois mundos equivalentes, outros planos ou uma única realidade. A regra funcional preservada é: regiões exploráveis amplas e grandes transições controladas pela narrativa.

## 5. Combate

### 5.1 Formação e fluxo

- 1 a 4 combatentes por lado; formações assimétricas são válidas.
- A composição era determinada pela história na concepção solo.
- Cada combatente vivo realiza uma ação por rodada.
- Ordem decrescente de Velocidade.
- Mudanças de Velocidade repercutem na rodada seguinte segundo a regra inicial.
- Derrotados saem da ordem.
- Comandos previstos: ataque básico, técnicas, itens, defender e fuga quando permitida.
- O jogador seleciona técnica e alvo; a aproximação, golpe e retorno são automáticos.

### 5.2 Atributos

- HP: vida.
- MP: energia de técnicas.
- Ataque: dano físico.
- Defesa: resistência física.
- Ataque Especial: potência de técnicas especiais.
- Defesa Especial: resistência especial.
- Velocidade: ordem e agilidade.
- Precisão e esquiva serão derivados/modificadores, com fórmula pendente.

### 5.2.1 Fórmula de dano

- Dano físico-base = Poder × Ataque ÷ Defesa.
- Dano especial-base = Poder × Ataque Especial ÷ Defesa Especial.
- Dano mínimo para ação ofensiva válida: 1.
- O modificador Vacina/Vírus/Informação é aplicado depois do dano-base.
- Crítico, elemento, terreno, clima e status entram em etapas posteriores.

### 5.3 Técnicas e recursos

- Técnicas gastam MP; técnicas mais fortes podem ter recarga.
- MP volta por regeneração individual, itens e técnicas.
- Custos, regeneração e recargas são definidos por técnica/personagem durante balanceamento.
- Sistema misto de aprendizado: técnicas identitárias/exclusivas e técnicas aprendidas/equipáveis.
- Na fase Digimon, a configuração final era quatro técnicas + um slot Digi-Modify que abria cartas durante o combate.
- Para criaturas originais, permanece a intenção de quatro técnicas e um recurso estratégico adicional, mas sua existência e identidade precisam ser aprovadas.

### 5.4 Afinidades, elementos, terreno e clima

- Criaturas podem possuir várias afinidades, não limitadas a um ou dois tipos.
- Afinidade de criatura e elemento de técnica são conceitos distintos.
- Interações seguem lógica contextual: água pode conter fogo, eletricidade pode ser perigosa em água, vegetação pode queimar etc.
- Terreno e clima modificam eficiência e possibilidades.
- Vantagem nunca garante vitória; atributos, forma, técnica e estratégia continuam relevantes.
- O triângulo de atributos está confirmado no jogo atual: **Vacina vence Vírus, Vírus vence Informação e Informação vence Vacina**.
- Modificador de dano por atributo: vantagem ×1,20; neutro ×1,00; desvantagem ×0,80.
- O modificador é aplicado depois da fórmula de dano-base e antes de crítico e efeitos específicos.
- Categorias Livre/Variável continuam sem regra atual aprovada.

### 5.5 Status

- Queimadura: dano contínuo.
- Congelamento: pode impedir ações temporariamente.
- Paralisia: prejudica Velocidade e pode impedir ações.
- Envenenamento: dano progressivo.
- Confusão: pode trocar alvo ou perder ação.
- Selamento: bloqueio temporário de técnica.
- Corrupção de dados e purificação: aprovadas na fase Digimon; adaptação pendente.
- Cada status terá chance, intensidade, duração e cura próprias, ainda não balanceadas.
- Alguns terminam após a batalha; outros persistem.
- Queimadura e envenenamento causam dano periódico no fim do turno da criatura afetada.

### 5.6 Cooperação e autonomia

- Ataques combinados podem ser escolhidos manualmente quando requisitos são atendidos.
- Cooperação espontânea pode ocorrer por amizade, confiança, personalidade, memória, motivação e situação.
- Proteção espontânea e combinação elemental são comportamentos previstos.
- Ações autônomas precisam ser justificáveis e não puramente aleatórias.

### 5.7 Inimigos, chefes e dificuldade

- Inimigos têm perfil agressivo, defensivo, estratégico, oportunista ou cooperativo, entre outros.
- IA pode observar padrões, administrar MP/recarga, proteger aliados e adaptar estratégia.
- IA usa apenas informação disponível e as mesmas regras básicas.
- Inimigos recorrentes podem lembrar batalhas anteriores.
- Inimigos comuns possuem força definida e não escalam automaticamente com o jogador.
- Chefes podem ter fases, transformações, objetivos e regras especiais.

### 5.8 Derrota

- Batalhas obrigatórias exigem vitória e permitem nova tentativa.
- Batalhas narrativas podem continuar após derrota e modificar personalidade, vínculo, emoções, memória, evolução e eventos.
- Derrota não é necessariamente punição ou resultado inferior.

## 6. Criaturas

### 6.1 Estado atual

Nenhuma criatura original foi aprovada. `Zunari` foi uma proposta rejeitada por parecer Pokémon demais. O elenco Digimon e suas árvores são material histórico, não elenco atual.

### 6.2 Personalidade

- Cada criatura começa com tendências próprias.
- Personalidade muda gradualmente por treino, decisões, experiências, relações e emoções.
- Atributos de personalidade não se confundem com vínculo.
- Mudanças grandes exigem acontecimentos proporcionais.

### 6.3 Emoções e condição

- Fadiga, estresse e motivação são estados separados.
- Afetam rendimento, autonomia, treinamento e evolução.
- Descanso e experiências positivas podem recuperar estado.
- Reações devem variar por indivíduo, não apenas por elemento/espécie.

### 6.4 Vínculo com treinador

- Confiança: crença nas decisões e promessas do treinador.
- Afeto: carinho e proximidade emocional.
- Respeito: reconhecimento de liderança e atitudes.
- Eixos sobem ou descem independentemente.

### 6.5 Memórias e autonomia

- Memórias registram decisões, proteção, abandono, batalhas, derrotas, inimigos, relações e evoluções importantes.
- Memórias influenciam diálogo, medo, rivalidade, treino, iniciativa e decisões futuras.
- Autonomia inclui hesitar, discordar, proteger, sugerir, investigar e agir por iniciativa.
- Vínculo forte não transforma a criatura em robô obediente.

### 6.6 Relações entre criaturas

- Relações iniciais podem vir da narrativa.
- Convivência, treino, batalha e escolhas as fortalecem ou enfraquecem.
- Amizade, rivalidade, confiança e conflito influenciam diálogo, proteção e ataques combinados.

## 7. Evolução

### 7.1 Princípios confirmados

- Ramificações são influenciadas por treinamento, decisões, vínculo, personalidade, emoções e eventos.
- Nível pode ser requisito, mas nunca fator único.
- Caminhos diferentes devem ter vantagens e consequências próprias, não uma hierarquia moral simples.
- Reversão preserva identidade e estado persistente.

### 7.2 Modelo histórico a adaptar

Na fase Digimon:

- Bebê II → Novato: mudança permanente, despertar de personalidade e parceria com Tamer.
- Novato: forma cotidiana/principal.
- Campeão, Perfeito e Mega: formas temporárias de batalha.
- Máximo de duas evoluções diretas por forma; algumas com apenas uma.
- Disponibilidade e duração de forma temporária definidas individualmente.

O universo original precisa definir nomes de estágios, número de estágios e se mantém exatamente o limite de duas ramificações. Nenhuma dessas lacunas deve ser preenchida por invenção técnica.

### 7.3 Condições de evolução previstas

- nível/experiência;
- perfil de treinamento e atributos;
- fadiga, estresse e motivação;
- confiança, afeto e respeito;
- traços de personalidade e memórias;
- decisões e eventos;
- relações entre criaturas;
- qualidades despertadas (equivalente aos Brasões, se aprovado).

## 8. Progressão e treinamento

### 8.1 Nível e XP

- Pequenos ganhos automáticos por nível.
- Treino é a maior fonte de atributos/especialização.
- XP vem de batalha, treinamento, missão, exploração e evento importante.
- XP é individual por participação.
- Curar, proteger, apoiar e superar obstáculos concede XP apropriado.
- Nível máximo está pendente.

### 8.2 Treinamento

- Atividades comuns selecionáveis.
- Treinos especiais interativos/minigames.
- Categorias específicas de treino ainda não foram fechadas.
- Excesso de treino gera fadiga/estresse e reduz eficiência.
- Treino influencia técnicas, atributos, personalidade, vínculo e evolução.
- O sistema deve evitar rotina obrigatória e repetitiva.

## 9. Missões e narrativa sistêmica

- Missões principais desenvolvem a campanha.
- Secundárias aprofundam regiões/personagens.
- Missões pessoais tratam memórias, relações e conflitos de criaturas.
- Eventos especiais podem abrir segredos, técnicas, qualidades ou evolução.
- Objetivos, diálogos e desfechos podem variar por estado anterior.
- Consequências podem surgir muito depois da decisão.
- O conteúdo narrativo concreto será documentado em `HISTORIA_E_CANONE.md` após aprovação na conversa RPG.

## 10. Inventário, itens, equipamentos e economia

### 10.1 Categorias

- recuperação de HP/MP/status/condição;
- treinamento;
- materiais;
- recurso especial equivalente às cartas, se aprovado;
- itens-chave;
- equipamentos especiais.

### 10.2 Equipamentos

- Poucos e com efeitos únicos/situacionais.
- Podem ter compatibilidade individual ou por forma.
- Não substituem técnicas naturais, treinamento ou evolução.
- Exemplos apresentados no histórico não são itens definitivos.

### 10.3 Obtenção e fabricação

- Exploração, missões, lojas, recompensas e criação.
- Itens simples podem ser fabricados no inventário.
- Equipamentos avançados exigem oficina/instalação.
- Receitas podem ser descobertas, compradas ou liberadas por história.

### 10.4 Economia

- Modelo misto: moeda principal, trocas de materiais e comerciantes especiais.
- `Bits` era a moeda Digimon e não está aprovada para o universo original.
- Progressão não deve exigir grind excessivo de moeda.

## 11. Salvamento

- Saves manuais durante exploração, salvo restrições narrativas específicas.
- Autosave após marcos, batalhas importantes e capítulos.
- Pontos de controle narrativos registram decisões no caminho atual.
- Múltiplos arquivos; saves manuais antigos não são apagados automaticamente.
- Carregar save anterior permite explorar outra escolha.
- Persistência inclui atributos, XP, treino, emoções, vínculo, personalidade, memórias, evoluções, relações, inventário, missões, decisões, hora e clima relevante.

## 12. Multiplayer cooperativo

### 12.1 Experiência aprovada

- 1 a 4 jogadores.
- Partida privada por convite.
- Campanha do anfitrião.
- Exploração conjunta e combate por turnos cooperativo.
- Cada jogador controla seu parceiro.
- Parceiros preservam progressão individual.
- Inventários individuais.
- O anfitrião continua offline/solo após a saída dos convidados.

### 12.2 Pendências de design/rede

- Decisão técnica aprovada em 13/12/2026: anfitrião autoritativo, persistência híbrida, reconexão por identidade/token/snapshot/sequência e encerramento seguro se o anfitrião cair.
- como a equipe determinada pela história acomoda parceiros dos convidados;
- política detalhada de mesclagem para cada estado persistente dos convidados;
- como decisões do anfitrião afetam memórias/vínculos de convidados;
- entrada durante missão/batalha;
- regras de substituição por IA após desconexão; a reconexão técnica básica já foi aprovada;
- validações específicas da autoridade em cada sistema de combate e exploração;
- conflitos de save, versão e conteúdo;
- tecnologia de convite/NAT/relay e custo operacional;
- se anfitrião P2P é apenas protótipo ou arquitetura final.

## 13. Arte, sprites e animação

### 13.1 Padrão

- Pixel art detalhada, legível e consistente.
- Anatomia, cores, silhueta e proporções preservadas entre poses.
- Exploração: frente, costas, lados, idle, caminhada e corrida.
- Batalha: frente/costas conforme apresentação final, idle, ataque, técnica, dano, vitória, derrota e evolução.
- Fundos transparentes e quadros dimensionados para importação real.

### 13.2 Processo aprendido

Os testes com Digimon mostraram que uma ficha bonita pode conter anatomia inconsistente e quadros inutilizáveis. O processo recomendado é:

1. conceito e silhueta;
2. pose/modelo principal aprovado;
3. vistas ortográficas consistentes;
4. animações separadas;
5. validação de dimensões, pivôs e continuidade;
6. integração e teste no Godot.

Pixel-Lab local é apenas uma possível ferramenta; sua existência/capacidade ainda não foi verificada.

## 14. Interface e controles

- Joystick virtual para exploração mobile.
- Botão de interação e acesso ao menu.
- Toque para menus, técnicas e alvos.
- Teclado/setas/WASD servem ao desenvolvimento desktop.
- Menu clássico de Golden Sun foi aprovado na fase GBA, mas a apresentação atual após a mudança de plataforma não foi reconfirmada.
- Acessibilidade, mapeamento, escala de UI e orientação de tela estão pendentes.

## 15. Conteúdo legado Digimon preservado

Para não perder decisões, a última lista histórica antes da mudança continha 17 formas Bebê II após remover DemiVeemon:

| Bebê II | Evolução(ões) Novato aprovadas na fase Digimon |
|---|---|
| Koromon | Agumon / BlackAgumon |
| Tsunomon | Gabumon / Elecmon |
| Tanemon | Palmon / Floramon |
| Motimon | Tentomon / Hagurumon |
| Bukamon | Gomamon / Betamon |
| Pyocomon | Biyomon / Falcomon (2006) |
| Tokomon | Patamon / Candlemon |
| Nyaromon | Salamon / Renamon |
| Upamon | Armadillomon / Gizamon |
| Poromon | Hawkmon |
| Chocomon | Lopmon / Wormmon |
| Gigimon | Guilmon / Candlemon |
| Gummymon | Terriermon / Tapirmon |
| Yaamon | Impmon |
| Pagumon | PicoDevimon / Gazimon |
| Minomon | Wormmon |
| Hopmon | Monodramon |

Essa tabela não autoriza usar Digimon no jogo atual. Ela registra o trabalho histórico e a origem de regras como ramificação máxima, forma principal e evolução temporária.

## 16. Contradições e decisões pendentes

### Contradições que exigem decisão

1. **Nome:** o pedido atual usa `Projeto Aurora`, mas o histórico diz que o nome nunca foi aprovado.
2. **Elenco fixo vs cooperativo:** o planejamento antigo proíbe novas criaturas/recrutamento; o cooperativo prevê um parceiro próprio por jogador.
3. **Equipe pela história vs parceiros dos convidados:** falta regra para composição, balanceamento e cenas.
4. **Original vs sistemas Digimon:** Digi-Modify, Brasões, Bits, estágios e Mundo Digital não têm equivalentes aprovados. O triângulo Vacina/Vírus/Informação foi reconfirmado para o jogo atual.
5. **Apresentação de batalha:** Golden Sun foi aprovado durante a fase GBA; depois foram citados sprites de batalha no estilo Pokémon Black/White. Não há decisão final após a mudança de plataforma.
6. **Formas temporárias:** na fase inicial, evolução permanente ramificada e transformação temporária coexistiam; na fase Digimon, apenas Novato era permanente e formas superiores revertiam. A regra exata para originais precisa ser fechada.
7. **Formação de equipe no solo:** elenco fixo e equipe narrativa coexistem com treinamento profundo de várias criaturas; não foi definido acesso/gestão fora das batalhas.

### Pendências matemáticas e de conteúdo

- fórmula de dano, cura, precisão, esquiva, crítico e defesa;
- desempate de Velocidade e alterações dentro da rodada;
- custos/recargas/regeneração finais;
- chance, pilha, duração e cura de status;
- ação econômica de ataques combinados e autonomia;
- nível máximo e curvas de XP;
- ganhos, limites e recuperação de treinamento;
- número, nomenclatura e requisitos das evoluções originais;
- regras do quinto slot/recurso especial;
- limites de itens, equipamentos e fabricação;
- moeda, preços, recompensas e ritmo econômico;
- protagonista, história, mundo, criaturas, técnicas, itens e missões canônicas;
- resolução, orientação, escala, UI e requisitos mínimos Android;
- provedor de relay/NAT, autenticação pública e políticas detalhadas de mesclagem cooperativa.

## 17. Fora de escopo ou não confirmado

- MMO/mundo persistente, PvP, chat global e torneios não foram escolhidos; apareceram apenas como opções.
- Captura não pertence ao planejamento aprovado.
- Publicação comercial não faz parte do objetivo declarado.
- Protótipo, commits, repositório Git e integração Pixel-Lab citados anteriormente não foram recuperados nem verificados.
- Nenhum exemplo numérico ou nome ilustrativo deve ser tratado como conteúdo final.

## 18. Próximo portão de decisão

Antes de implementar funcionalidade, o usuário deve validar esta reconstrução e escolher somente o necessário para um recorte vertical:

1. confirmar o status do nome provisório;
2. confirmar quais regras Digimon viram sistemas originais, quais ficam adiadas e quais são removidas;
3. resolver equipe solo/co-op e políticas narrativas de mesclagem dos parceiros; a divisão técnica da persistência já foi aprovada;
4. confirmar o modelo de evolução original;
5. confirmar a apresentação de batalha;
6. aprovar a primeira criatura/conteúdo placeholder ou autorizar placeholders puramente técnicos.

