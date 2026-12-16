#!/usr/bin/env bash
# Reproduz os ajustes da cópia não publicada do Dawn.
# Executar exclusivamente em exportação local descartável do Dawn original;
# NÃO executar na raiz do tema customizado KARV nem enviar ao tema publicado.
set -euo pipefail
if [[ "${1:-}" != "--copia-dawn-local" ]]; then
  echo "Uso: bash apply-dawn-fixes.sh --copia-dawn-local (dentro de cópia local do Dawn)" >&2
  exit 2
fi
command -v jq >/dev/null
for f in templates/index.json templates/collection.json templates/product.json sections/header-group.json sections/footer-group.json assets/component-card.css snippets/card-product.liquid sections/spline-viewer.liquid; do
  [[ -f "$f" ]] || { echo "Base incompatível: falta $f" >&2; exit 2; }
done
grep -Fq '"type": "image-banner"' templates/index.json
grep -Fq '"heading": "Projetos"' templates/index.json
grep -Fq '"button_label_1": "Adicionar"' templates/index.json
grep -Fq '"image_ratio": "adapt"' templates/collection.json
grep -Fq 'card_product.metafields.custom.spline_url.value' snippets/card-product.liquid
grep -Fq 'product.metafields.custom.spline_url.value' sections/spline-viewer.liquid
if grep -Fq 'assign spline_field = card_product.metafields.custom.spline_url' snippets/card-product.liquid; then
  echo "Ajuste já aplicado; interrompendo." >&2
  exit 2
fi

sed -i 's/"heading": "Projetos"/"heading": "Poltronas de design autoral"/; s/"button_label_1": "Adicionar"/"button_label_1": "Ver produtos"/' templates/index.json
sed -i 's/"text": "Bem vindo a nossa loja"/"text": "Bem-vindo à nossa loja"/' sections/header-group.json
sed -i 's/"newsletter_heading": "Subscribe to our emails"/"newsletter_heading": "Receba novidades por e-mail"/' sections/footer-group.json
sed -i 's/"image_ratio": "adapt"/"image_ratio": "square"/; s/"columns_desktop": 4/"columns_desktop": 3/' templates/collection.json
sed -i 's/"share_label": "Share"/"share_label": "Compartilhar"/; s/"heading": "You may also like"/"heading": "Você também pode gostar"/' templates/product.json
sed -i 's/}" style="position: relative;">/}">/' snippets/card-product.liquid

awk '
  !done && /assign ratio = 1/ {
    print "    assign spline_field = card_product.metafields.custom.spline_url"
    print "    assign spline_url = spline_field.value"
    print "    if spline_field.type contains \"list.\""
    print "      assign spline_url = spline_url | first"
    print "    endif"
    done=1
  }
  {print}
' snippets/card-product.liquid > snippets/card-product.liquid.tmp
mv snippets/card-product.liquid.tmp snippets/card-product.liquid
sed -i 's/card_product.metafields.custom.spline_url.value != blank/spline_url != blank/g; s/{{ card_product.metafields.custom.spline_url.value }}/{{ spline_url | escape }}/g; /url="{{ spline_url | escape }}"/a\        loading="lazy"' snippets/card-product.liquid
cat >> assets/component-card.css <<'CSS'

/* Preserve the artwork and silhouette in native product-card frames. */
.product-card-wrapper .card__media .media img {
  object-fit: contain;
}
CSS
cat > sections/spline-viewer.liquid <<'LIQUID'
{%- liquid
  assign spline_field = product.metafields.custom.spline_url
  assign spline_url = spline_field.value
  if spline_field.type contains 'list.'
    assign spline_url = spline_url | first
  endif
-%}
{% if spline_url != blank %}
  <script type="module" src="https://unpkg.com/@splinetool/viewer@1.12.97/build/spline-viewer.js"></script>
  <div style="margin-top: 24px; padding: 0 16px;">
    <h2 style="font-size: 30px; letter-spacing: 0.15em; text-transform: uppercase; margin-bottom: 12px;">Explore em 3D</h2>
    <spline-viewer
      url="{{ spline_url | escape }}"
      loading="lazy"
      style="width: 100%; height: clamp(360px, 70vw, 850px); display: block;">
    </spline-viewer>
  </div>
{% endif %}

{% schema %}
{
  "name": "Spline 3D Viewer",
  "limit": 1
}
{% endschema %}
LIQUID
grep -n -E 'spline_field|spline_url|card__media\{' snippets/card-product.liquid | head -20
for f in templates/index.json templates/collection.json templates/product.json sections/header-group.json sections/footer-group.json
do
  sed '1,/^ \*\//d' "$f" | jq -e . > /dev/null && echo "JSON ok: $f"
done
