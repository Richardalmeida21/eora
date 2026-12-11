# Home secundária

No personalizador do tema, abra **Home secundária**. Cadastre os banners 1, 2 e 3 e salve/publice as alterações. Marque **Ativar Home secundária** para substituir apenas o carrossel principal da home atual. Desmarque para restaurar a home anterior, com a ordem das seções e todos os seus cadastros preservados.

Os banners são três seções verticais de quase uma tela inteira, com fotos de ponta a ponta, texto e botão no estilo atual da Eora e indicadores na lateral. No computador, o texto fica no canto inferior direito; no celular, centralizado junto à base. Os banners ficam um embaixo do outro, sem carrossel horizontal. Depois do terceiro banner, todas as outras seções da home continuam na mesma ordem, incluindo faixa de avisos, coleções, produtos, institucional e rodapé. A navegação funcional da Eora é mantida. Ao rolar até outro banner, a imagem recebe um zoom discreto de acomodação e o texto entra com um leve deslocamento e fade. O mouse ou gesto vertical no celular faz uma passagem suave de 600 ms para o próximo banner, como a referência TIG, com um banner por gesto. Depois do último banner (ou acima do primeiro), a rolagem normal do documento continua. Zoom e entrada do texto acompanham a passagem. A preferência de movimento reduzido mantém rolagem nativa sem esse encaixe. Sem JavaScript, os banners continuam legíveis.

Se título, texto do botão ou link secundários estiverem vazios, são reaproveitados os campos do overlay do banner da home atual, quando habilitado. Campos próprios preenchidos continuam tendo prioridade.

Cada banner possui foto desktop, foto celular, texto pequeno, título, botão, destino, descrição acessível, posição do enquadramento e cor do texto.

| Imagem por banner | Recomendado | Mínimo | Proporção |
| --- | --- | --- | --- |
| Computador | 3840 × 2160 px | 1920 × 1080 px | 16:9 |
| Celular | 1600 × 2844 px | 1080 × 1920 px | Aproximadamente 9:16 |

Envie uma foto em cada campo; apenas a primeira é usada. Exporte JPG de alta qualidade ou WebP a partir do original. O tema serve o arquivo original, sem variantes pequenas que prejudiquem a nitidez. A primeira imagem é prioritária; as seguintes carregam sob demanda.

Cada banner ocupa toda a largura e a altura da tela menos uma faixa de 4% (limitada a 24–48 px), revelando o início do próximo banner ou da próxima seção. A imagem preenche o banner com `object-fit: cover`: não deforma a foto nem deixa faixas, mas pode cortar as bordas conforme a proporção do aparelho. Nenhum tamanho único elimina recortes em todas as telas. Mantenha o assunto principal na região central e o topo livre para o menu; use os campos de texto em vez de gravar títulos na foto. A foto mobile evita que uma composição horizontal seja cortada em excesso no celular. Sem a versão mobile, usa-se a desktop; um banner com somente foto mobile também é exibido.

Banners sem foto não são renderizados. Caso todos estejam vazios, a home anterior continua aparecendo, mesmo com a opção marcada, para evitar uma página vazia. A alteração é restrita à rota inicial e não altera categorias, produtos ou campanhas.

## Verificação

O fluxo automatizado de publicação executa os testes da alternância, restauração, uploads responsivos, prioridade das imagens, campos do painel, escapes dos textos e indicadores com rolagem/redução de movimento, além das verificações existentes de campanhas e Marcela.

## Preview sem ativar

1. Envie os banners e ajuste textos/links no painel **Home secundária**.
2. Salve as alterações mantendo **Ativar Home secundária** desmarcado.
3. Clique em **Preview da Home secundária ↗** no mesmo painel. Abre uma nova aba da loja em `/?exit_preview_theme_installation=1&eora_home_preview=1`.
4. Confira fotos, enquadramento, botões, animação e as demais seções depois do terceiro banner. Após novas edições, salve e atualize a aba.
5. Marque a ativação somente quando estiver tudo aprovado.

A prévia renderiza os mesmos templates, CSS e JavaScript usados quando a opção está ativa, com os valores salvos. Não altera configurações, cookies ou armazenamento local, nem persiste a seleção ao abrir a home normal. A seleção de preview é feita no navegador desta aba, mantendo o HTML público independente da query e evitando que cache/sessão reaproveite a prévia na home normal. As imagens ficam em um template inerte até o link de preview ser aberto. A URL funciona como link de revisão (não é uma página privada autenticada). O endereço de prévia recebe `noindex, nofollow, noarchive`; sem imagens salvas, exibe uma orientação em vez de fingir que a home atual é a nova. Edições não salvas no personalizador ainda não ficam disponíveis nessa nova aba.

O link do painel inclui a saída nativa de rascunhos (`exit_preview_theme_installation=1`) para evitar que uma sessão de revisão de outro tema carregue uma cópia antiga sem o preview secundário. O quadro do editor continua refletindo o estado da ativação; use o link Preview para conferir os banners antes de ativar.

## Botões em celulares

O bloco de título e botão usa 100 px de respiro inferior no celular, mais a área segura do aparelho. Quando o Safari expõe barras sobre a área do layout, o tema mede a diferença com a área visual e levanta o bloco automaticamente, sem alterar a altura dos banners nem a passagem entre eles. A medida acompanha resize/scroll do VisualViewport, ignora zoom por pinça e tem fallback sem essa API. O botão tem alvo de toque mínimo de 44 px.
