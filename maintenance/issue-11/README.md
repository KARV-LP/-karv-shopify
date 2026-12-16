# Issue #11 — preparação comercial (fase 1)

## Base de trabalho e proteção de produção

A loja pública usa Dawn modificado; o tema versionado em `main` é o tema customizado KARV, não uma cópia idêntica de Dawn. Os templates de produto, coleção e carrinho não foram encontrados nos caminhos padrão do repositório nesta auditoria. Por isso o tema customizado não deve receber um deploy substituindo o Dawn sem validação de paridade.

Foi duplicado o Dawn publicado para um tema não publicado de desenvolvimento: **KARV — Issue #11 (desenvolvimento)**. Os ajustes abaixo foram efetuados e salvos exclusivamente nessa cópia. A loja pública e os dados dos produtos não foram alterados.

`apply-dawn-fixes.sh` registra as alterações reproduzíveis para uma exportação local do Dawn original. É um script de manutenção, não um tema Shopify nem um deploy. Ele deve ser executado somente em uma cópia local descartável compatível, após revisão dos pré-requisitos; o `main` customizado permanece intacto.

## Alterações salvas na cópia

| Arquivo Dawn | Correção |
|---|---|
| templates/index.json | Título de vitrine e CTA Ver produtos |
| templates/collection.json | Grade 3 colunas desktop, 2 mobile, proporção quadrada |
| snippets/card-product.liquid | Removido posicionamento inline que causava recorte; leitura de URL Spline escalar/lista |
| assets/component-card.css | Preservação da imagem completa em cards (contain) |
| sections/header-group.json | Texto de boas-vindas pt-BR |
| sections/footer-group.json | Newsletter em pt-BR |
| templates/product.json | Compartilhamento e recomendação em pt-BR |
| sections/spline-viewer.liquid | Extrai primeira URL quando metafield é uma lista; escape do atributo; altura responsiva |

## Evidências e verificação (16/12/2026)

- JSON dos cinco arquivos de configuração: validação jq concluída.
- Catálogo: captura 1440px e 390px; recorte estreito anterior resolvido, imagens completas sem deformar a silhueta, títulos/preços preservados. Fotografias originais têm proporções diferentes; padronização dos arquivos de mídia ainda pendente.
- Home: captura 1440px e 390px; texto e CTA atualizados, identidade e imagens originais preservadas.
- Produto Dragão Imperial: captura desktop confirma preço, galeria, compra e tradução do compartilhamento exibidos. O viewer 3D continuou vazio na captura após ajuste; não se declara solução validada. Investigar carregamento efetivo da cena/CDN, WebGL e comportamento em dispositivos reais. O ajuste na leitura evita passar a lista inteira como URL.
- Logotipo mantém baixo contraste; requer versão aprovada de alto contraste ou aprovação de ajuste de fundo.
- O teste público de carrinho descrito na issue ocorreu antes desta etapa; checkout, frete, pagamentos e pedido real não foram testados.
- Não foram feitos testes de interação no tema de desenvolvimento, teste de desempenho quantitativo ou compra real. Capturas de revisão obtidas pelo preview Shopify.

## Catálogo e aprovações

A auditoria confirmou sete itens no catálogo e dois disponíveis. Os quatro itens denominados Aparador Modular Carvalho Natural, Banco Metálico Acabamento Fosco, Poltrona Modular Tecido Luxo e Mesa de Centro Madeira Sólida pertencem à coleção de exemplo do tema. Aguardam autorização para despublicação, sem exclusão. As poltronas Oriental Dragão Imperial, Mandala e Red Dragon exigem revisão de títulos/SKUs, disponibilidade e ficha de construção; valores comerciais e estoque não foram alterados.

Puff Model#1: cadastro depende de confirmar preço, SKU, prazo, disponibilidade, embalagem/frete e selecionar as mídias finais, além de revisar alegações técnicas.

## Próximas etapas da issue

- [x] Auditoria do catálogo.
- [x] Branch e cópia não publicada.
- [x] Ajustes funcionais iniciais e capturas de home/catálogo.
- [ ] Definir se Dawn ou tema customizado será a base versionada canônica; importar versão apropriada sem sobrescrever trabalho existente.
- [ ] Aprovar curadoria e criar coleções comerciais reais (Puffs, Poltronas).
- [ ] Implementar vitrine de produtos selecionados, menu e contraste logo após aprovação de direção visual; não inserir dados inventados.
- [ ] Corrigir especificações comerciais aprovadas e conferir perfis sociais.
- [ ] Validar o visualizador 3D ou aprovar fallback, checar interações desktop/mobile e acessibilidade.
- [ ] Validar pagamento, frete por CEP, consentimento e checkout em condição autorizada.
- [ ] Validar integrações de Pinterest/Google, feeds e eventos, evitando duplicidade.
- [ ] Revisão e aprovação explícita antes de merge/publicação. Nenhuma alteração em DNS neste escopo.

Este PR documenta uma entrega parcial de desenvolvimento. Não fecha a issue e não autoriza publicação.
