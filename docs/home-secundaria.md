# Home secundária

No personalizador do tema, abra **Home secundária**. Cadastre os banners 1, 2 e 3 e salve/publice as alterações. Marque **Ativar Home secundária** para substituir a home atual. Desmarque para restaurar a home anterior, com a ordem das seções e todos os seus cadastros preservados.

Os banners são três seções verticais de tela inteira, com fotos de ponta a ponta, título central, botão e indicadores na lateral. A navegação funcional da Eora e o rodapé são mantidos. Cada banner possui foto desktop, foto celular, texto pequeno, título, botão, destino, descrição acessível, posição do enquadramento e cor do texto.

| Imagem por banner | Recomendado | Mínimo | Proporção |
| --- | --- | --- | --- |
| Computador | 3840 × 2160 px | 1920 × 1080 px | 16:9 |
| Celular | 1600 × 2844 px | 1080 × 1920 px | Aproximadamente 9:16 |

Envie uma foto em cada campo; apenas a primeira é usada. Exporte JPG de alta qualidade ou WebP a partir do original. O tema serve o arquivo original, sem variantes pequenas que prejudiquem a nitidez. A primeira imagem é prioritária; as seguintes carregam sob demanda.

Cada seção ocupa toda a largura e altura da tela com `object-fit: cover`: não deforma a foto nem deixa faixas, mas pode cortar as bordas conforme a proporção do aparelho. Nenhum tamanho único elimina recortes em todas as telas. Mantenha o assunto principal na região central e o topo livre para o menu; use os campos de texto em vez de gravar títulos na foto. A foto mobile evita que uma composição horizontal seja cortada em excesso no celular. Sem a versão mobile, usa-se a desktop; um banner com somente foto mobile também é exibido.

Banners sem foto não são renderizados. Caso todos estejam vazios, a home anterior continua aparecendo, mesmo com a opção marcada, para evitar uma página vazia. A alteração é restrita à rota inicial e não altera categorias, produtos ou campanhas.

## Verificação

O fluxo automatizado de publicação executa os testes da alternância, restauração, uploads responsivos, prioridade das imagens, campos do painel, escapes dos textos e indicadores com rolagem/redução de movimento, além das verificações existentes de campanhas e Marcela.
