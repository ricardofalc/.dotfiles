#!/usr/bin/env python3
"""Generate lua/vscode_icons.lua from the VS Code Gruvbox Material Icon Theme.

Usage, from ~/.config/nvim with VS Code and the icon theme installed:

  curl -sL https://registry.npmjs.org/@mdi/svg/-/svg-7.4.47.tgz | tar xz -C /tmp
  scripts/vscode-icons.py /tmp/package > lua/vscode_icons.lua

A terminal can only show font glyphs, so every theme icon gets the Material
Design Icons glyph (Nerd Font nf-md) with the same shape when there is one,
otherwise the one with the same name, otherwise the glyph nvim-web-devicons
already uses, otherwise a plain file. The colour is always the theme's own.
"""
import glob
import json
import os
import re
import sys

HOME = os.path.expanduser('~')
THEME = sorted(glob.glob(HOME + '/.vscode/extensions/jonathanharty.gruvbox-material-icon-theme-*'))[-1]
DEVICONS = HOME + '/.local/share/nvim/site/pack/core/opt/nvim-web-devicons/lua/nvim-web-devicons/default'
LANGUAGES = (glob.glob('/Applications/Visual Studio Code.app/Contents/Resources/app/extensions/*/package.json')
             + glob.glob('/usr/share/code/resources/app/extensions/*/package.json')
             + glob.glob(HOME + '/.vscode/extensions/*/package.json'))
MDI = sys.argv[1]
NERD_FONT_LAST = 0xF1AF0  # last nf-md codepoint in Nerd Fonts 3

theme = json.load(open(THEME + '/dist/material-icons.json'))

# SVG paths are compared by their end points, which stay the same however the
# path is written (absolute or relative, curves or arcs).
TOKEN = re.compile(r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')
ARGS = dict(M=2, L=2, H=1, V=1, C=6, S=4, Q=4, T=2, A=7)


def end_points(d):
    tokens, points = TOKEN.findall(d), []
    x = y = start_x = start_y = 0.0
    i, cmd = 0, None
    while i < len(tokens):
        if tokens[i].isalpha():
            cmd, i = tokens[i], i + 1
            if cmd in 'Zz':
                x, y = start_x, start_y
                continue
        kind, rel = cmd.upper(), cmd.islower()
        if kind == 'A':
            # Arc flags may be packed without separators: "a2 2 0 011 1".
            values = []
            while len(values) < 7:
                token = tokens[i]
                if len(values) in (3, 4) and len(token) > 1 and token[1] != '.':
                    values.append(token[0])
                    tokens[i] = token[1:]
                    continue
                values.append(token)
                i += 1
            values = [float(v) for v in values]
        else:
            values = [float(v) for v in tokens[i:i + ARGS[kind]]]
            i += ARGS[kind]
        if kind == 'H':
            x = x + values[0] if rel else values[0]
        elif kind == 'V':
            y = y + values[0] if rel else values[0]
        else:
            x, y = (x + values[-2], y + values[-1]) if rel else (values[-2], values[-1])
        if kind == 'M':
            start_x, start_y = x, y
            cmd = 'l' if rel else 'L'
        points.append((x, y))
    return points


def read_svg(path):
    svg = open(path).read()
    box = re.search(r'viewBox="([^"]+)"', svg)
    min_x, min_y, width, _ = (float(v) for v in box.group(1).replace(',', ' ').split()) if box else (0, 0, 24, 24)
    colours = []
    for c in re.findall(r'(?:fill|stop-color)\s*[:=]\s*"?(#[0-9a-fA-F]{6}|#[0-9a-fA-F]{3})\b', svg):
        c = c.lower()
        colours.append('#' + ''.join(ch * 2 for ch in c[1:]) if len(c) == 4 else c)
    colours = [c for c in colours if c not in ('#000000', '#ffffff')] or colours
    colour = max(colours, key=colours.count) if colours else None
    points = None
    if 'transform' not in svg and not re.search(r'<(?!svg|path|title|desc|[/?])\w', svg):
        scale = 24.0 / width
        try:
            points = [((px - min_x) * scale, (py - min_y) * scale)
                      for d in re.findall(r'\sd="([^"]+)"', svg) for px, py in end_points(d)]
        except (ValueError, IndexError, KeyError):
            pass
    return colour, points


def bounds(points):
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    return round(min(xs)), round(min(ys)), round(max(xs)), round(max(ys))


def same_shape(a, b, tolerance=0.06):
    def covered(p, q):
        return all(any(abs(x - u) < tolerance and abs(y - v) < tolerance for u, v in q) for x, y in p)
    return covered(a, b) and covered(b, a)


mdi_by_name, mdi_by_bounds = {}, {}
for icon in json.load(open(MDI + '/meta.json')):
    codepoint = int(icon['codepoint'], 16)
    if codepoint > NERD_FONT_LAST:
        continue
    for name in [icon['name']] + icon['aliases']:
        mdi_by_name.setdefault(name, chr(codepoint))
    d = re.search(r'\sd="([^"]+)"', open(MDI + '/svg/' + icon['name'] + '.svg').read()).group(1)
    points = end_points(d)
    mdi_by_bounds.setdefault(bounds(points), []).append((points, chr(codepoint)))


def mdi_same_shape(points):
    if not points:
        return None
    x0, y0, x1, y1 = bounds(points)
    for dx0 in (-1, 0, 1):
        for dx1 in (-1, 0, 1):
            for candidate, glyph in mdi_by_bounds.get((x0 + dx0, y0, x1 + dx1, y1), []):
                if same_shape(points, candidate):
                    return glyph
    return None


def devicons(name):
    table = open(DEVICONS + '/' + name).read()
    return dict(re.findall(r'\[\s*"([^"]+)"\s*\]\s*=\s*\{\s*icon\s*=\s*"([^"]+)"', table))


devicons_ext = devicons('icons_by_file_extension.lua')
devicons_name = devicons('icons_by_filename.lua')

# VS Code picks an icon by file name, then extension, then language; the
# language of a file comes from the language extensions.
language_ext, language_name = {}, {}
for package in sorted(LANGUAGES):
    for language in json.load(open(package)).get('contributes', {}).get('languages', []):
        for ext in language.get('extensions', []):
            language_ext.setdefault(ext.lstrip('.').lower(), language['id'])
        for name in language.get('filenames', []):
            language_name.setdefault(name.lower(), language['id'])

by_ext = {e: theme['languageIds'][l] for e, l in language_ext.items() if l in theme['languageIds']}
by_ext.update({k.lower(): v for k, v in theme['fileExtensions'].items()})
by_name = {n: theme['languageIds'][l] for n, l in language_name.items() if l in theme['languageIds']}
by_name.update({k.lower(): v for k, v in theme['fileNames'].items()})

icons = {}
for icon in set(by_ext.values()) | set(by_name.values()) | {theme['file'], theme['folder'], theme['folderExpanded']}:
    colour, points = read_svg(os.path.normpath(THEME + '/dist/' + theme['iconDefinitions'][icon]['iconPath']))
    glyph = mdi_same_shape(points) or mdi_by_name.get(icon)
    if not glyph:
        glyph = next((devicons_ext[k] for k, v in sorted(by_ext.items()) if v == icon and k in devicons_ext), None)
    if not glyph:
        glyph = next((devicons_name[k] for k, v in sorted(by_name.items()) if v == icon and k in devicons_name), None)
    if colour:
        icons[icon] = (glyph or mdi_by_name['file'], colour)


def lua(value):
    return json.dumps(value, ensure_ascii=False)


def entries(mapping):
    for key in sorted(mapping):
        if mapping[key] in icons:
            glyph, colour = icons[mapping[key]]
            name = 'Vsc' + ''.join(p.capitalize() for p in re.split(r'[^0-9A-Za-z]+', mapping[key]) if p)
            yield '    [%s] = { icon = %s, color = %s, name = %s },' % (lua(key), lua(glyph), lua(colour), lua(name))


print('-- Generated by scripts/vscode-icons.py; do not edit by hand.')
print('return {')
for key, icon in (('file', theme['file']), ('folder', theme['folder']), ('folder_open', theme['folderExpanded'])):
    print('  %s = { icon = %s, color = %s },' % (key, lua(icons[icon][0]), lua(icons[icon][1])))
print('  by_extension = {')
print('\n'.join(entries(by_ext)))
print('  },')
print('  by_filename = {')
print('\n'.join(entries(by_name)))
print('  },')
print('}')
