#!/usr/bin/env bash
# Reproduz as alterações aplicadas na cópia não publicada do Dawn em 16/12/2026.
# Não é um deploy. Use apenas em exportação local descartável da base Atelier
# existente no tema de desenvolvimento da Issue #11; não executar em main.
set -euo pipefail
if [[ "${1:-}" != "--copia-dawn-local" ]]; then
  echo "Uso: bash apply-identidade-rebrand.sh --copia-dawn-local" >&2
  exit 2
fi
command -v jq >/dev/null
for f in DESIGN.md assets/karv-atelier.css config/settings_data.json sections/footer-group.json sections/header.liquid sections/karv-atelier-hero.liquid sections/karv-atelier-process.liquid sections/karv-atelier-selection.liquid snippets/card-collection.liquid snippets/card-product.liquid templates/index.json templates/product.json; do
  [[ -f "$f" ]] || { echo "Base incompatível: falta $f" >&2; exit 2; }
done
jq -e '.current.brand_headline == "KARV — Design autoral"' config/settings_data.json >/dev/null
jq -e '.sections["karv_atelier_hero"].type=="karv-atelier-hero"' templates/index.json >/dev/null
grep -Fq 'aspect-ratio: 4 / 5;' assets/karv-atelier.css
grep -Fq 'assign ratio = 0.8' snippets/card-product.liquid
# Logo provisório em texto; arquivo oficial precisa ser enviado ao Shopify.
set -e
grep -n 'shop.name' sections/header.liquid
grep -Eq '\{\{ shop\.name( \| escape)? \}\}' sections/header.liquid
cat > DESIGN.md <<'EOF'
# Identidade Decor — Minimalismo Arquitetônico

## Brand overview
Poltronas e puffs de design autoral, fabricados sob encomenda para clientes que valorizam personalidade, interiores e liberdade de personalização. A identidade deve transmitir clareza, precisão e sofisticação sem competir com as estampas.

## Design thesis
Uma galeria arquitetônica neutra em que cada peça expressa a identidade de quem a escolhe.

## Colors
Palette owned by active Shopify color schemes in config/settings_data.json.
- Preto #181818 — typography, primary buttons, footer.
- Branco #FFFFFF — primary surface and header, light label on dark surfaces.
- Cinza gelo #F0F0EE — secondary sections and soft neutral backgrounds.
- Prata #B7B7B4 — decorative dividers and subtle boundaries, not small text.
- Grafite #585858 — secondary text and contrast section.
No green in the active brand palette. Use accessible dark text and controls on light surfaces.

## Typography
Keep Shopify font-picker families Maven Pro regular (architectural headings) and Inter regular (quiet body) with supplied same-classification fallbacks. Heading scale 110%, body 100%. Hero 36–64px fluid, line-height 1.08, tracking -.035em. Section heads 30–45px, line-height 1.12. Body 15–17px, line-height 1.65. Native prices and navigation readable.

## Spacing and composition
Page max 1400px, grid 24px horizontal/28px vertical. Editorial rhythm 48–80px desktop and 32–48px mobile. Square corners, no decorative shadows. Opening presents one actual product with full visible silhouette and concise copy, followed by curated selection, process story and automated collections. All product-card frames use a 2:3 ratio with contain fit, no clipping. Mobile stacks the opening and uses two product cards per row. Master product images 2000×3000px, Pinterest exports 1000×1500px, JPG/sRGB. Primary view frontal 3/4, then frontal, rear 3/4, contextual photo, optional detail.

## Components
Header white, editable logo setting; until official logo is uploaded, text heading using the editable brand headline. Native menu and shopping icons retained. Primary button black/white, square, outlined secondary button. Cards native product price/title and factual availability with a 2:3 media frame. Product pages use native large contain media gallery and zoom, preserve purchase and payment forms. Footer black with editable brand heading and native menu, newsletter and policies. Inputs retain native accessible labels and visible borders.

## Dos and don'ts
- Use existing merchant-owned imagery and editable settings; replace any old branded images as new assets are approved.
- Preserve geometry, upholstery, velvet appearance and full product silhouette.
- Preserve product price, stock, checkout, variants and automated collections.
- Do not invent stock, material claims or lead times.
- Keep existing menu and store data until approved separately. No claim about checkout availability.
- No green, generic stock imagery, decorative badges, motion clutter, cropped product silhouettes or hardcoded product data.

## Motion philosophy
Quiet and direct: no automatic hero motion or reveal delay; preserve native focus behavior and gallery interactions.
EOF
jq '
.current.brand_headline = "Identidade Decor" |
.current.brand_description = "<p>Poltronas e puffs personalizados. Mobiliário de design autoral, fabricado sob encomenda.</p>" |
.current.logo = "" |
.current.logo_width = 240 |
.current.brand_image = "" |
.current.favicon = "" |
.current.color_schemes["scheme-1"].settings = {background:"#FFFFFF",background_gradient:"",text:"#181818",button:"#181818",button_label:"#FFFFFF",secondary_button_label:"#181818",shadow:"#181818"} |
.current.color_schemes["scheme-2"].settings = {background:"#F0F0EE",background_gradient:"",text:"#181818",button:"#181818",button_label:"#FFFFFF",secondary_button_label:"#585858",shadow:"#181818"} |
.current.color_schemes["scheme-3"].settings = {background:"#FFFFFF",background_gradient:"",text:"#181818",button:"#181818",button_label:"#FFFFFF",secondary_button_label:"#585858",shadow:"#181818"} |
.current.color_schemes["scheme-4"].settings = {background:"#585858",background_gradient:"",text:"#FFFFFF",button:"#FFFFFF",button_label:"#181818",secondary_button_label:"#FFFFFF",shadow:"#181818"} |
.current.color_schemes["scheme-5"].settings = {background:"#181818",background_gradient:"",text:"#FFFFFF",button:"#FFFFFF",button_label:"#181818",secondary_button_label:"#FFFFFF",shadow:"#181818"}
' config/settings_data.json > /tmp/id-settings.json
jq empty /tmp/id-settings.json
cp /tmp/id-settings.json config/settings_data.json
sed -i 's~{{ shop.name | escape }}~{{ settings.brand_headline | default: shop.name | escape }}~g; s~{{ shop.name }}~{{ settings.brand_headline | default: shop.name | escape }}~g' sections/header.liquid
jq '
.sections["karv_atelier_hero"].settings.heading = "Seu estilo. Sua identidade." |
.sections["karv_atelier_hero"].settings.image = "shopify://shop_images/KV_001_ORIENTAL_5.jpg" |
.sections["karv_atelier_hero"].settings.image_alt = "Poltrona oriental Dragão Imperial, design autoral" |
.sections["karv_atelier_hero"].settings.text = "<p>Poltronas e puffs personalizados, com estampas em veludo de toque macio e fabricação sob encomenda.</p>" |
.sections["karv_atelier_hero"].settings.button_label = "Conheça as peças" |
.sections["karv_atelier_selection"].settings.text = "<p>Escolha a peça que traduz o seu estilo.</p>" |
.sections["karv_atelier_process"].settings.image_alt = "Poltrona personalizada em ambiente de interiores" |
.sections["karv_atelier_process"].settings.intro = "<p>Você participa da escolha do revestimento. A Identidade Decor transforma essa escolha em uma peça com identidade.</p>" |
.sections["karv_atelier_process"].settings.button_label = "Converse conosco" |
.sections["collection_list_BgnT6t"].settings.image_ratio = "portrait"
' templates/index.json > /tmp/id-index.json
jq empty /tmp/id-index.json
cp /tmp/id-index.json templates/index.json
jq '.sections.footer.blocks.sobre.settings.heading = "Identidade Decor" | .sections.footer.blocks.explore.settings.heading = "Explore a loja"' sections/footer-group.json > /tmp/id-footer.json
jq empty /tmp/id-footer.json
cp /tmp/id-footer.json sections/footer-group.json
jq '.sections["related-products"].settings.image_ratio = "portrait"' templates/product.json > /tmp/id-product.json
jq empty /tmp/id-product.json
cp /tmp/id-product.json templates/product.json
sed -i 's/assign ratio = 0\.8/assign ratio = 0.6666667/g' snippets/card-product.liquid snippets/card-collection.liquid
sed -i 's/Atelier de design e desenvolvimento de mobiliário KARV/Mobiliário de design autoral Identidade Decor/g; s/Design que nasce da sua identidade\./Seu estilo. Sua identidade./g; s/sizes: '\''100vw'\''/sizes: '\''(min-width: 750px) 50vw, 100vw'\''/g' sections/karv-atelier-hero.liquid
sed -i 's/Conheça as peças autorais da KARV e escolha a que traduz o seu estilo\./Escolha a peça que traduz o seu estilo./g' sections/karv-atelier-selection.liquid
sed -i 's/Poltrona KARV personalizada/Poltrona personalizada/g; s/A KARV transforma/A Identidade Decor transforma/g; s/Converse com a KARV/Converse conosco/g' sections/karv-atelier-process.liquid
awk '
BEGIN { emit=0 }
/^\.atelier-hero__panel h1 \{/ { emit=1 }
emit { print }
' assets/karv-atelier.css > /tmp/id-atelier-tail.css
cat > /tmp/id-atelier-head.css <<'CSS'
.atelier-hero {
  position: relative;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  align-items: center;
  gap: clamp(2.4rem, 4vw, 6rem);
  padding: clamp(3rem, 5vw, 7rem) max(2rem, calc((100vw - 130rem) / 2));
  color: rgb(var(--color-foreground));
  background-color: rgb(var(--color-background));
}
.atelier-hero__image {
  grid-column: 2;
  grid-row: 1;
  width: 100%;
  height: clamp(420px, 45vw, 660px);
  background: rgba(var(--color-foreground), .045);
  overflow: hidden;
}
.atelier-hero__image img { display: block; width: 100%; height: 100%; object-fit: contain; object-position: center; }
.atelier-hero__rail { grid-column: 1; grid-row: 1; position: static; width: 100%; padding: 0; }
.atelier-hero__panel { width: 100%; max-width: 58rem; padding: 2rem 0; color: rgb(var(--color-foreground)); background: rgb(var(--color-background)); }
CSS
cat /tmp/id-atelier-head.css /tmp/id-atelier-tail.css > /tmp/id-atelier.css
sed -i 's/aspect-ratio: 4 \/ 5;/aspect-ratio: 2 \/ 3;/' /tmp/id-atelier.css
sed -i 's/\.atelier-hero__image { height: auto; aspect-ratio: 4 \/ 3; }/.atelier-hero { grid-template-columns: minmax(0, 1fr); gap: 0; padding: 1.6rem 2rem 0; }\n  .atelier-hero__image { grid-column: 1; grid-row: 1; height: auto; aspect-ratio: 2 \/ 3; }/' /tmp/id-atelier.css
sed -i 's/\.atelier-hero__rail { position: static; padding: 0; }/.atelier-hero__rail { position: static; grid-column: 1; grid-row: 2; padding: 0; }/' /tmp/id-atelier.css
sed -i 's/padding: 2.8rem 2rem 3.4rem/padding: 2.8rem 0 3.4rem/' /tmp/id-atelier.css
cp /tmp/id-atelier.css assets/karv-atelier.css
echo 'VALIDATION'
jq -e '.current.brand_headline=="Identidade Decor" and .current.color_schemes["scheme-1"].settings.background=="#FFFFFF"' config/settings_data.json
jq -e '.sections["karv_atelier_hero"].settings.heading=="Seu estilo. Sua identidade."' templates/index.json
grep -n 'settings.brand_headline | default: shop.name' sections/header.liquid
grep -n 'assign ratio = 0.6666667' snippets/card-product.liquid snippets/card-collection.liquid
grep -n 'aspect-ratio: 2 / 3' assets/karv-atelier.css
