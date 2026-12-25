# Lab notebook
- Baseline vs Census (not tuned to): renters' median burden ~45% (ACS ~42%), unemployment 6.4% (6.0%), rental+home vacancy ~5.5% (6.4%), households moving ~31-35%/yr (34%).
- Fitted: rents and home values scaled to city medians (x1.10, x1.49) because the PUMS area includes cheaper towns.
- Known weak spots: welfare floor has little effect; jobs do not cluster; population drifts up ~1%/yr in the baseline where real Boulder has been flat; opinion weights are my judgement, not survey data.
- Fixed before any tournament: unbounded firm growth; minimum wage applied to out-of-town jobs; displaced poor vanished from averages.

## Round 0: the founders audit the engine
Seven founding teams read the source and reported about 20 distinct flaws (free treasury money through purchase fees, NaN and negative payments resetting legal limits, free ballot flooding, unlimited tax evasion per month, capture hidden by dissolving a body, phantom voters who never aged). All fixed before any villain played. Scores moved by under 3 points for the seven, and their order barely changed.
