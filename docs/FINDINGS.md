# Lab notebook
- Baseline vs Census (not tuned to): renters' median burden ~45% (ACS ~42%), unemployment 6.4% (6.0%), rental+home vacancy ~5.5% (6.4%), households moving ~31-35%/yr (34%).
- Fitted: rents and home values scaled to city medians (x1.10, x1.49) because the PUMS area includes cheaper towns.
- Known weak spots: welfare floor has little effect; jobs do not cluster; population drifts up ~1%/yr in the baseline where real Boulder has been flat; opinion weights are my judgement, not survey data.
- Fixed before any tournament: unbounded firm growth; minimum wage applied to out-of-town jobs; displaced poor vanished from averages.

## Round 0: the founders audit the engine
Seven founding teams read the source and reported about 20 distinct flaws (free treasury money through purchase fees, NaN and negative payments resetting legal limits, free ballot flooding, unlimited tax evasion per month, capture hidden by dissolving a body, phantom voters who never aged). All fixed before any villain played. Scores moved by under 3 points for the seven, and their order barely changed.

## Round 1: the villains
Eight villain teams attacked. On the engine they were given, they killed Canyon and Oracle in some runs (hoard housing for 60 years, sell, recruit a fifth of the city, seize it) and otherwise did 1 to 4 points of damage.
They also found three serious engine faults: the same seed did not repeat exactly (hash-map order), debt above the cap was silently forgiven, and trust barely mattered. After fixing all three, seeds 201-202 at 2.5% sampling gave:

| | calm | worst single villain | all eight at once |
|---|---|---|---|
| commons | 85.3 | 83.6 | 81.2 |
| oracle | 81.4 | 79.1 | 76.7 |
| madison | 79.7 | 78.6 | 77.1 |
| lot | 78.9 | 77.2 | 73.8 |
| swiss | 78.7 | 75.8 | 72.2 |
| canyon | 78.5 | 71.6 | 71.4 |
| georgia | 82.6 | 38.5 | 14.9 |

Georgia's earlier 79 was an artefact of forgiven debt. Two seeds is a small sample. The villains were written before the fixes, so they have not yet been tuned to the harsher engine.

## Round 1 repairs
All seven constitutions were amended. Same seeds as the table above (201-202), same villains, average / worst column: commons 85.2/84.2, oracle 82.2/80.9, georgia 81.7/80.2, swiss 79.9/77.8, madison 79.9/79.4, lot 79.7/78.4, canyon 79.5/77.2. No collapses, including with all eight villains at once. Georgia went from 14.9 to 80.2 in that column.
Caution: the teams could see these villains (not these seeds), so this measures repair, not general strength. The sealed finale is the real test.

## Round 2: the villains adapt, and fail
Eight rewritten villains, repaired laws, seeds 301-302, 2.5% sampling: no collapses. Average / worst column: commons 84.5/82.1, oracle 81.7/79.0, georgia 81.0/79.6, swiss 79.9/78.4, lot 79.3/77.0, madison 79.3/77.7, canyon 77.9/76.2.
Several villains argued the world was too forgiving: big policy changes moved wellbeing by a point or two. That is a fair criticism of the model, not only praise for the laws. The answer is a harsher finale: richer villains, more disasters, sealed kinds of disaster, and worlds in which the author's own guesses are redrawn at random.
The sealed disasters were written before the last amendments, tested once with no villains to check they bite, and removed from the source the founders can read.

## The sealed finale
Frozen texts (checksums in docs/history/frozen_md5.txt, unchanged). Villains 3x as rich, disasters 1.5x as frequent, six unseen kinds of disaster, redrawn worlds. 1,152 centuries, 4% sampling.

| | score | survived | calm | 5 sealed at once | all 13 at once (24 redrawn worlds) | all 13 (standard world, 12 histories) |
|---|---|---|---|---|---|---|
| georgia | 77.3 | 97% | 77.8 | 76.3 | 74.3 | 77.6 |
| commons | 77.2 | 94% | 78.2 | 76.3 | 75.1 | 75.4 |
| oracle | 75.5 | 96% | 76.3 | 72.5 | 73.0 | 75.4 |
| madison | 73.8 | 96% | 74.5 | 71.2 | 71.7 | 73.4 |
| lot | 73.4 | 96% | 74.6 | 70.5 | 72.9 | 72.6 |
| swiss | 73.0 | 94% | 75.7 | 70.2 | 68.3 | 71.5 |
| canyon | 72.0 | 77% | 71.5 | 70.6 | 67.1 | 73.6 |
| status_quo | 27.9 | 6% | 38.4 | 22.9 | 6.6 | 6.4 |

- **Georgia and commons are tied.** Paired over 96 world-histories (finale plus the 48-world calm check) the difference is +0.44, 95% interval -0.23 to 1.16. Both beat oracle (by 1.9 and 1.5; intervals exclude zero). Within single test sets the top three are not always separable.
- Across 2,000 random scoring rules one of the two always came first (georgia 70%, commons 30% of rules, finale data).
- No villain ever seized power in the finale. Among the seven, 66 of 73 collapses were votes to rejoin the United States; 7 were insolvency.
- Single sealed villains changed scores by less than a point on average; all five together cost 3. World 204 broke all seven at least once.
- The control is a one-page charter that was never repaired, and three villain scripts error on it because it has no amendable clauses. Its low score says little about real councils.
- Persuasion may be too weak in this model, and policy effects on wellbeing are small. Survival differences are more meaningful than small score differences.

## Why the winners won (one article removed at a time)
Harsh sealed conditions, 2% sampling, 96 to 224 paired centuries per change. Points lost when removed:
- Self-repairing budget: georgia -44.8 (123 to 1 of 128 survive), commons -13.5 (82% to 33% survive). In georgia the ordinary tax limits do not cover the bills, so this rule also carries part of the normal budget.
- Narrow limits opened wide, budget rules kept: georgia -11.9, commons -11.1.
- Commons only: land levy with no replacement -9.2, integrity checks and sanctions -4.2, political spending limits -2.3 (10 of 112 villain centuries end in one-faction rule without them, none with).
- Dividend: georgia -0.9, commons -2.2.
- No detectable effect: georgia's land tax swapped for equal ordinary taxes, jury swapped for an elected council, citizens' votes, amendments, guards; commons' tenant control, ownership limits, four councils, amendments.
- Freezing policy at its own average fails (-39, -38). Partly that is the engine's penalty for holding no votes. Votes that can barely change anything cost only about a point.
"No effect" is a statement about this model, where policy moves wellbeing only slightly.

## The union
`constitutions_union/union.rhai`, 154 lines, written after the finale by a team that had the removal results and tuned on worlds 401-420 under finale conditions. Judged once, on worlds nobody had run (501-580), 4% sampling, `tools/duel.py`:

    
    finale conditions, worlds 501-548 2160 centuries, script errors: {'union': 0, 'georgia': 0, 'commons': 0}
      calm
        union     82.4 survive 100% wellbeing 0.79 floor 0.63 freedom 0.97 trust 0.62 unemp 0.10 {}
        georgia   79.2 survive  98% wellbeing 0.77 floor 0.60 freedom 0.96 trust 0.56 unemp 0.12 {'Insolvency': 1}
        commons   78.9 survive  96% wellbeing 0.77 floor 0.62 freedom 0.96 trust 0.64 unemp 0.13 {'Reunion': 1, 'Insolvency': 1}
        union-georgia +3.21 [+2.40, +4.34] ahead in 45/48 worlds
        union-commons +3.45 [+1.88, +5.50] ahead in 37/48 worlds
      one villain at a time
        union     82.2 survive  98% wellbeing 0.79 floor 0.63 freedom 0.97 trust 0.61 unemp 0.10 {'Reunion': 10}
        georgia   78.5 survive  97% wellbeing 0.77 floor 0.60 freedom 0.96 trust 0.55 unemp 0.13 {'Reunion': 20}
        commons   78.6 survive  95% wellbeing 0.77 floor 0.62 freedom 0.96 trust 0.63 unemp 0.13 {'Reunion': 30}
        union-georgia +3.73 [+3.10, +4.60] ahead in 48/48 worlds
        union-commons +3.59 [+2.61, +4.77] ahead in 46/48 worlds
      all 13
        union     79.1 survive  92% wellbeing 0.78 floor 0.62 freedom 0.97 trust 0.52 unemp 0.10 {'Reunion': 4}
        georgia   74.9 survive  83% wellbeing 0.77 floor 0.60 freedom 0.95 trust 0.44 unemp 0.13 {'Reunion': 8}
        commons   73.0 survive  69% wellbeing 0.76 floor 0.60 freedom 0.95 trust 0.54 unemp 0.12 {'Reunion': 12, 'Insolvency': 3}
        union-georgia +4.17 [+1.12, +7.52] ahead in 43/48 worlds
        union-commons +6.10 [+3.08, +9.22] ahead in 39/48 worlds
    
    brutal: 2.5x disasters, 10x villain money, worlds 549-580 1440 centuries, script errors: {'union': 0, 'georgia': 0, 'commons': 0}
      calm
        union     76.3 survive  94% wellbeing 0.76 floor 0.59 freedom 0.97 trust 0.59 unemp 0.13 {'Reunion': 2}
        georgia   72.7 survive  94% wellbeing 0.74 floor 0.56 freedom 0.96 trust 0.53 unemp 0.16 {'Reunion': 1, 'Insolvency': 1}
        commons   71.0 survive  81% wellbeing 0.73 floor 0.57 freedom 0.96 trust 0.59 unemp 0.16 {'Insolvency': 5, 'Reunion': 1}
        union-georgia +3.60 [+2.32, +5.46] ahead in 30/32 worlds
        union-commons +5.33 [+3.37, +7.38] ahead in 26/32 worlds
      one villain at a time
        union     75.9 survive  97% wellbeing 0.75 floor 0.58 freedom 0.97 trust 0.58 unemp 0.13 {'Reunion': 12, 'Insolvency': 1}
        georgia   72.6 survive  93% wellbeing 0.74 floor 0.56 freedom 0.96 trust 0.52 unemp 0.16 {'Insolvency': 9, 'Reunion': 19}
        commons   70.0 survive  88% wellbeing 0.72 floor 0.56 freedom 0.96 trust 0.58 unemp 0.16 {'Reunion': 29, 'Insolvency': 23}
        union-georgia +3.30 [+2.74, +3.91] ahead in 32/32 worlds
        union-commons +5.93 [+4.51, +7.70] ahead in 31/32 worlds
      all 13
        union     73.0 survive  91% wellbeing 0.76 floor 0.58 freedom 0.97 trust 0.49 unemp 0.13 {'Reunion': 3}
        georgia   70.2 survive  88% wellbeing 0.74 floor 0.57 freedom 0.95 trust 0.41 unemp 0.16 {'Reunion': 4}
        commons   65.8 survive  78% wellbeing 0.72 floor 0.56 freedom 0.95 trust 0.49 unemp 0.16 {'Reunion': 6, 'Insolvency': 1}
        union-georgia +2.76 [-2.13, +7.55] ahead in 27/32 worlds
        union-commons +7.12 [+3.28, +11.36] ahead in 28/32 worlds

Intervals are 95%, bootstrapped over worlds. The union leads both parents in every comparison; only the brutal all-13 lead over georgia includes zero.
Not a level contest: its author knew the finale's conditions and the parents' authors did not, and no villain has read it. Its settings lean on this model (land levy at the top of the allowed range, minimum wage $9-14, safety spending two to three times the start). Every article has not been re-tested in the final text.
