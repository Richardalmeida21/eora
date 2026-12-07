# Favoritos da Marcela

Página `/favoritosdamarcela/`, conforme briefing de outubro/2026. As configurações ficam em **Favoritos da Marcela**, no menu principal do editor do tema.

## Versão antiga no ar durante a preparação

- Nova versão: `/favoritosdamarcela/`.
- Versão antiga da campanha: `/favoritosdamarcela/?marcela_antiga=1`.
- Enquanto **Ativar nova versão no menu** estiver desmarcado, os links e imagens do menu apontam para a versão antiga. A nova não é indexada enquanto estiver em preparação.
- Quando estiver pronta, marque a opção e publique: o menu passa a apontar para o endereço normal. O endereço antigo continua disponível para conferência; removê-lo definitivamente será uma ação posterior.

## Cadastro

1. **Banner principal:** primeira foto das galerias desktop e mobile, ou vídeo MP4/Vimeo/YouTube. **Fotos sem corte:** desktop 2400 × 800 px (3:1), mobile 1600 × 2000 px (4:5). **Vídeo sem corte:** a altura do banner se adapta ao vídeo reproduzido. MP4 usa metadados do arquivo, e Vimeo consulta as dimensões nativas pelo Player SDK; a altura se ajusta automaticamente, sem precisar conhecer a resolução. Enquanto aguarda o Vimeo, usa enquadramento panorâmico 3:1. Para YouTube, adota 16:9 por padrão. Campos opcionais (`marcela_hero_video_ratio_desktop` / `marcela_hero_video_ratio_mobile`) permitem informar manualmente uma proporção quando a detecção falhar ou quando o YouTube utilizar outro enquadramento. Para vídeo mobile MP4, recomenda-se 1080 × 1350 px ou 1080 × 1920 px. Manter proporção e preencher 100% da faixa sem cortes exige ajustar a altura do banner ao arquivo; não é possível impor uma faixa de outra proporção e garantir ausência de cortes, faixas vazias e distorções ao mesmo tempo. O vídeo respeita redução de movimento e tem botão reproduzir/pausar. Sem nova foto, mantém o banner da campanha original.
2. **Categorias visuais:** até 15 slots opcionais. Ative o slot e informe foto, nome e tag exata. Descrição, foto mobile, ordem e link são opcionais. O clique busca os produtos da loja pela tag exata, independentemente das categorias do produto; o link é utilizado ao abrir em nova aba. São 3 categorias desktop, com continuação quando há mais de 3, e 2 mobile.
3. **Catálogo:** “Todos” reúne automaticamente os produtos de todas as tags dos filtros visuais ativos, sem depender de uma categoria da Nuvemshop. Todas as páginas de cada busca são carregadas; produtos repetidos aparecem uma única vez. Para incluir um produto, mantenha-o disponível na loja e cadastre nele a tag exata de um dos filtros. A ordem segue os filtros e os resultados da busca; os controles de ordenação continuam disponíveis. Começa com 12 desktop/6 mobile; Mostrar mais adiciona outras 3 fileiras.
4. **Shop the look:** ative o look e envie a foto; ela aparece mesmo sem produtos selecionados. Use fotos de 1600 × 1600 px. No próprio look há dois campos de link de produto e nomes opcionais para os botões. Esses links têm prioridade. Como alternativa, os dois primeiros produtos selecionados em Organização dos produtos em destaque > Favoritos da Marcela — Look de mesmo número continuam funcionando. Sem links ou produtos, clicar abre apenas a foto ampliada. Looks desativados ou sem foto ficam ocultos.
5. **Conteúdos da Marcela:** até 10 fotos/GIFs opcionais de 1600 × 2400 px, com título acima, descrição e botão com link abaixo. Há 4 itens desktop com continuação e 1 mobile. Usa o arquivo original para preservar GIFs.

Cada galeria de foto usa apenas o primeiro arquivo. As fotos mobile são opcionais; sem elas, reutiliza a versão desktop. Os carrosséis de fotos usam ordem numérica crescente; em empate, permanece a ordem dos slots.

## Conteúdo anterior

As seleções manuais **Catálogo 1 a 10** e os quatro blocos da Página de campanha 4 deixam de alimentar a grade. Os controles antigos de catálogo foram retirados do editor, pois não alimentam mais a página; a grade continua vindo das tags dos filtros. Os produtos de Shop the look continuam sendo selecionados separadamente.

Looks e conteúdos não têm imagens fictícias na loja: permanecem ocultos até serem cadastrados. A prévia local usa fotos reais da página atual apenas para demonstrar esses componentes; esse conteúdo demonstrativo não é enviado para o tema.

## Verificação local

- `node --test .github/tests/marcela-category.cjs`: união das tags em Todos, paginação, alternância entre filtros e Todos, duplicatas, buscas vazias, endpoint das tags e falha de rede.
- `node --test .github/tests/marcela-looks.cjs`: foto sem produtos, links diretos, seleção de produtos existente e campos do editor.
- `node .github/tests/marcela-browser.cjs`: cenários históricos da seleção manual; precisam de fixtures de feed para o novo catálogo por tags.
- `node .github/tests/marcela-harness.cjs`: prévia local na porta 4178. Usa arquivos de validação em `C:/Temp/eora-marcela-validation` (configurável com `MARCELA_VALIDATION_DIR`).
- Regressão Best Sellers: harness `--check --serve`, `best-sellers-browser.cjs`, `best-sellers-category.cjs`.

Os testes de navegador usam as dependências já instaladas em `C:/Temp/eora-bolsas-validation/node_modules` via `NODE_PATH` e o Chromium local. Nenhum endpoint de compra ou checkout é chamado.
