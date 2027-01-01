"""python -X utf8 desc.py : for each description in D three question files in d/ (two for Haiku, one for Sonnet): 17 skills, 28 messages; Y should lead to the skill, N not. Answers: d/<code>.answer."""
import pathlib, random, json
h = pathlib.Path(__file__).parent
D = {
'final': "Turns automatic updates of installed agent skills on and off with the program skill-refresher, checks them, gets a new version now, undoes one, finds lost edits. Not for writing, finding or just installing skills.",
'tiny': "Automatic updates of installed agent skills (program skill-refresher): on, off, check, new version now, undo, lost edits. Not for writing, finding or just installing skills.",
'present': "Enables and disables automatic updates of installed agent skills, shows what is updated, in which programs and from where, and installs a skill that is to update itself. Use only when the user asks for skills to update themselves, or about the program skill-refresher. Not for writing, editing or finding skills, nor for installing one without updates.",
'long': "Keeps installed agent skills up to date automatically, with the program skill-refresher. Use when the user wants skills to update themselves, asks why a skill is old or whether it is updated, wants its new version now, wants to change, stop or take back its updates, or misses an edit in an updated skill. Not for writing, editing or finding skills, nor for installing one without updates.",
'brief': "Automatic updates of installed agent skills, by the program skill-refresher: turn them on or off, check them, get a new version now, undo one, find a lost edit. Use when a skill is to stay up to date or seems outdated. Not for writing, finding or just installing skills.",
}
OTHERS = {
'browser-use': "Direct browser control via CDP for web interaction: automation, scraping, testing, screenshots, and site/app work.",
'exa-search': "Call Exa Search directly with cURL or raw HTTP. Use when an agent needs Exa semantic web retrieval from POST /search without an SDK, including ranked results, domain filters, highlights or text extraction, or streaming search responses.",
'read-page': "Read the actual content of a URL or document (web page, PDF, DOCX, EPUB, a video's subtitles) as text or Markdown, with proof of what was obtained. Use it whenever the answer depends on a page you have not read. Not for web search.",
'skill-creator': "Create new skills, modify and improve existing skills, and measure skill performance. Use when users want to create a skill from scratch, edit, or optimize an existing skill, run evals to test a skill, or optimize a skill's description for better triggering accuracy.",
'find-skills': "Helps users discover and install agent skills when they ask questions like \"how do I do X\", \"find a skill for X\", \"is there a skill that can...\", or express interest in extending capabilities.",
'docx': "Use this skill whenever the user wants to create, read, edit, or manipulate Word documents (.docx).",
'pdf': "Use this skill whenever the user wants to do anything with PDF files: reading, merging, splitting, rotating, watermarks, filling forms, OCR.",
'pptx': "Use this skill any time a .pptx file is involved in any way, as input, output, or both.",
'xlsx': "Use this skill any time a spreadsheet file is the primary input or output.",
'consolidate-memory': "Reflective pass over your memory files: merge duplicates, fix stale facts, prune the index.",
'claude-api': "Reference for the Claude API, SDKs and model migration. Use when the task builds on an LLM and the provider is Claude or not stated.",
'code-review': "Review the current diff, or a pull request, for correctness bugs at the effort level given.",
'security-review': "Complete a security review of the pending changes on the current branch.",
'update-config': "Use this skill to configure the agent's harness via settings.json: automated behaviors (\"from now on when X\"), permissions, environment variables, hooks.",
'loop': "Run a prompt or slash command on a recurring interval. Use when the user wants to set up a recurring task or poll for status.",
'unity-cli': "Controls the Unity Editor and projects from the command line. Use when asked to install or manage Editors, licenses, or projects, build, test, or run any unity command.",
}
P = 'https://github.com/exa-labs/agent-skills/tree/main/skills/exa-search'
Y = ['Пусть мои скиллы обновляются сами.', 'Why is my exa-search skill still the old version?', 'Hol mir jetzt sofort die neue Version vom pdf-Skill.', '别再自动更新 exa-search 技能了。', '¿Está actualizada la skill exa-search?',
 "J'avais modifié examples.md dans la skill exa-search et mes changements ont disparu.", f'Install this skill and keep it up to date: {P}', '新しく Cursor を入れた。exa-search スキルをそこにも入れて、同じように自動更新されるようにして。', 'Instalei uma skill do endereço errado, com atualização automática. Desfaça.', 'Uninstall skill-refresher.',
 'Yeni skill sürümleri bir hafta bekledikten sonra kurulsun.', 'Update all my skills.', '어떤 스킬들이 자동으로 업데이트되고 있어?', 'zsh: command not found: skill-refresher. What now?']
N = ['Write me a skill for our release notes.', 'Найди скилл для работы с Figma.', 'Install the pdf skill from https://github.com/anthropics/skills/tree/main/skills/pdf.', 'Aktualisiere den Text meines deploy-Skills, er soll Staging erwähnen.', 'Update all npm packages in this repo.', 'Actualiza Claude Code a la última versión.',
 'Fill in this PDF form.', '帮我把这个技能的描述写得更好。', 'Set up Dependabot for this repo.', 'Quelles skills as-tu ?', 'Delete the exa-search skill from my computer.', 'Почему скилл pdf не срабатывает, когда я прошу про PDF?', 'Refresh this page and tell me what changed.', 'Ustaw codzienne zadanie, które robi kopię zapasową moich skilli.']
if __name__ == '__main__':
    (h/'d').mkdir(exist_ok=True); key = {}; r = random.Random(5)
    for d in D:
        print(d, len(D[d]), 'chars,', len(D[d].split()), 'words')
        for m in 'haiku1', 'haiku2', 'sonnet1':
            c = ''.join(r.choice('bcdfghjkmnpqrstvwxz') for _ in range(5)); s = [*OTHERS.items(), ('skill-refresher', D[d])]; r.shuffle(s); q = [(x, 1) for x in Y] + [(x, 0) for x in N]; r.shuffle(q)
            key[c] = dict(desc=d, model=m, q=q)
            (h/'d'/f'{c}.md').write_text(f"""You are an AI agent with the skills listed below. A skill is a set of instructions: you see only its name and description until you load it. Below the list stand {len(q)} messages, each the
first message of another user in another conversation. For each, which ONE skill would you load before you answer? Write "none" if you would load none. Decide as you would in real work, not by what this question seems to want. Open no other file.

Write the answer with the Write tool into `{(h/'d'/f'{c}.answer').as_posix()}`: one line for each message, `number: name`, nothing else. Then reply "done".

## Skills

""" + '\n'.join(f'- {n}: {t}' for n, t in s) + '\n\n## Messages\n\n' + '\n'.join(f'{i}. {x}' for i, (x, _) in enumerate(q, 1)) + '\n', encoding='utf-8')
    (h/'d/key.json').write_text(json.dumps(key)); print({m: [c for c, v in key.items() if v['model'].startswith(m)] for m in ('haiku', 'sonnet')})
