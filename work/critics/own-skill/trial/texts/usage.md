(the output of `skill-refresher --help`)

```
skill-refresher 0.8.1 keeps the skills of AI agents up to date, in the background.

  skill-refresher                                asks what to do: for people, in a terminal
  skill-refresher enable <skill>                 enables updates of an installed skill, in all programs that have it
  skill-refresher enable --all                   the same for every installed skill
  skill-refresher install <address> <programs>   installs a skill into these programs and enables its updates
  skill-refresher install <address> --all        the same, into every program that has a folder here
  skill-refresher status                         what is updated, in which programs, from where, what waits or failed
  skill-refresher disable <skill>                disables updates of a skill; the skill stays
  skill-refresher disable --all                  the same for all skills; this program stays
  skill-refresher uninstall                      disables all updates and deletes this program

  <skill>                                        the name of its folder; with enable its address will do too
  <address>                                      the page of the skill's folder on GitHub, GitLab or Codeberg
  <programs>                                     their names, for example Universal Antigravity LM Studio;
                                                 Universal is the folder that most programs read. Without any,
                                                 install asks, or lists those that have a folder here
  --safe-days N                                  with install and enable: how many days a new version waits,
                                                 from 0 to 30; without it 2
```
