# MercadoN0ctivex · Icecrown

**World of Warcraft 3.3.5a** · Build 12340 · AddOn 3.0.0 · GPL v2

[Español](#español) · [English](#english) · [MercadoN0ctivex-Icecrown.zip](MercadoN0ctivex-Icecrown.zip)

## Español

Busca objetos por nombre en español o inglés, o por ID. El catálogo incluye 46.096 entradas. Al pasar el cursor sobre un objeto verás el precio mínimo por unidad y el coste del lote completo que ofrece ese precio.

### Instalación y primer escaneo

1. Cierra WoW y extrae [el ZIP del complemento](MercadoN0ctivex-Icecrown.zip) en `Interface\AddOns\`. Si actualizas, reemplaza la carpeta del complemento y conserva `WTF`.
2. Comprueba que exista `Interface\AddOns\MercadoN0ctivex\MercadoN0ctivex.toc` y activa el complemento en la selección de personaje.
3. Esta edición pública **no incluye precios precargados**. Abre la casa de subastas de tu facción. Si no hay un escaneo en curso, escribe `/mn scan`. Mantén la subasta abierta y evita otras búsquedas hasta ver el resumen en el chat.
4. Prueba `/mn orbe congelado`. Haz clic derecho en una fila para guardar un favorito. Puedes consultar los precios guardados fuera de la subasta.

| Comando | Función |
| --- | --- |
| `/mn` o `/n0x` | Abrir o cerrar el catálogo |
| `/mn 43102` | Buscar por ID exacto |
| `/mn paginas` | Escanear por páginas si falla la consulta rápida |
| `/mn auto` | Activar o desactivar la actualización rápida en Icecrown al abrir la subasta con datos de al menos 24 horas de antigüedad |

Los precios corresponden a ofertas de compra directa, no a ventas cerradas. Un escaneo de la subasta neutral reemplaza los datos de tu facción en ese reino. El complemento no compra, puja ni publica objetos. Consulta la [guía en español](MercadoN0ctivex/LEEME.txt) para migrar desde Mercado Norte o resolver problemas de escaneo.

## English

Search 46,096 catalog entries by English or Spanish name, or by item ID. Hover over an item to see the lowest unit price and the full cost of the stack offering that price. The interface uses Spanish labels.

### Installation and first scan

1. Close WoW and extract [the add-on ZIP](MercadoN0ctivex-Icecrown.zip) into `Interface\AddOns\`. When upgrading, replace the add-on folder and keep `WTF`.
2. Check that `Interface\AddOns\MercadoN0ctivex\MercadoN0ctivex.toc` exists. Enable the add-on at character selection.
3. This public build **ships without auction prices**. Open your faction’s auction house. If a scan is not already running, type `/mn scan`. Keep the auction house open and avoid other searches until the chat summary appears.
4. Try `/mn frozen orb`. Right-click a row to save a favorite. You can check saved prices away from the auction house.

| Command | Action |
| --- | --- |
| `/mn` or `/n0x` | Toggle the catalog |
| `/mn 43102` | Look up an exact item ID |
| `/mn paginas` | Scan page by page if the fast query fails |
| `/mn auto` | Toggle fast refresh on Icecrown when opening the auction house with data at least 24 hours old |

Prices reflect listed buyouts, not completed sales. Scanning a neutral auction house replaces your faction’s saved data for that realm. The add-on never buys, bids on or lists items.

## Créditos y licencia / Credits and license

[GNU GPL v2](MercadoN0ctivex/LICENSE.txt) · Catálogo adaptado de / Catalog adapted from [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk/tree/master/data/sql/base/db_world) (`item_template.sql`, `item_template_locale.sql`).

Proyecto independiente sin afiliación con Warmane ni Blizzard.  
Independent project unaffiliated with Warmane or Blizzard.
