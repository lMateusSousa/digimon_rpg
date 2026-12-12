# Pipeline de sprites

Cada spritesheet aprovada deve ficar ao lado de um manifesto `*.sprite.json`.

Campos obrigatórios:

- `id`: identificador estável em `lower_snake_case`;
- `image`: PNG relativo ao manifesto;
- `frame_width` e `frame_height`: tamanho real de cada quadro;
- `animations`: mapa de animação para índices de quadros;
- `required_animations`: lista configurável de animações exigidas para aquele asset.

O validador confere transparência, dimensões divisíveis, existência dos arquivos e índices. Ele não presume anatomia, direções ou animações ainda não aprovadas para o asset.
