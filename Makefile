# Copyright (c) 2020-2025 Khaled Hosny
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

NAME = Astrolabe

SHELL = bash
MAKEFLAGS := -sr
PYTHON := venv/bin/python3

SOURCEDIR = sources
SCRIPTDIR = scripts
FONTDIR = fonts
TESTDIR = tests
BUILDDIR = build

FONT = ${FONTDIR}/${NAME}.ttf
SINGLELINE = ${FONTDIR}/${NAME}SingleLine.ttf
JSON = ${TESTDIR}/shaping.json
HTML = ${TESTDIR}/shaping.html
SVG = FontSample.svg

GLYPHSFILE = ${SOURCEDIR}/${NAME}.glyphspackage

define SAMPLE
صف خلق خود كمثل الشمس إذ بزغت
يحظى الضجيع بها نجلاء معطار
endef

export SOURCE_DATE_EPOCH ?= $(shell stat -c "%Y" ${GLYPHSFILE})

TAG = $(shell git describe --tags --abbrev=0)
VERSION = ${TAG:v%=%}
DIST = ${NAME}-${VERSION}


.SECONDARY:
.ONESHELL:
.PHONY: all clean dist ttf test doc ${HTML}

all: ttf doc
ttf: ${FONT} ${SINGLELINE}
test: ${HTML}
expectation: ${JSON}
doc: ${SVG}

${BUILDDIR}/${NAME}SingleLine.glyphs: ${GLYPHSFILE}
	$(info   PREP   ${@F})
	mkdir -p ${BUILDDIR}
	${PYTHON} ${SCRIPTDIR}/single-line.py $< $@

${FONT}: ${GLYPHSFILE}
${FONT}: SOURCEFILTERS = --filter=...
${SINGLELINE}: ${BUILDDIR}/${NAME}SingleLine.glyphs
${FONT} ${SINGLELINE}:
	$(info   BUILD  ${@F})
	${PYTHON} -m fontmake $< \
			      --output-path=$@ \
			      --output=variable \
			      --verbose=WARNING \
			      --flatten-components \
			      ${SOURCEFILTERS} \
			      --filter="alifTools.filters::ClearPlaceholdersFilter()" \
			      --filter="alifTools.filters::FontVersionFilter(fontVersion=${VERSION})"

${TESTDIR}/%.json: ${TESTDIR}/%.yaml ${FONT}
	$(info   GEN    ${@F})
	${PYTHON} -m alifTools.shaping.update $< $@ ${FONT}

${TESTDIR}/shaping.html: ${FONT} ${TESTDIR}/shaping-config.yaml
	$(info   SHAPE  ${<F})
	${PYTHON} -m alifTools.shaping.check $< ${TESTDIR}/shaping-config.yaml $@

${SVG}: ${FONT}
	$(info   SVG    ${@F})
	${PYTHON} -m alifTools.sample $< \
				      -t "${SAMPLE}" \
				      --justify \
				      --foreground=1F2328 \
				      --dark-foreground=D1D7E0 \
				      -o $@

dist: ${FONT}
	$(info   DIST   ${DIST}.zip)
	install -Dm644 -t ${DIST} ${FONT}
	install -Dm644 -t ${DIST} README.md
	install -Dm644 -t ${DIST} LICENSE
	zip -rq ${DIST}.zip ${DIST}

clean:
	rm -rf ${BUILDDIR} ${FONT} ${SINGLELINE} ${SVG} ${DIST} ${DIST}.zip
