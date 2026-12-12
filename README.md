# Projeto Aurora (identificador provisório)

Fundação técnica de um RPG 2D de criaturas em Godot 4, com campanha offline completa e cooperativo opcional para até quatro jogadores.

O projeto ainda não possui nome oficial, conteúdo canônico ou criaturas aprovadas. A cena atual é um laboratório técnico com arte placeholder.

## Requisitos

- Godot 4.7.2.
- Git.
- PowerShell para o verificador local no Windows.
- Python 3.11+ para ferramentas de dados e sprites.

## Executar

1. Abra `project.godot` no Godot.
2. Pressione `F6`/`F5`, ou execute pelo terminal:

```powershell
godot --path .
```

Movimentação de desenvolvimento: `WASD` ou setas.

## Verificar

```powershell
powershell -ExecutionPolicy Bypass -File tools/verify.ps1
```

O verificador importa o projeto em modo headless e executa o smoke test. Ele não substitui testes em dispositivo Android.

Para executar a verificação completa de portfólio, incluindo ferramentas Python:

```powershell
powershell -ExecutionPolicy Bypass -File tools/quality.ps1
```

Python 3.11+ é necessário para a validação de dados; não é uma dependência do jogo exportado.

Para gerar e verificar o APK Android debug:

```powershell
powershell -ExecutionPolicy Bypass -File tools/test-android.ps1
```

O script exige Android SDK, JDK compatível e templates de exportação do Godot 4.7.2. Builds ficam em `exports/` e não são versionados.

## Organização

```text
assets/                 Arte, áudio e fontes (somente placeholders por enquanto)
data/                   Recursos orientados a dados
docs/                   GDD, decisões e arquitetura
src/application/        Casos de uso e orquestração
src/domain/             Regras determinísticas sem apresentação/rede
src/infrastructure/     Persistência, transporte e integrações
src/presentation/       Cenas, UI, animação e entrada
tests/                  Testes automatizados
tools/                  Scripts de desenvolvimento
```

Consulte também [docs/ENGENHARIA.md](docs/ENGENHARIA.md) e os [ADRs](docs/adr/README.md).

O estado de cada sistema está em [docs/MATRIZ_IMPLEMENTACAO.md](docs/MATRIZ_IMPLEMENTACAO.md).

Leia [AGENTS.md](AGENTS.md) e [docs/GDD.md](docs/GDD.md) antes de desenvolver funcionalidades.

