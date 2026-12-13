# Plano de implementação

Este plano organiza o trabalho sem presumir decisões pendentes. Nenhuma etapa técnica do histórico foi verificada no workspace atual.

## Estado técnico real em 12/12/2026

- O workspace estava vazio antes da reconstrução documental e agora contém a fundação Godot descrita em `ESTADO_TECNICO.md`.
- Nenhum `project.godot`, cena, script, repositório Git ou asset do jogo foi encontrado aqui.
- Os ZIPs e arquivos citados na conversa antiga existiam no sandbox daquela conversa e não foram encontrados no OneDrive.
- O commit `ba4b326`, mencionado pelo assistente antigo, não pode ser verificado e não deve ser tratado como existente.
- A cena de laboratório é um protótipo técnico sem conteúdo canônico; seu estado de teste é registrado em `ESTADO_TECNICO.md`.
- Pixel-Lab local e qualquer integração MCP de arte não foram localizados nem avaliados.

## Portão 0 — validação do planejamento

Antes de código de jogo:

1. Usuário revisa `GDD.md`, `DECISOES_APROVADAS.md` e a lista de contradições.
2. Resolver apenas as pendências necessárias ao primeiro recorte vertical:
   - identidade original mínima da primeira criatura;
   - estrutura da equipe solo e cooperativa;
   - regra de formas/evoluções aplicável às criaturas originais;
   - substituto, remoção ou adiamento de Digi-Modify/Brasões/atributos Digimon;
   - alvo inicial (Android é o único alvo histórico claro);
   - apresentação de batalha atual.
3. Definir critérios do primeiro protótipo; sem criar conteúdo narrativo por inferência.

## Fase 1 — fundação verificável

- Criar projeto Godot 4 versionado em Git.
- Configurar renderização 2D/pixel art, resolução base e escala para celular.
- Criar testes e uma cena de laboratório separada do conteúdo canônico.
- Definir camadas: domínio/dados, apresentação, persistência e rede.
- Implementar entrada por teclado para desenvolvimento e abstração preparada para joystick virtual/toque.
- Usar placeholders explicitamente identificados.

**Saída:** aplicação inicia, cena de laboratório abre e movimentação local funciona sem rede.

## Fase 2 — núcleo de combate offline

- Modelos orientados a dados para combatente, atributos, técnicas, afinidades, status e recursos.
- Ordem determinística por Velocidade e rodadas.
- Ações: ataque, técnica, defesa e item.
- MP, recarga, alvos e resolução de efeitos.
- Movimento/animação automática desacoplados da resolução lógica.
- Equipes assimétricas de 1 a 4.
- Testes automatizados da ordem, recursos, derrota e status.

**Saída:** batalha completa local com placeholders e relatório determinístico de ações.

## Fase 3 — exploração offline e persistência

- Mapas exteriores/interiores, transições, interação e seguidores.
- Gatilhos de cenas, missões e batalhas.
- Inventário, itens, equipamentos especiais e fabricação mínima.
- Save versionado com múltiplos slots, autosave e checkpoint narrativo.
- Estado de criatura preparado para emoções, vínculo, personalidade, memória e relações.

**Saída:** explorar, interagir, entrar em combate, retornar ao mapa, salvar e carregar.

## Fase 4 — progressão vertical mínima

- XP individual por participação.
- Pequenos ganhos por nível e ganhos principais por treinamento.
- Um treinamento comum e um treino interativo especial.
- Fadiga, estresse e motivação.
- Confiança, afeto e respeito.
- Uma evolução ramificada de teste, somente depois de aprovada para criaturas originais.

**Saída:** uma criatura placeholder percorre um ciclo completo de treino, combate, vínculo e evolução testável.

## Fase 5 — cooperativo em rede local

- Autoridade da sessão definida: anfitrião da campanha, conforme ADR 0002.
- Dois jogadores no mesmo mapa, depois expansão a quatro.
- Sincronização de entrada na batalha e estado de combate.
- Turnos e resolução comandados por autoridade, com mensagens determinísticas.
- Entrada/saída segura de convidados e continuidade solo do anfitrião.
- Testes de latência, desconexão e reconexão.

**Saída:** dois clientes e depois quatro clientes completam exploração e batalha sem divergência.

## Fase 6 — cooperativo pela internet

- Convites privados.
- Solução de NAT/relay ou serviço equivalente, após decisão de arquitetura e custo.
- Autenticação/identidade mínima se necessária.
- Segurança de dados, validação de mensagens e compatibilidade de versões.
- Política explícita de persistência dos convidados e conflito de saves.

**Saída:** sessão privada funcional entre redes diferentes, com recuperação de falhas definida.

## Fase 7 — sistemas avançados

- Personalidade dinâmica e memórias explicáveis.
- Autonomia de aliados com razões observáveis e limites de controle.
- Relacionamentos e ataques combinados manuais/espontâneos.
- IA de inimigos e chefes adaptativa, sem informação privilegiada.
- Dia/noite, clima, terreno e missões dinâmicas.
- Economia, oficinas, comerciantes especiais e conteúdo opcional.

## Fase 8 — produção de conteúdo e acabamento

- Pipeline validado de concept art → modelo aprovado → vistas → animações → importação Godot.
- Sprites consistentes de exploração e batalha.
- Efeitos, áudio, interface, acessibilidade e controles móveis.
- Conteúdo canônico importado da conversa narrativa somente após aprovação.
- Balanceamento, profiling em dispositivos Android e testes de campanha offline/co-op.

## Critérios permanentes

- Offline nunca depende de servidor.
- Rede não contém regras de combate duplicadas; usa o mesmo domínio determinístico.
- Conteúdo e balanceamento vivem em dados editáveis.
- Cada entrega informa o que foi implementado, testado e ainda simulado.
- Nenhum sistema específico de Digimon é codificado como definitivo sem decisão de adaptação.

