# Cores não listadas da Tessa Bag

As oito Tessas do lançamento usam um cadastro explícito de links, fotos e IDs em `static/js/tessa-linked-variants.js.tpl`. Todas possuem a tag `tessabag`; essa tag é mantida, mas não é usada para descobrir os produtos na busca pública, pois produtos não listados ficam fora dela.

O código é incluído por `layouts/layout.tpl` somente nos oito IDs cadastrados. Em cada página, apresenta todas as cores na mesma ordem, destaca a cor atual e mantém links HTML reais para as demais. A visibilidade, o noindex, o preço, o estoque e o formulário de compra não são alterados. A lista substitui a resposta parcial do script legado do layout, inclusive quando ele termina de carregar depois.

| ID | Link após `/produtos/` | Cor |
| --- | --- | --- |
| 382916813 | tessa-bag-ponyhair-prata/ | Ponyhair / Prata (primeira opção) |
| 386752981 | tessa-bag-preto-croco-prata/ | Preto croco / Prata |
| 386752720 | tessa-bag-off-white-croco-prata/ | Off-white croco / Prata |
| 386368229 | tessa-bag-offwhite-croco-dourado/ | Off-white croco / Dourado |
| 386367728 | tessa-bag-lizard-turquesa-prata/ | Lizard turquesa / Prata |
| 386367084 | tessa-bag-marrom-croco-dourado/ | Marrom croco / Dourado |
| 386366087 | tessa-bag-piton-malagueta-dourado/ | Píton malagueta / Dourado |
| 386365036 | tessa-bag-preta-croco-dourado/ | Preto croco / Dourado |

As URLs e as fotos foram verificadas nas páginas diretas em 09/12/2026. Na própria cor, a miniatura usa os metadados atuais da página; as outras sete usam as fotos verificadas do cadastro. Uma miniatura indisponível mantém o nome e o link da cor.

## Manutenção

Este cadastro atende às oito URLs fornecidas. Acrescentar uma nova cor, alterar uma URL, trocar as fotos cadastradas ou retirar uma cor do lançamento requer atualizar o registro. Novos IDs também devem entrar na condição do layout. A tag sozinha não inclui automaticamente produtos não listados novos. Para uma descoberta automática por tags, é necessária uma fonte de catálogo que inclua os não listados, como uma integração administrativa autenticada.

Validação automatizada: `node --test .github/tests/tessa-linked-variants.cjs` (NODE_PATH com jsdom e twig). O deploy já executa esse teste junto aos testes existentes do tema.

## Miniaturas no celular

O script da descrição atribui a altura da faixa a `tvp.style.flexBasis`. Com `.eora-blg-strip` horizontal, o navegador usava esse valor como largura. Os recálculos seguintes mediam essa largura reduzida e estreitavam a faixa novamente. No mobile (até 768 px), o tema mantém a faixa pai em coluna; a trilha das fotos continua horizontal, com rolagem e sem encolher. A base flexível passa a representar a altura, como o dimensionamento da descrição espera. Desktop mantém a coluna original de miniaturas.

## Galeria e experiência da Tessa

No celular (até 768 px), a galeria mostra uma foto grande por vez em uma faixa com rolagem horizontal e encaixe nativo. As miniaturas abaixo ficam ocultas; indicadores discretos permitem escolher as fotos. As mesmas imagens cadastradas continuam disponíveis, com as galerias e controles do desktop preservados.

As três fotos da experiência ficam sem gap nem padding entre si. Quando vêm imediatamente após o bloco do vídeo, o intervalo passa a 16 px no celular e 24 px no desktop, removendo a margem inferior extra do vídeo. Os ajustes ficam restritos aos oito produtos Tessa registrados.

## Reprodução dos vídeos

Os players Vimeo do banner e dos três cards da Tessa mantêm o link/ID cadastrado e a escolha de desktop/celular feita pelo código da descrição. O tema usa background=1, autoplay=1, loop=1, muted=1 e playsinline=1, com controls=0, título/autor/avatar ocultos e sem interação de clique. Autopause fica desativado para que os players não parem uns aos outros. O aparelho ainda pode bloquear autoplay (por exemplo, no modo de economia de energia do iPhone); não são adicionados controles ou botões de play para contornar essa restrição. A atualização também acompanha iframes criados com atraso e mudanças do src ao alternar a largura da tela, preservando o hash de vídeos não listados.
