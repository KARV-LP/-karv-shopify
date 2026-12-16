#!/usr/bin/env bash
# Reproduz configuração da vitrine na exportação local descartável do Dawn
# com os ajustes da fase 1 já aplicados. Nunca executar no tema publicado.
set -euo pipefail
if [[ "${1:-}" != "--copia-dawn-local" ]]; then
  echo "Uso: bash apply-dawn-vitrine.sh --copia-dawn-local" >&2
  exit 2
fi
command -v jq >/dev/null
[[ -f templates/index.json && -f sections/featured-collection.liquid ]]
grep -Fq '"heading": "Poltronas de design autoral"' templates/index.json
grep -Fq '{%- if section.settings.show_view_all and more_in_collection -%}' sections/featured-collection.liquid
if grep -Fq 'karv_hide_empty' sections/featured-collection.liquid; then
  echo "Vitrine já configurada; interrompendo." >&2
  exit 2
fi
sed -n '1,/^ \*\//p' templates/index.json > templates/index.json.header
sed '1,/^ \*\//d' templates/index.json | jq '
  .sections.image_banner.blocks.heading.settings.heading = "Mobiliário de design autoral" |
  .sections.karv_poltronas = {
    type: "featured-collection",
    settings: {
      title:"Poltronas", heading_size:"h1", collection:"poltronas", products_to_show:6,
      columns_desktop:3, full_width:false, show_view_all:true, karv_always_view_all:true,
      karv_hide_empty:true, view_all_style:"outline", enable_desktop_slider:false,
      color_scheme:"scheme-1", image_ratio:"square",image_shape:"default",
      show_secondary_image:false,show_vendor:false,show_rating:false,quick_add:"none",
      columns_mobile:"2",swipe_on_mobile:false,padding_top:36,padding_bottom:36
    }
  } |
  .sections.karv_puffs = {
    type:"featured-collection",
    settings:{
      title:"Puffs", heading_size:"h1", collection:"puffs",products_to_show:6,
      columns_desktop:3,full_width:false,show_view_all:true,karv_always_view_all:true,
      karv_hide_empty:true,view_all_style:"outline",enable_desktop_slider:false,
      color_scheme:"scheme-1",image_ratio:"square",image_shape:"default",
      show_secondary_image:false,show_vendor:false,show_rating:false,quick_add:"none",
      columns_mobile:"2",swipe_on_mobile:false,padding_top:36,padding_bottom:36
    }
  } |
  .order = ["image_banner","karv_poltronas","karv_puffs","collection_list_BgnT6t"]
' > templates/index.json.body
cat templates/index.json.header templates/index.json.body > templates/index.json
rm templates/index.json.header templates/index.json.body
awk '
  NR==1 {
    print "{%- assign karv_visible_products = section.settings.collection.products.size | default: 0 -%}"
    print "{%- if request.design_mode or section.settings.karv_hide_empty == false or karv_visible_products > 0 -%}"
  }
  /{%- if section.settings.show_view_all and more_in_collection -%}/ {
    print "    {%- assign karv_view_all = more_in_collection -%}"
    print "    {%- if section.settings.karv_always_view_all and section.settings.collection != blank -%}"
    print "      {%- assign karv_view_all = true -%}"
    print "    {%- endif -%}"
    sub(/more_in_collection/, "karv_view_all")
  }
  /{% schema %}/ { print "{%- endif -%}" }
  /"settings": \[/ && !added {
    print
    print "    { \"type\": \"checkbox\", \"id\": \"karv_hide_empty\", \"label\": \"Ocultar coleção sem produtos visíveis\", \"default\": false },"
    print "    { \"type\": \"checkbox\", \"id\": \"karv_always_view_all\", \"label\": \"Mostrar Ver todos mesmo com poucos produtos\", \"default\": false },"
    added=1
    next
  }
  {print}
' sections/featured-collection.liquid > sections/featured-collection.liquid.tmp
mv sections/featured-collection.liquid.tmp sections/featured-collection.liquid
sed '1,/^ \*\//d' templates/index.json | jq -e '.sections.karv_poltronas.settings.collection == "poltronas" and .sections.karv_puffs.settings.collection == "puffs"' 
sed -n '/{% schema %}/,/{% endschema %}/p' sections/featured-collection.liquid | sed '1d;$d' | jq -e '.settings | map(.id) | contains(["karv_hide_empty","karv_always_view_all"])'
grep -n -E 'karv_visible_products|karv_hide_empty|karv_view_all|karv_always_view_all' sections/featured-collection.liquid
