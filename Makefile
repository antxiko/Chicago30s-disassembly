# Chicago 30's (Topo Soft, 1988, MSX, cinta) - desensamblado
#
# Una cinta de una carga: la presentacion, el cargador, la pantalla, los graficos y el programa en tres bloques.
# Cada listado va en las direcciones donde se ejecuta.
#
# El orden: sacar los bloques -> trazar, juntar las notas y generar los listados -> reensamblar, volver a montar la cinta y comprobar
# que sale byte a byte -> lo que el reensamblado NO cubre.
# La cinta no se distribuye: hace falta en la raiz chicago.tsx.

SHA = 0c3cfc5f6218102f940638d5800ad9373b6e31771b5f92b55c7be18b6a71e9a0
CINTA = chicago.tsx
SRC  = src
W    = work
WORK = work
PY  ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
SALIDA ?= work/web
export MSX_BIOS W

MODS = topo cargador lectura cargador2 prueba ranuras portada graficos juego
ANOTADOS = $(filter-out topo,$(MODS))
ORG_topo = 0x9470
TAM_topo = 0x109E
TIT_topo = CHICAGO 30'S - MSX (Topo Soft) - la presentacion de Topo Soft
ORG_cargador = 0xC738
TAM_cargador = 0x001A
TIT_cargador = CHICAGO 30'S - MSX (Topo Soft) - el cargador
ORG_lectura = 0x2710
TAM_lectura = 0x0102
TIT_lectura = CHICAGO 30'S - MSX (Topo Soft) - el cargador, lo que lee la cinta
ORG_cargador2 = 0xC854
TAM_cargador2 = 0x0046
TIT_cargador2 = CHICAGO 30'S - MSX (Topo Soft) - el cargador, las ranuras de la memoria
ORG_prueba = 0xC350
TAM_prueba = 0x0082
TIT_prueba = CHICAGO 30'S - MSX (Topo Soft) - el cargador, la busqueda de RAM
ORG_ranuras = 0xAFC8
TAM_ranuras = 0x007B
TIT_ranuras = CHICAGO 30'S - MSX (Topo Soft) - el cargador, el cambio de ranura
ORG_portada = 0x87F0
TAM_portada = 0x1B98
TIT_portada = CHICAGO 30'S - MSX (Topo Soft) - la pantalla de carga
ORG_graficos = 0x5C5F
TAM_graficos = 0x23A1
TIT_graficos = CHICAGO 30'S - MSX (Topo Soft) - el teatro y el mapa
ORG_juego = 0x8000
TAM_juego = 0x7900
TIT_juego = CHICAGO 30'S - MSX (Topo Soft) - el programa

.PHONY: all cinta trace listado verify sanity densidad test test_juego imagenes gif sonidos

all: listado verify sanity

$(CINTA):
	@echo " Falta $@, y este repositorio NO la distribuye. Es Chicago 30's (Topo Soft, 1988) para MSX, la cinta entera (.tsx)."
	@echo "     sha256: $(SHA)"
	@false

cinta: $(W)/.cinta
$(W)/.cinta: $(CINTA) tools/monta_cinta.py tools/tsx_parse.py
	@echo "$(SHA)  $(CINTA)" | shasum -a 256 -c -
	@mkdir -p $(W)/cinta
	@$(PY) tools/tsx_parse.py $(CINTA) $(W)/cinta > $(W)/cinta/bloques.txt
	@$(PY) tools/monta_cinta.py prepara
	@touch $@

$(W)/%.trace.json: $(W)/.cinta $(SRC)/%.entries $(SRC)/%.nocode tools/z80trace.py
	$(PY) tools/z80trace.py $(W)/$*.raw $(ORG_$*) $(SRC)/$*.entries $(W)/$* $(SRC)/$*.nocode

trace: $(MODS:%=$(W)/%.trace.json)

# Las notas de cada listado, de lo escrito a mano (src/*.mano y src/variables_*.txt).
$(W)/.notas: $(wildcard $(SRC)/*.mano) $(wildcard $(SRC)/variables_*.txt $(SRC)/valores_*.json) $(MODS:%=$(W)/%.trace.json) tools/anota.py tools/contexto.py tools/valores.py
	$(PY) tools/anota.py
	@touch $@

$(ANOTADOS:%=$(SRC)/%.notes): $(W)/.notas ;

$(SRC)/%.asm: $(W)/%.trace.json $(SRC)/%.notes tools/mkasm.py
	$(PY) tools/mkasm.py $(W)/$*.raw $(ORG_$*) $(W)/$*.trace.json $(SRC)/$*.notes tools/msx.sym $@ "$(TIT_$*)"

.PRECIOUS: $(W)/%.trace.json $(SRC)/%.notes

listado: $(MODS:%=$(SRC)/%.asm)

# La prueba que decide si el desensamblado es fiable: los listados dan los ficheros, y la cinta.
verify: listado
	@mkdir -p $(W)/monta
	@for m in $(MODS); do sh tools/verify_build.sh $(SRC)/$$m.asm $(W)/$$m.raw - sin $(W)/monta || exit 1; done
	@echo "== la cinta, montada con lo reensamblado =="
	@$(PY) tools/monta_cinta.py monta $(W)/monta

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o que un byte no este explicado.
sanity: listado
	@$(foreach m,$(MODS),echo "================ $(m)"; \
	  $(PY) tools/check_trace.py $(W)/$(m).trace.json $(SRC)/$(m).nocode && \
	  JUEGO=$(m) $(PY) tools/check_datos_como_codigo.py $(W) $(SRC) && \
	  $(PY) tools/check_entradas.py $(SRC)/$(m).entries $(SRC)/$(m).notes $(SRC)/$(m).nocode && \
	  $(PY) tools/check_notas.py $(SRC)/$(m).notes $(SRC)/$(m).asm && \
	  $(PY) tools/valida_c.py $(SRC)/$(m).asm $(SRC)/$(m).notes && \
	  JUEGO=$(m) ORG=$(ORG_$(m)) TAM=$(TAM_$(m)) $(PY) tools/presupuesto.py $(W) $(SRC) || exit 1;)

densidad:
	@for m in $(MODS); do echo "== $$m"; $(PY) tools/densidad.py $(SRC)/$$m.asm; done

test:
	@$(PY) -m unittest tests.test_listado -v

# ---------------------------------------------------------------------------
# Lo que sale de leer y ejecutar la cinta. Necesitan PIL, numpy y lameenc (PYIMG) y, menos las imagenes, la BIOS de un MSX1.
# ---------------------------------------------------------------------------
test_juego:
	$(PYIMG) -m unittest tests.test_juego -v

imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)/gif

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio


JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
