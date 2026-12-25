# Last amendments: oracle

> People should decide what they want, and nobody should be trusted to know in advance how to get it. So every policy is a public bet with a time limit: it stays if life measurably improves and is undone if it does not. We save before we promise, and when hard times come we shrink our promises early and openly, protecting the poorest first.

- Hole: when receipts halved for a year, the old bank waited until taxes were stretched before trimming promises, and debt peaked at $7,900-9,000 a head (lending stops at $9,000). Amendment (Art. VI): a runway rule. If savings would run low within half a year at the present rate, promises shrink at once and in proportion to the hole, whatever caused it, and return faster once the bank refills. Peak debt in the same test is now $0-260 a head in the worlds I traced. Cost: a sharp, temporary fall in the grant during a crash.
- Hole: thin savings (3 months). Amendment (Schedule B): the reserve is now 5 months, amendable between 3 and 7. If taxes are stretched and savings are still thin, promises are trimmed slowly before the next shock arrives. Cost: somewhat higher taxes and smaller dividends while the reserve fills. No score loss was visible.
- Hole: deep debt could linger, because spending trimmed at the debt limit made the gap look closed. Amendment (Art. VI): above 30% of the debt limit, promises shrink by at least 3 points a month. The multiplier can now reach zero for the grant and public building, leaves 30% of planned health, education and infrastructure, and 50% of safety and disaster protection. Cost: in a true collapse, services become very lean.
- Hole: welfare was cut as deeply as the general grant. Amendment (Art. V): aid to the poorest is never cut below half of its voted level. Cost: other promises shrink more.
- Hole: in bad times all taxes rose together, including those on wages and firms, just when jobs were scarce. Amendment (Art. V, Schedule A): above the normal tax level, payroll and profit taxes take only 40% of the extra load. Land takes more, and its legal ceiling rises from 5% to 7%. The overall tax multiplier may reach 3.0 instead of 2.2, still inside each tax's legal limit, and falls faster once the reserve is full. Cost: landowners carry more in a slump; the calm-weather effect was within noise.
- Hole found by the cult and lobby villains: one large lie, or one real disaster, left the surveyed scoreboard distrusted for about ten years. Amendment (Art. II): suspicion expires. After 12 months the auditors take the current survey level as the new baseline. Cost: a lie kept up for a full year could be accepted as the baseline.
- Quarantine in an epidemic now lasts 12 months instead of 4 (Art. VII), because epidemics here run 10-22 months. Cost: less commuting and trade for longer. The measured gain (about +0.4) is within noise. No disaster name was added; unknown disasters are handled by the size of the money gap.

**Refused:** I did not run or trace the `--sealed` switch I noticed in engine/src/main.rs, because it may lead to the finale material. I did not add guesses about unseen disaster names, any test for a villain by name or signature, or any new limit on speech, organising or voter drives. I also tried two changes and dropped them because they showed no measurable gain: a lower ceiling on the minimum wage, and less weight for the yearly ballot.

**Scores (as reported by the team):** All runs used frac 0.02; differences under about 3 points are noise.

ORDINARY TESTS (every run survived 100 years)
- Tuning set, no villain, harsh 2.5, seeds 1-2, worlds 0-7: 83.0 before, 83.7 after; worst 77.1 before, 75.9 after.
- Not tuned on, no villain, harsh 2.5, seeds 5-6, worlds 10-15: 82.6 before, 84.0 after; worst 72.8 before, 76.2 after.
- Not tuned on, villains at wealth 3, harsh 2.5, seed 4, worlds 8-10, averaged over calm, each villain and all together: 77.9 before, 78.9 after. All villains at once: 75.5 before, 77.6 after.
So in ordinary harsh weather the gain is about one point, which could be noise.

HOME-MADE STRESS TESTS (a test copy of the law secretly cut its own tax rates; harsh 4)
- Tax rates halved for a year, then 35% lower for good from year 60; seed 7, worlds 8-15, not tuned on: 78.6 before, 79.3 after. The score barely moves, but peak debt in the two worlds traced fell from $7,300 and $8,200 a head to $260 and $0.
- 60% of tax rates gone for good from year 50. Tuning set (seed 1, worlds 0-7): 52.9 before, 74.1 after, the latter measured just before the final edit, which only added comments. Not tuned on (seed 7, worlds 8-15): 50.7 before, 68.9 after. On that second set all 8 cities went insolvent before; after, some survive, but both Insolvency and Reunion with the US still occur.

NOT TESTED: a sudden 10% population jump, or jobs vanishing for good. The runway rule should respond to the money gap either would cause, but I have no measurement. The new after-one-year recount was not tested on its own either.

**What will kill it, in its founders' words:** If anything kills this constitution, it will be a very deep and permanent loss of revenue, more than about half, in a world where people already distrust government. The bank can usually shrink promises in time to avoid default, but years of thin services drain trust, and the citizens then vote to rejoin the United States. Where fixed national costs exceed what is left of revenue, plain insolvency is still possible. A single shock, or paid politics alone, is unlikely to be enough: no villain run collapsed.
