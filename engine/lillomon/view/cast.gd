## Who wears which walking sheet. A map gives each npc an `actor`, a sheet shared by many; the
## people listed here have a sheet of their own (tools/generate_actors.py draws both kinds).
class_name LillomonCast
extends RefCounted

## npc id -> its own sheet in assets/actors/.
const OWN := {
	"pastor": "pastor", "pajarera": "pajarera", "corredor": "corredor", "pescador": "pescador",
	"vecina_puerto": "vecina", "jubilado_puerto": "jubilado", "corredor_puerto": "corredor",
	"funcionario": "funcionario", "viajera": "joven", "peregrino": "peregrino",
	"vecina": "senora", "jubilado": "jubilado", "suplente": "suplente", "patinadora": "patinadora",
	"vecina_estacion": "vecina", "viajero": "viajero",
	"entrenador_1": "ciclista", "celadora": "celadora", "entrenadora_2": "exploradora",
	"aprendiz_1": "aprendiz", "aprendiza_2": "aprendiza", "vet_realsitio": "veterinaria",
	"tendero_realsitio": "tendero2", "abuela_tortilla": "abuela", "corredor_chopos": "corredor",
}


## The sheet of npc `id`, whose map calls for `actor`.
static func sheet(id: String, actor: String) -> String:
	var own: String = OWN.get(id, "")
	if own != "" and ResourceLoader.exists("res://assets/actors/%s.png" % own):
		return own
	return actor
