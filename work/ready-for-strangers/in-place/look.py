"""What a person sees at each question: a small terminal of 34 lines, with what has scrolled out of it."""
import re, sys
sys.dont_write_bytecode = True
import terminal
ROWS = 34
class Term:
    def __init__(self, rows, cols):
        self.rows, self.cols, self.lines, self.y, self.x, self.top = rows, cols, [[]], 0, 0, 0   # y counts from the very first line; top: the first line of the window
    def down(self):
        self.y += 1
        if self.y == len(self.lines): self.lines.append([])
        self.top = max(self.top, self.y - self.rows + 1)
    def feed(self, raw):
        for m in re.finditer(r'\x1b\[(\d*)([A-Za-z])|(.)', raw, re.S):
            n, k, c = m[1], m[2], m[3]
            if k == 'A': self.y = max(self.top, self.y - int(n or 1))
            elif k == 'J': self.lines[self.y][self.x:] = []; del self.lines[self.y + 1:]
            elif k == 'K': self.lines[self.y][self.x:] = []
            elif k: pass
            elif c == '\n': self.down(); self.x = 0   # the harness has made it of a CR LF
            elif c == '\r': self.x = 0
            elif c == '\b': self.x = max(0, self.x - 1)
            else:
                if self.x == self.cols: self.down(); self.x = 0
                l = self.lines[self.y]; l += [' '] * (self.x + 1 - len(l)); l[self.x] = c; self.x += 1
    def text(self):
        t = [''.join(l).rstrip() for l in self.lines]
        return t[:self.top], t[self.top:]
seen = []
def drawn(raw):
    seen.clear(); term, at = Term(ROWS, drawn.columns), 0
    for m in re.finditer(r'(?:^|\n|\x1b\[K|\x1b\[J)> ', raw):   # each time it waits for an answer
        term.feed(raw[at:m.end()]); at = m.end(); seen.append(term.text())
    term.feed(raw[at:]); seen.append(term.text())
    return '\n'.join(sum(seen[-1], [])), []
play = terminal.play
def with_width(cmd, answers, env, cwd, columns=300):
    drawn.columns = columns
    return play(cmd, answers, env, cwd, columns)
terminal.play, terminal.drawn = with_width, drawn
def show(every=True):
    for i, (gone, there) in enumerate(seen if every else seen[-1:], 1):
        print(f'~~~~~~~~ {"after the end" if not every or i == len(seen) else f"at question {i}"}' + (f' ({len(gone)} lines have scrolled out)' if gone else '') + ' ~~~~~~~~')
        print('\n'.join('| ' + l for l in there))
