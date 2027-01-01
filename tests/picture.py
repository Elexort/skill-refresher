"""Makes the moving picture of the interactive mode for README, .github/interactive-mode.svg, from what the real program shows:

    python tests/picture.py

The made-up home is that of demo.py, with the updates of one skill enabled. A scenario of test.py, the_picture, says when it has to be made
anew. If the dialogue no longer goes as the story does, it says so and leaves the picture as it was: then look at STORY.
"""
import html, pathlib, re, sys
sys.dont_write_bytecode = True
import demo, terminal, test as t

PICTURE = t.HERE / '.github' / 'interactive-mode.svg'
ENABLED_BEFORE = 'https://github.com/anthropics/skills/tree/main/skills/frontend-design'
# One entry for each question: what is typed, how long the question stands before that, and how long the answer stays, in seconds.
STORY = (('4', 3.0, .6),       # the list of skills: pdf
         ('1 2', 3.6, .7),     # into which other programs
         ('2', 2.7, .6))       # how many days a version waits
END = 6.4                      # the last screen: the result, and the list with ENABLED
COMMAND = t.NAME
COLUMNS = 72                   # of the window: README is some 830 pixels wide, and the text is to be read on a phone too

SIZE, CELL, LINE = 16, 9.6, 22          # the font, the width of a column, the height of a line
PAD, BAR = 20, 34                       # around the text; the title bar
TEXT, DIM, GREEN, BACK, TITLE, EDGE, DOT = '#e6edf3', '#9da7b3', '#3fb950', '#161b22', '#21262d', '#3d444d', '#57606a'
FONT = 'ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace'


def fail(why, screens=()):
    sys.exit('\n~~~~~~~~\n'.join([f'The picture is left as it was: {why}.', *screens]))


def play(term):
    """The dialogue of the installed program, in a new made-up home."""
    h = t.Home()
    demo.skills(h, False, False)
    h.do('enable', ENABLED_BEFORE)
    if h.code:
        fail(f'enable ended with {h.code}', [h.out])
    return terminal.play(h.cmd(), [answer for answer, _, _ in STORY], {**h.env(), 'TERM': term}, h.dir, COLUMNS)


def shown():
    """The screens of the story, as lists of lines, and what the program has painted green."""
    r = play('xterm')
    screens = [s.rstrip('\n').split('\n') for s in r.screens[:len(STORY) + 1]]   # what follows is the screen after leaving
    text = ['\n'.join(s) for s in screens]
    if r.code or r.wrong or len(r.screens) != len(STORY) + 2 or any(s[-1] != '>' for s in screens):
        fail(f'the dialogue did not go as the story does (it ended with {r.code})', r.screens)
    skill = re.search(rf'(?m)^ +{STORY[0][0]}\) (\S+)', text[0])
    if not skill or not re.search(rf'(?m)^{re.escape(skill[1])} \(.*\) ENABLED$', text[-1]):
        fail('the skill chosen at the start is not enabled at the end', text)
    # A console of Windows tells the colours only of what is left at the end; where TERM is dumb, nothing is erased.
    green = {g.strip() for g in play('dumb').green}
    if any(private in s for s in text for private in (t.WORK.name, str(pathlib.Path.home()))):
        fail('a path of this computer is on a screen', text)
    return screens, green


def coloured(line, green):
    """[(column, words, is it green)]: what stands apart by more than one blank is placed by itself."""
    start = min((len(line) - len(g) for g in green if line.strip() == g or line.endswith(' ' + g)), default=len(line))   # a whole line, or its end
    return [(at + m.start(), m[0], colour) for at, part, colour in ((0, line[:start], False), (start, line[start:], True))
            for m in re.finditer(r'\S+(?: \S+)*', part)]


def picture(screens, green):
    lines = 1 + max(map(len, screens))   # the command stays above them all
    width, height = round(COLUMNS * CELL) + 2 * PAD, BAR + lines * LINE + 2 * PAD
    x = lambda column: f'{PAD + column * CELL:g}'
    y = lambda row: BAR + PAD + row * LINE + SIZE

    def words(column, row, s, colour=None, extra=''):
        fill = f' fill="{colour}"' if colour else ''
        length = f' textLength="{len(s) * CELL:g}" lengthAdjust="spacingAndGlyphs"' if len(s) > 1 else ''
        return f'<text x="{x(column)}" y="{y(row)}"{length}{fill}{extra}>{html.escape(s, quote=False)}</text>'

    def cursor(column, row, extra=''):
        return f'<rect x="{x(column)}" y="{y(row) - SIZE + 1}" width="{CELL:g}" height="{SIZE + 3}" fill="{DIM}"{extra}/>'

    # When what is seen: the command is typed, then each screen in turn.
    typed = [.5 + .07 * i for i in range(len(COMMAND))]
    at = typed[-1] + .4   # Enter
    times = []            # of each screen: from, the keys, to
    for i, screen in enumerate(screens):
        answer, wait, stay = STORY[i] if i < len(STORY) else ('', END, 0)
        keys = [at + wait + .25 * k for k in range(len(answer))]
        to = (keys[-1] if keys else at + wait) + stay
        times.append((at, keys, to))
        at = to
    total, enter = round(at, 2), times[0][0]

    spans = {}

    def when(start, end=total, seen=False):
        """The attributes of what is seen from start to end; seen: also where nothing moves."""
        name = spans.setdefault((round(start, 2), round(end, 2)), len(spans))
        return f' class="a{name}"' + ('' if seen else ' visibility="hidden"')

    body = [words(0, 0, '$', DIM)]
    body += [words(2 + i, 0, c, extra=when(k, seen=True)) for i, (c, k) in enumerate(zip(COMMAND, typed))]
    body += [cursor(2 + i, 0, when(a, b)) for i, (a, b) in enumerate(zip([0, *typed], [*typed, enter]))]
    for i, (screen, (start, keys, end)) in enumerate(zip(screens, times)):
        last = i == len(screens) - 1   # the most telling one: it is what is seen where nothing moves
        inner = [words(column, row, s, GREEN if colour else None) for row, line in enumerate(screen, 1) for column, s, colour in coloured(line, green)]
        body.append(f'<g{when(start, end, last)}>' + ''.join(inner) + '</g>')
        answer = STORY[i][0] if keys else ''
        body += [words(2 + k, len(screen), c, extra=when(key, end)) for k, (c, key) in enumerate(zip(answer, keys)) if c != ' ']
        for k, (a, b) in enumerate(zip([start, *keys], [*keys, end])):
            body.append(cursor(2 + k, len(screen), when(a, b, last)))

    percent = lambda s: f'{100 * s / total:.2f}'.rstrip('0').rstrip('.') + '%'
    css = []
    for (start, end), n in spans.items():
        frames = ['0%{visibility:hidden}'] if start else []
        frames.append(f'{percent(start)}{{visibility:visible}}')
        frames.append('100%{visibility:visible}' if end == total else f'{percent(end)},100%{{visibility:hidden}}')
        css.append(f'.a{n}{{animation:k{n} {total:g}s step-end infinite}}@keyframes k{n}{{{"".join(frames)}}}')

    bar = f'<path d="M1 {BAR}V10a9 9 0 0 1 9-9H{width - 10}a9 9 0 0 1 9 9V{BAR}Z" fill="{TITLE}"/>'
    dots = ''.join(f'<circle cx="{PAD + 6 + 20 * i}" cy="{BAR / 2 + .5:g}" r="6" fill="{DOT}"/>' for i in range(3))
    name = f'<text x="{width / 2:g}" y="{BAR / 2 + 6:g}" text-anchor="middle" font-size="14" fill="{DIM}">Terminal</text>'
    return '\n'.join([
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}" role="img" aria-labelledby="title desc">',
        '<title id="title">The interactive mode of skill-refresher</title>',
        '<desc id="desc">In a terminal, skill-refresher lists the installed skills. One types numbers to choose a skill, the programs to install it into and '
        'how many days a new version should wait. The skill is then shown as ENABLED: it is updated automatically.</desc>',
        '<style>@media (prefers-reduced-motion:no-preference){' + ''.join(css) + '}</style>',
        f'<rect x=".5" y=".5" width="{width - 1}" height="{height - 1}" rx="10" fill="{BACK}" stroke="{EDGE}"/>',
        bar + dots,
        f"<g font-family='{FONT}' font-size=\"{SIZE}\" fill=\"{TEXT}\">",
        name,
        *body,
        '</g>',
        '</svg>', '']), total


def is_true():
    """Does the picture show what the program says now? The number of the version may be another one: that is no reason to make it anew."""
    there = PICTURE.read_text(encoding='utf-8')
    number = re.search(rf'{t.NAME} (\d+\.\d+\.\d+)<', there)[1]
    screens, green = shown()
    return picture([[line.replace(t.VERSION, number) for line in s] for s in screens], green)[0] == there


def main():
    try:
        screens, green = shown()
        seen = [line for screen in screens for line in screen]
        lost = [g for g in green if not any(colour and s == g for line in seen for _, s, colour in coloured(line, green))]
        lost += [line for line in seen if 'ENABLED' in line and not any(colour and 'ENABLED' in s for _, s, colour in coloured(line, green))]
        if lost or not green:
            fail('what is painted green cannot be told on the screens', [repr(lost or green)])
        svg, seconds = picture(screens, green)
        PICTURE.parent.mkdir(exist_ok=True)
        PICTURE.write_text(svg, encoding='utf-8', newline='\n')
        print(f'{PICTURE.relative_to(t.HERE).as_posix()}: {seconds:g} s, {len(svg.encode())} bytes')
    finally:
        t.clean()


if __name__ == '__main__':
    main()
