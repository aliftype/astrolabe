# Copyright (c) 2026 Khaled Hosny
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


import argparse

from glyphsLib import GSFont

NAME = "Single Line"


def single_line_name(layer):
    if layer._is_master_layer:
        return NAME
    if layer._is_brace_layer():
        value = layer._brace_coordinates()[0]
        return f"{NAME} {int(value) if value == int(value) else value}"
    return None


def main():
    parser = argparse.ArgumentParser(description="Create the single-line source.")
    parser.add_argument("input", metavar="FILE", help="input Glyphs source")
    parser.add_argument("output", metavar="FILE", help="output Glyphs file")
    args = parser.parse_args()

    font = GSFont(args.input)
    font.familyName += NAME
    for glyph in font.glyphs:
        layer_map = {
            layer.name: layer
            for layer in glyph.layers
            if not layer._is_master_layer and layer.name.startswith(NAME)
        }
        for layer in glyph.layers:
            name = single_line_name(layer)
            if name in layer_map:
                layer.shapes = list(layer_map[name].shapes)
    font.save(args.output)


if __name__ == "__main__":
    main()
