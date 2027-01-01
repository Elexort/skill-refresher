# View: the tests (letter H) → `work/critics/tests.md`

Which faults would the tests not notice, and which behaviour is therefore held by no test?

1. **Slips put in.** Typical slips at random places of both scripts, one at a time: a condition turned round, a line left out, a wrong variable, `-lt` for `-le`, an `||` for an `&&`, a missing quote, a step in another order, a forgotten case, a text that is not true any more. Drawn at random with a seed that you write down, evenly over the functions, some 120 to 200 in the sh script and some 60 in the other; throw away those that change nothing. For each the suite: which live on? On GitHub's machines (`github.md`; your share stands in your prompt) and, a little, in WSL (one process). To save time run for each slip first the scenarios that go through that line, then the rest (`tests/paths.py --lines` shows one way to learn which lines a run goes through; `set -x` with `PS4` another); a slip that lives on in the scenarios that touch it gets the whole suite.
   For every one that lives on: what would a person have noticed of it, is it a gap worth closing, by what kind of check? Which parts of the scripts are held worst?
2. **Reading.** A check that cannot fail; a scenario that is passed over without a word (`skip`, a tool that is missing, an `if` around it), on which of the systems of `test.yml`; a check that would pass if the program did nothing at all; checks that hold a text so exactly that every change breaks them; what depends on chance or speed and fails now and then. What does each system of `test.yml` leave out?
3. What is never run at all: lines and functions that no scenario comes to, on either system.

The faults in the program itself that you come upon on the way belong in your file too.
Your mutated scripts are faulty by design: start them only in made-up homes, here and on GitHub's machines. The file is called `tests.md`; nothing of the real tests is changed.
