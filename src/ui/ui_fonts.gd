class_name UiFonts
extends RefCounted
## Oyunun yazı tipleri (SIL OFL, assets/fonts/LICENSE.md):
##  TITLE  = Anton (kalın, dar başlık/logo)
##  UI     = Oswald SemiBold (butonlar, metinler; tüm temanın varsayılanı)
##  STENCIL= Black Ops One (askeri şablon vurgular)

const TITLE := preload("res://assets/fonts/Anton-Regular.ttf")
const UI := preload("res://assets/fonts/Oswald-SemiBold.ttf")
const STENCIL := preload("res://assets/fonts/BlackOpsOne-Regular.ttf")
## Simge yedeği: DejaVu Sans Bold'un ok/şekil/simge alt kümesi (Oswald vb.'de → ★ ✓ ▶ ⚙ yok -> kutu görünüyordu)
const SYMBOLS := preload("res://assets/fonts/DejaVuSymbols-Bold.ttf")


static func install_symbol_fallback() -> void:
	for f: Font in [UI, TITLE, STENCIL]:
		if not SYMBOLS in f.fallbacks:
			var fb := f.fallbacks
			fb.append(SYMBOLS)
			f.fallbacks = fb


## Harf aralıklı varyasyon (alt başlıklar, buton yazıları)
static func spaced(base: Font, glyph_spacing: int) -> FontVariation:
	var f := FontVariation.new()
	f.base_font = base
	f.spacing_glyph = glyph_spacing
	return f
