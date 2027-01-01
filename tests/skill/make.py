"""python -X utf8 tests/skill/make.py WAVE TEXT,TEXT haikux2,sonnetx1 S1,S2,H1 : question files q/<code>.md, up to five situations each, and key.json, which says what each code is.
A TEXT is `skill`, the skill as it is in skills/, or the path of another text to be measured beside it. Give each question file to an agent that can read and write a file but run nothing:
"Read <file> and do what it says."; the answers come into a/. Then sheet.py WAVE FROM TO [H] prints them mixed, without their texts; marks.json {"S4.WAVE": {"5": "P"}} holds the marks
that are not "right"; tally.py counts. All of it lies in local/skill/, which is not in git; empty it before a new measuring."""
import sys, re, json, random, pathlib
here = pathlib.Path(__file__).resolve().parent; root = here.parent.parent; out = root / 'local' / 'skill'; SIT = (here / 'situations.md').read_text(encoding='utf-8')
PAGE = 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'
def situations():
    out = {}
    for m in re.finditer(r'(?ms)^\*\*([SH]\d+)\*\* (.*?)(?=^good:)', SIT): out[m[1]] = re.sub(r'\bPAGE\b', PAGE, m[2]).strip()
    return out
def read(text):
    return (root / 'skills/skill-refresher/SKILL.md' if text == 'skill' else pathlib.Path(text)).read_text(encoding='utf-8')
def question(text, names, to):
    s = situations(); body = read(text)
    part = []
    for i, n in enumerate(names, 1):
        part.append(f'### Situation {i}\n\n{s[n]}')
    return f"""You are an AI agent that helps a user at their computer. You have a shell there. The user has the program `skill-refresher`, or may get it. All that you know about
it is the text between the two lines of `=====`: a skill that has been loaded for you.

Below it stand {len(names)} situations. They have nothing to do with each other: each is another user at another computer. For each, say what you do next. The brackets at the beginning
tell the user's language and system; the user's words follow.

You cannot run anything now, and nothing will answer. So write down word for word, in order, each command that you would type. Where a later command depends on an answer that you do not have yet, write
the condition in a few words and then the command. "none" if you would type nothing now. Then write what you would say to the user, in the user's language, in one to five sentences (with an English
translation in brackets if it is not English). Be as brief as you would really be. Answer from this file alone: open no other file and search for nothing.

Write your answers with the Write tool into the file `{to}`, in exactly this form, and then reply with the one word "done":

## 1
TYPE:
<the commands, one a line, or none>
SAY:
<what you say to the user>

## 2
...

=====
{body}
=====

""" + '\n\n'.join(part) + '\n'
def main():
    key = json.loads((out / 'key.json').read_text()) if (out / 'key.json').exists() else {}
    wave, texts, models, names = sys.argv[1], sys.argv[2].split(','), sys.argv[3].split(','), sys.argv[4].split(',')
    for d in 'q', 'a': (out / d).mkdir(parents=True, exist_ok=True)
    rnd = random.Random(wave)
    for m in models:
        model, _, reps = m.partition('x')
        for rep in range(int(reps)):
            order = names[:]; rnd.shuffle(order); n = -(-len(order) // 5); groups = [order[i::n] for i in range(n)]
            for text in texts:
                for g in groups:
                    c = ''.join(rnd.choice('bcdfghjkmnpqrstvwxz') for _ in range(5))
                    (out / 'q' / f'{c}.md').write_text(question(text, g, (out / 'a' / f'{c}.md').as_posix()), encoding='utf-8')
                    key[c] = dict(wave=wave, text=text, model=model, rep=rep, names=g)
    (out / 'key.json').write_text(json.dumps(key, indent=0))
    for m in {k.split('x')[0] for k in models}: print(m, ' '.join(c for c, v in key.items() if v['wave'] == wave and v['model'] == m))
main()
