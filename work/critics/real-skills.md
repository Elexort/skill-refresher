# Critic: real skills (R)

## 1. In short

- 165 real skills (132 GitHub, 19 GitLab, 14 Codeberg), program 0.8.1 (`critics`), GitHub's machines against the real hosts, 1 January 2027: all on Ubuntu (`sh`), every third on Windows (`ps1`).
- From nothing: every folder that was installed (149 on Ubuntu, 52 on Windows) is exactly what git has at that commit. No question to the person. Status and the daily start were right.
- Weak are the ways in, not the copying: a `name:` with a blank, Codeberg folders, SHA-256 repositories, refusals that blame the network, and the search by name (private file: a wrong source).
- By name, an older copy (Ubuntu): 90 from the sampled repository, 21 from the same author's other one or from whom the sampled one had copied it, 2 wrong, 46 none, 1 stopped by a host's limit, 5 not testable.

## 2. Findings

**R-1 (1) A `name:` with a blank in SKILL.md is cut at the blank, and `install` puts the skill under the first word, moving away another skill of that name.**
*How*: `install <page> --all` of a skill whose SKILL.md says `name: Code Review`, by a person who has another skill `code`. *Came* (stand-in, Windows): `Code (Universal) ENABLED ... Replaced in Universal: another skill of this name or one changed by hand. Now in ...\agents-skills-Code`. `Data Analysis Helper` gives `Data`. Real: `ziri22/agency-roster` `agent-figma-specialist` (`name: Figma Specialist IA`) was installed as `Figma` on both systems, `ayeven/bdo-discord-board` `bd-discord` as `BD`: 2 of the sample. *Should*: never a name that nobody gave; nothing of another skill gives way. *Both scripts*: yes. *Where*: `inner_name` (sh), `Get-InnerName` (ps1), `name_new`/`Set-NewName`. *What to do*: read the whole line, so that `named` refuses it and the folder's name is used (two lines).

**R-2 (1) see the private file, S-R1.**

**R-3 (2) On Codeberg no folder below the first level is found at its address.**
*How*: `install` of a page `.../src/branch/main/skills/x --all`. *Came*: 8 of the 10 such Codeberg skills (the other two: R-4 and the case below) said `There is no folder skills/querying-clippy-lints at Codeberg: brightmeows/rust-meta-skills now. The skill querying-clippy-lints is in folder skills/querying-clippy-lints.` The right folder was installed, found by name. Where that way does not work (`hollorol/psc`, `demo/greeter/.psc`: a young folder not named like the skill) the install is refused: `there is no folder demo/greeter/.psc at Codeberg`. The folder is there. Daily updates still came in a stand-in with this behaviour, by looking through the whole repository. *Why*: Codeberg answers 404 to `git/trees/HEAD:skills/x` and 200 to `git/trees/HEAD:skills%2Fx` (asked directly, 4 repositories). `tests/hosts.py` accepts the slash. *Both scripts*: yes. *Where*: `list` (sh), `Get-List` (ps1), the Codeberg branch. *What to do*: `%2F` there, and the stand-in refuses the literal slash (a few lines).

**R-4 (2) A skill in a SHA-256 repository can be neither installed nor enabled, and the answer blames the network.**
*How*: `install` or `enable <page>`: `hrushi2501/ledger-lens`, `MASAKIOKUDA-eng/Anniversary-medal-maker` (GitHub), `johnytower/agentic-workflow` (Codeberg): 3 of the sample. *Came*: `GitHub did not answer, or there is no network. Nothing was changed.` (Codeberg likewise), within seconds. The host answered 200 with an empty body, because the question does not name the object format; and `refs` wants 40 hex digits. *Should*: "all that was asked for but has not, with the reason". *Both scripts*: yes, both run. *Where*: `refs` (sh), `Get-Refs` (ps1), every `{40}`. *What to do*: at least say what it is (small); to support them, both hash lengths everywhere (medium).

**R-5 (2) One of the best known skills cannot be enabled by name, because GitLab refuses the checking of a mirror.**
*How*: a copy weeks old of `vercel-labs/agent-browser` (first in the catalogue and in GitHub's search), `enable agent-browser`. *Came*: `GitLab did not answer, or there is no network. Nothing was changed.` on three machines of three; no source shown, no command with an address. The program asked GitLab for `SKILL.md` commit by commit of a mirror there, and 19 of these got 429. Another try asks the same again. *Should* (README, "Where a skill is from"): "nothing is chosen for you: the program shows whom it has found". `docs/choice.md` leaves out GitLab's finds if it refuses the *quick* question, "for it refuses whole networks for hours"; the same refusal one step later stops everything. *Both scripts*: yes. *Where*: `versions`, `in_the_way`, `unknown`. Not tried from a home address. *What to do*: when a silent one keeps the choice, show the proved ones with their commands and say who refused (small); ask GitLab less (medium).

**R-6 (2) A host's 429 to one of several questions asked at once is told as "did not answer, or there is no network".**
*How*: as R-5; also `enable git` (`Coatkyoobliterate`'s skill, 30 GitLab finds), and `install https://gitlab.com/LucioLiu/relic` (58 files) on both systems. *Came*: the words above, where a single refused question says `GitLab asks to wait ... try again in an hour`. For R-5 the 429s are in the trace; for the install, a repeat on another machine got 429 right after the 56 file downloads. *Should*: true words; no "check your network" when it is "wait". *Both scripts*: yes. *Where*: `many` leaves `limit` as it was and callers clear it (`by_name`, `by_log`'s `bad`, `versions`), `Send-Many` likewise. *What to do*: one place sets it from a 429 (small).

**R-7 (2) `enable <name>` says "not found where it is from" of a skill it has found: its author has removed or renamed it.**
*How*: old copies of `LilMGenius/paperthin` `readchk` (renamed to `readback`) and `pbakaus/impeccable` `animate`, both first or second in the catalogue. *Came*: `not found where it is from. If you know it: ... enable <address of its page>`, while `enable --all` says `... had it, but has no such skill now. Your copy stays as it is.` (seen in a stand-in for one skill). *Should*: the reason. *Both scripts*: yes (real: sh; stand-in: ps1). *Where*: the `find_sources` branch of `enable <name>` dies with `unknown`, without `why_left`. *What to do*: `why_left` there too, as `enable --all` does (small).

**R-8 (2) A skill at the root of its repository is not found if the repository has another folder of the skill's name.**
*How*: `enable warp-typescript-sdk` with a copy 137 days old of `TeamWarp/warp-sdk-typescript` (named by GitHub's search); the repository also has `.claude/skills/warp-typescript-sdk`, another text. *Came*: `not found where it is from`, though the root's history has the very file. *Why*: of each candidate one folder is examined, the best ranked in the present tree; a folder of the skill's name goes before a root whose repository has another name. Repeated in a stand-in (ps1); without that folder it is found. *Should* (README): "Only a repository that has your very copy in its history will do": it has. *Both scripts*: yes. *Where*: `locate`/`ranked` before `proved` (sh), `Find-Skill`/`Get-Ranked` (ps1). *What to do*: if that folder's history lacks the text, try the other folders of the name and the root (small).

**R-9 (3) "not certain ... These have published this very version; look which one is the author's" with one address and no reason.**
*Came*: `PatternsDev/skills` `progressive-hydration` (a copy 261 days old) and `hollorol/psc`: one line to choose from; `enable <that address>` worked at once. *Should*: a person is told why it was not taken, and "which one" of one is no choice. *Where*: `unknown`, `Get-Unknown`. *What to do*: words of its own for one, with the reason (small).

**R-10 (3) Finding the source of one skill can download more than 100 MB.**
*Came*: `enable lark-task` (`larksuite/cli`): 112 MB on Ubuntu, measured request by request: 108 MB are four recursive file lists of `aiskillstore/marketplace`, a collection that holds a copy, and the same 34 MB list is fetched twice. The Windows machine's counter showed 286 MB. Of all `enable` on Ubuntu: median 1.6 MB, nine in ten under 15 MB. Neither script asks for compression. *Should*: a background helper costs a metered connection little. *Both scripts*: yes. *Where*: `web`, `list`; `Send-One`, `Get-List`. *What to do*: `--compressed` and `AutomaticDecompression`, and keep a list once fetched (small).

## 3. Held

- Installed folders equal git: names, contents, executable bits (17 skills), root, `skills/x`, `.claude/skills/x`, deep, several skills in a repository, very large repositories.
- A link in the skill, too many files: refused with the reason. An enabled copy of such a skill is said to wait.
- An old copy rightly enabled ends as the latest version; the person's own file stays and is named; files the author removed are gone (once one stayed and was named: `MengTo/Skills`, `demo/screenshot.jpg`).
- Where the sampled repository held a copy of another's skill, the one who had it first was taken (13 cases; for 12 checked by history).
- `status` true; the daily start silent, no counted question.
- A single question refused for the limit says so, with the time. `--all` asks the person nothing.
- Cost, median (worst): install 9 s (53), 370 KB, 3 counted GitHub questions (5); enable 7 s (94 s), 4 (18), so the README's "some 13 skills" an hour holds for the median.

## 4. Meant, and still odd

- GitHub's twin or nothing: Codeberg is not searched and GitLab's search finds only projects named like the skill. Of 33 skills drawn from GitLab and Codeberg, 21 were not found and none was enabled from the repository it was drawn from.
- A root skill whose repository links it into a plugin folder can never be installed or updated (`ali2000hos/persian-writing`: `it has a link in it (skills/persian-writing/SKILL.md)`).
- `microsoft/azure-skills` was taken from there on Ubuntu and from `microsoft/skills`, the same owner's, on Windows.

## 5. Not looked at

- Git LFS, submodules, empty files: none in the sample; a sample chosen for them would show it.
- An update that arrives on a later day from a real host: the daily start was run, but nothing new had come out. macOS (not allowed). The interactive mode. Private repositories.
- R-5 and R-6 from a home address, where GitLab may refuse less.

## Method, and what I left behind

- Draw (seed 20270101): popular 45 (front page of skills.sh, by installs, at most 2 of a repository), catalogue 45 (even over its sitemap, 1 of a repository), GitHub code search 24 and 8 under `.claude/skills`, root skills by repository search 10, GitLab project search 19, Codeberg explore pages 14. Layouts: `skills/x` 65, deeper 50, root 17, `x` 14, `.claude/skills/x` 10, removed by then or no repository 9.
- Each: a made-up home, `install <page> --all`, compared with `git ls-tree`, `status`, daily start; then in another home an older version from history (weeks or months old, else the oldest) with a file of the person's own, `enable <name>`, `status`, daily start. The scheduler was a stand-in, the program's own renewal off.
- Trial branches `try-critics-real-skills-draw`, `-draw2`, `-draw3`, `-ev`, `-run`, `-look`: deleted, with all their runs.
- Against the brief: I twice asked GitHub's API from this computer for two public repositories of the sample, by `gh` (the account's allowance, not the anonymous 60).

## The sample

`install`: exact; NOANSWER "did not answer"; nofolder (R-3); link, toomany: refused with that reason; `-` removed or no repository. `enable`: right; same author (the author's other repository); original (whom the sampled one had copied); `-` no old version to lay; limit. Two rows are in the private file (S-R1) and not here. `u` Ubuntu, `w` Windows.

```
0 popular github pbakaus/impeccable animate | u - / none: not found (named)
1 popular github microsoft/azure-skills entra-app-registration | u exact / right | w exact / same author
2 popular github nextlevelbuilder/ui-ux-pro-max-skill slides | u exact / right
4 popular github mattpocock/skills diagnosing-bugs | u exact / right | w exact / right
5 popular github microsoft/azure-skills azure-resource-visualizer | u exact / right
6 popular github obra/superpowers subagent-driven-development | u exact / right
7 popular github JuliusBrussee/caveman surgical-patch | u exact / right | w exact / right
8 popular github mattpocock/skills to-spec | u exact / right
9 popular github heygen-com/hyperframes hyperframes-registry | u exact / right
10 popular github firebase/agent-skills firebase-ai-logic-basics | u exact / right | w exact / right
11 popular github prisma/skills prisma-cli | u exact / right
12 popular github remotion-dev/skills remotion-upgrade | u exact / same author
13 popular github vercel-labs/agent-browser agent-browser | u exact / none: noanswer | w exact / none: noanswer
14 popular github prisma/skills prisma-postgres-setup | u exact / right
15 popular github Leonxlnx/taste-skill minimalist-ui | u - / -
16 popular github google/agents-cli google-agents-cli-workflow | u exact / right | w exact / right
17 popular github obra/superpowers verification-before-completion | u exact / right
18 popular github cloudflare/skills basin | u exact / right
19 popular github InsForge/insforge-skills insforge-debug | u exact / right | w exact / right
20 popular github googleworkspace/cli gws-gmail | u exact / right
21 popular github vercel-labs/agent-skills vercel-react-best-practices | u exact / right
22 popular github neondatabase/agent-skills neon | u exact / right | w exact / right
23 popular github firebase/agent-skills firebase-hosting-basics | u exact / right
24 popular github coreyhaines31/marketingskills cro | u exact / right
25 popular github higgsfield-ai/skills higgsfield-video-explainer | u exact / right | w exact / right
26 popular github emilkowalski/skills pick-ui-library | u exact / right
27 popular github Leonxlnx/taste-skill stitch-design-taste | u - / -
28 popular github neondatabase/agent-skills neon-postgres | u exact / right | w exact / right
29 popular github supabase/agent-skills supabase | u exact / right
30 popular github JuliusBrussee/caveman caveman-discover | u exact / right
31 popular github google/agents-cli google-agents-cli-scaffold | u exact / right | w exact / right
32 popular github vercel-labs/skills find-skills | u exact / right
33 popular github typesafe-ai/skills typesafe-ai | u exact / right
34 popular github anthropics/skills slack-gif-creator | u exact / right | w exact / right
35 popular github coreyhaines31/marketingskills marketing-psychology | u exact / right
36 popular github larksuite/cli lark-shared | u exact / right
37 popular github cloudflare/skills cf-cli | u exact / right | w exact / right
39 popular github addyosmani/agent-skills interview-me | u exact / right
40 popular github larksuite/cli lark-task | u exact / right | w exact / right
41 popular github convex/agent-skills convex-domains | u exact / right
42 popular github convex/agent-skills convex-cost | u exact / right
43 popular github remotion-dev/skills remotion-render | u exact / right | w exact / right
44 popular github microsoft/playwright-cli playwright-cli | u exact / right
45 catalogue github ognjengt/founder-skills sop-creator | u exact / right
46 catalogue github nexu-io/open-design od-next-media-inputs | u exact / right | w exact / right
47 catalogue github modelcontextprotocol/ext-apps create-mcp-app | u exact / right
48 catalogue github Cap-go/capgo-skills capgo-release-management | u exact / right
49 catalogue github AbubakrChan/product-launch-motion product-launch-motion | u exact / right | w exact / right
50 catalogue github Arize-ai/arize-skills arize-span-routing | u exact / right
51 catalogue github trailofbits/skills libfuzzer | u exact / right
52 catalogue github aws/agent-toolkit-for-aws rds-oss | u exact / right | w exact / right
53 catalogue github social-media-skills/skills scheduling-and-queue | u exact / right
54 catalogue github RevenueCat/ai-toolkit rc-price-changes | u exact / right
55 catalogue github affaan-m/ECC scholar-evaluation | u - / - | w - / -
56 catalogue github claude-office-skills/skills dev-slides | u exact / right
57 catalogue github anthropics/knowledge-work-plugins validate-data | u exact / right
58 catalogue github tirth8205/code-review-graph review-delta | u exact / right | w exact / right
59 catalogue github MengTo/Skills landing-page | u exact / right
60 catalogue github cursor/plugins typescript-best-practices | u exact / right
61 catalogue github agentmail-to/agentmail-skills email-for-ai-agents | u exact / right | w exact / right
62 catalogue github mohitmishra786/low-level-dev-skills memory-model | u exact / right
63 catalogue github PatternsDev/skills progressive-hydration | u exact / none: one shown
64 catalogue github JoelLewis/finance_skills currencies-and-fx | u exact / right | w exact / right
65 catalogue github Coatkyoobliterate/github-actions-cicd-kit git | u exact / none: noanswer
66 catalogue github inference-sh/skills video-enhancement | u exact / right
67 catalogue github tradermonty/claude-trading-skills earnings-calendar | u exact / right | w exact / right
68 catalogue github open-gsd/gsd-core gsd-ns-context | u exact / right
69 catalogue github NomaDamas/k-skill ev-charger-nearby | u exact / right
70 catalogue github amd/skills magpie-kernel-evaluator | u exact / right | w exact / right
71 catalogue github aaron-he-zhu/aaron-marketing-skills social-measurement-loop | u exact / right
72 catalogue github typhoonwarlordstore/appsec-owasp-hardening appsec-owasp-hardening | u - / -
73 catalogue github agentspace-so/skills agentspace | u exact / right | w exact / right
74 catalogue github zubair-trabzada/geo-seo-claude geo-prospect | u exact / right
75 catalogue github davila7/claude-code-templates video-downloader | u exact / original
76 catalogue github github/awesome-copilot rust-mcp-server-generator | u exact / right | w exact / right
77 catalogue github LilMGenius/paperthin readchk | u - / none: not found (named)
78 catalogue github sickn33/agentic-awesome-skills github-workflow-automation | u exact / right
79 catalogue github kostja94/marketing-skills ai-traffic-tracking | u exact / right | w exact / right
80 catalogue github openclaw/openclaw weather | u exact / right
81 catalogue github jwh3times/skills what-next | u exact / right
82 catalogue github storybookjs/storybook component-docs | u exact / right | w exact / right
83 catalogue github sentdm/sent-plugin rcs-agent-onboarding | u exact / right
84 catalogue github pasky/chrome-cdp-skill chrome-cdp | u exact / right
85 catalogue github AgriciDaniel/claude-blog blog | u exact / right | w exact / right
86 catalogue github Fission-AI/OpenSpec openspec | u exact / right
87 catalogue github picomantisentrance/prisma-planetscale-nextjs prisma-planetscale-nextjs | u - / -
88 catalogue github Yuan1z0825/nature-skills nature-reader | u exact / right | w exact / right
89 catalogue github Mindrally/skills electron-development | u exact / right
90 gh-search github majiayu000/claude-skill-registry skill-system-governance | u exact / none: not found
91 gh-search github afx-team/agent-skill-npm-boilerplate your-skill-name | u exact / right | w exact / right
92 gh-search github altrupets/monorepo firebase | u exact / none: not found
93 gh-search github sakamoto-family-smile/agent_monorepo videodb | u exact / original
94 gh-search github denial-web/clawguard metadata-mismatch-skill | u exact / none: not found | w exact / none: not found
95 gh-search github jeremyepling/minecraft-workspace minecraft-model-iteration | u exact / none: not found
96 gh-search github abpaul/phxstack apple-prisma-guide-swiftdata | u exact / none: not found
97 gh-search github maoyaoweii/file-swarm file-swarm-agent | u exact / none: not found | w exact / none: not found
98 gh-search github mouadja02/skills connecting-to-data-source | u exact / none: not found
99 gh-search github devcui/useai-skills app-forms-and-validation | u exact / none: not found
100 gh-search github ziri22/agency-roster agent-figma-specialist | u exact / none: not found | w exact / none: not found
101 gh-search github keenanario/3d-generated-ai-evaluation dcf-model | u exact / original
102 gh-search github KingJing1/podcast-transcript-txt-skill podcast-transcript-txt | u exact / right
103 gh-search github ostikwhy-blip/claude-code-handoff-skill handoff | u exact / none: not found | w exact / none: not found
104 gh-search github Th3UrBanGuy/ramaot-skills code-testing-agent | u exact / none: not found
105 gh-search github TeamWarp/warp-sdk-typescript warp-typescript-sdk | u exact / none: not found (named)
106 gh-search github majiayu000/claude-skill-registry-data seo-ecommerce | u exact / original | w exact / none: not found
107 gh-search github peixl/ifq-design-skills ifq-design-skills | u exact / right
108 gh-search github jordanhubbard/literate-ai repo-man-build-system | u exact / none: not found
109 gh-search github JBE10/polymarketBot audio-transcriber | u exact / original | w exact / original
110 gh-search github hrushi2501/ledger-lens ledgerlens-agent-runtime | u NOANSWER / none: not found
111 gh-search github levalencia/agent-god-mode seo-opportunity-finder | u exact / original
112 gh-search github luokai0/ai-agent-skills-by-luo-kai bash-linux | u exact / original | w exact / original
113 gh-search github zwright8/OpenClaw-Code u05638-compliance-evidence-map | u exact / none: not found
114 gh-claude github MASAKIOKUDA-eng/Anniversary-medal-maker aidlc-environment-provisioning | u NOANSWER / none: not found
115 gh-claude github wikicommit/wikicommit wikicommit-ask | u exact / right | w exact / right
116 gh-claude github jmuziransa/farmer-360 migrate-to-factory | u exact / original
117 gh-claude github FortakenJay/chess-yolo-vision plug-in-engine | u exact / none: not found
118 gh-claude github tvh25082004/Badminton screenshot-guidelines | u exact / original | w exact / original
119 gh-claude github marconneves/bull-horizon test-scaffold | u exact / original
120 gh-claude github zimiDev/zimi-studio style-fast-cut-reel | u exact / none: not found
121 gh-claude github Walter102202/finple fintech_inversiones | u exact / none: not found | w exact / none: not found
122 gh-root github carreypro/ict-trading-model ict-trading-model | u exact / right
123 gh-root github JuneYaooo/gpt-image2-ppt-skills gpt-image2-ppt | u exact / right
124 gh-root github funboy322/avoid-ai-design avoid-ai-design | u exact / right | w exact / right
125 gh-root github sloemo01/diorama diorama | u exact / right
126 gh-root github hotcoffeeshake/tong-jincheng-skill tong-jincheng-perspective | u exact / right
127 gh-root github dannystuart/sketch-to-3d sketch-to-3d | u exact / right | w exact / right
128 gh-root github internet-court/internet-court-skill internet-court | u exact / right
129 gh-root github kubai087/kubai-icons kubai-icons | u toomany / right
130 gh-root github ali2000hos/persian-writing persian-writing | u link / right | w link / right
131 gh-root github Fenng/Tech-Doc-Style-Chinese tech-doc-style-chinese | u exact / right
132 gitlab gitlab technikatsu/ai-task-manager ai-agent-workflow-nightshift | u exact / none: not found
133 gitlab gitlab jilguerillo/agente-pobre sast-mcpsec | u exact / original | w exact / original
134 gitlab gitlab focused.hunts/claude-code dart-detective | u exact / none: not found
135 gitlab gitlab jespergravgaard/agentic-coding conductor-loop | u exact / none: not found
136 gitlab gitlab LucioLiu/relic relic-soul-chip | u NOANSWER / same author | w NOANSWER / same author
137 gitlab gitlab tamnguyenswe/llm-skills reviewing-code | u exact / none: not found
138 gitlab gitlab insom/aw-mohanadebrahim92-awesome-claude-skil acculynx-automation | u exact / original
139 gitlab gitlab jay_mccure/agent-skills glab-vent | u exact / limit | w exact / limit
140 gitlab gitlab codeinloop/ferramentas/skills-claude-code-ree hyperframes-cli | u exact / original
141 gitlab gitlab bubblehouse/skills devex | u exact / none: not found
142 gitlab gitlab scriptingbirds/minis/svelte.design ask-sonner | u exact / none: not found | w exact / none: not found
143 gitlab gitlab crossly/crossly-skills crossly-stock-fix | u exact / same author
144 gitlab gitlab xrow-public/ci-tools test | u exact / none: not found
145 gitlab gitlab gitlab-org/ai/skills gitlab-explain | u exact / none: not found | w exact / none: not found
146 gitlab gitlab phpboyscout/cicd hello | u exact / none: not found
147 gitlab gitlab pfxdev/ai-tools/pi-ext-upskill alpha | u exact / none: not found
148 gitlab gitlab Cgbarnes09/agent-skills auth0-net-ios | u exact / none: not found | w exact / none: not found
149 gitlab gitlab duncode/kakoune-skill kakoune-moe | u exact / none: not found
150 gitlab gitlab georgesonk/public/claude-skills-public journey-dashboard-uat | u exact / none: not found
151 codeberg codeberg joomla/skills snippets | u exact / none: not found | w exact / none: not found
152 codeberg codeberg AlexanderSidorenko/hwkit iterate-design | u exact / none: not found
153 codeberg codeberg hollorol/psc psc | u nofolder / none: one shown
154 codeberg codeberg r-spring/utilities decompilator | u exact / none: not found | w exact / none: not found
155 codeberg codeberg brightmeows/rust-meta-skills querying-clippy-lints | u exact / same author
156 codeberg codeberg psyb0t/docker-claudebox claudebox | u exact / same author
157 codeberg codeberg cruise-oss/cruise-cursor-plugin cruise | u exact / same author | w exact / same author
158 codeberg codeberg system666/agent-foundry cross-post-formatter | u exact / none: not found
159 codeberg codeberg joeljuca/skills elixir-engineer | u exact / same author
160 codeberg codeberg crossly/crossly-opencode crossly-handle-offers | u exact / same author | w exact / same author
161 codeberg codeberg ayeven/bdo-discord-board bd-discord | u exact / none: not found
162 codeberg codeberg johnytower/agentic-workflow git | u NOANSWER / none: not found
163 codeberg codeberg ky64/agent-skills planning | u exact / none: not found | w exact / none: not found
164 codeberg codeberg MattFor/agent-skills pod | u exact / none: not found
```

Totals without the two private rows (Ubuntu, 163): install exact 149, NOANSWER 4, link 1, toomany 1, nofolder 1, not tried 7. `enable`: right 90, same author 8, original 13, not found 42 (38 named by no search, so true, and one not checked; R-7 two; R-8 one), not certain with one address 2, "did not answer" 2 (R-5, R-6), limit 1, not testable 5.
Windows (55): install exact 52, link 1, NOANSWER 1, not tried 1. `enable`: right 32, same author 4, original 4, not found 12, "did not answer" 1, limit 1, not testable 1.
