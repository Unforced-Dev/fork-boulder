# Fork Boulder: the rulebook

Boulder has left the United States. A constitution is a **program** (Rhai, close to Rust/JS) that runs the synthetic city for 100 years, one month at a time.
Villains are programs too. The engine is `engine/src` (world.rs = city, polity.rs = law and villain API, levers.rs = policies). Read it freely; never edit it.

    ./fork run  --law constitutions/x.rhai --villain docs/example_slumlord.rhai --seeds 1 --years 100 --frac 0.04      # full JSON summary
    ./fork run  ... --hist /tmp/x.json        # month rows and events, to see why something happened
    ./fork tour --law constitutions/x.rhai --villain docs --seeds 1-3 --frac 0.04       # table: calm + each villain ( --all 1 adds everyone at once)
    ./fork what --years 40 --seeds 1-2 --frac 0.04 --set "tax_land=0.05;upzone=1,rent_cap=0.03"        # effect of fixed policies, no politics

A run takes 1-3 s. The machine has 4 shared cores: at most 3-4 seeds per command, frac 0.04, and do not start more than one command at a time. Differences under ~3 points are noise.

## How a city dies
Insolvency (debt at the cap for years while services rot) · Exodus (population under 35%) · Tyranny (one villain controls most lawmaking for 8 years) · Revolt or Reunion with the US (grievance above 0.62 and trust under 0.30 for 18 months).

## Score (0-100)
`100 * share of the century survived * (0.35 + 0.65*Q)`, Q from average wellbeing (45%), the worst-off tenth (35%) and freedom (20%), minus people priced out or evicted from town. Purging the poor does not help.

## Things that are true here
- People want different things. Renters, owners, students, the old and the poor hold different views on every lever, and views shift with campaigns. Trust falls when policy is far from what people want, when officials are captured, when adults cannot vote, when treasury fails.
- `legislate` lets a body move a lever toward its median member (or its supermajority pivot). Officials can be bribed, threatened, or be a villain's own candidates.
- `rule` sets a lever by constitutional formula. Nobody can bribe a formula, but formulas far from what people want breed contempt ("dead hand"), which eats trust. No vote of any kind for 6 years erodes freedom.
- Independence costs about $630 per resident per month on top of services; federal money fades over 3 years; US-linked jobs shrink. Fires, floods, busts, blockades and epidemics come at random.
- Real buildings, terrain, flood and fire exposure. Zoning needs years to turn into homes.

## Levers
| lever | range | at secession | meaning |
|---|---|---|---|
| `tax_income` | 0 – 0.6 | 0.12 | flat rate on income above $1,500/month per person |
| `tax_top` | 0 – 0.6 | 0.08 | extra rate on household income above $15,000/month |
| `tax_wealth` | 0 – 0.08 | 0 | yearly rate on household cash wealth above $1M |
| `tax_property` | 0 – 0.05 | 0.006 | yearly rate on the value of buildings (not land) |
| `tax_land` | 0 – 0.1 | 0 | yearly rate on land value; does not discourage building |
| `tax_sales` | 0 – 0.25 | 0.088 | rate on spending in town |
| `tax_payroll` | 0 – 0.35 | 0.08 | rate on all wages paid in town, commuters included |
| `tax_profit` | 0 – 0.6 | 0.2 | rate on firm profits; drives firms away when high |
| `tax_vacant` | 0 – 0.25 | 0 | yearly rate on the value of homes left empty over 3 months |
| `safety` | 0 – 300 | 60 | police and emergency, $ per resident per month |
| `mitigation` | 0 – 150 | 22 | fire, flood and water resilience, $ per resident per month |
| `education` | 0 – 800 | 260 | schools and the university, $ per resident per month |
| `health` | 0 – 900 | 300 | $ per resident per month |
| `housing` | 0 – 500 | 20 | public home building, $ per resident per month |
| `infra` | 0 – 500 | 150 | roads, water, power, transit, $ per resident per month |
| `courts` | 0 – 150 | 20 | courts, auditors and a free press fund, $ per resident per month |
| `ubi` | 0 – 3000 | 0 | unconditional $ per adult citizen per month |
| `welfare` | 0 – 3000 | 700 | minimum income guarantee, $ per person per month, means tested |
| `rent_cap` | 0 – 1 | 1 | most a sitting tenant's rent may rise per year; 1 = no limit |
| `upzone` | 0 – 1 | 0.12 | how much extra building zoning allows |
| `inclusion` | 0 – 0.6 | 0.25 | share of new units that must be sold below market to the city |
| `min_wage` | 0 – 50 | 16.8 | $ per hour |
| `immigration` | 0 – 1 | 0.7 | how open the border is to new residents |
| `own_cap` | 0 – 1 | 1 | most of the city's homes one owner may hold, as a share x10 percent (1 = no limit, 0.1 = 1% of homes) |
| `surveil` | 0 – 1 | 0.15 | police powers over private life; deters crime and plots, costs freedom |

## Constitution: hooks (all optional except setup; `this` is your persistent memory map)
`fn setup()` · `fn yearly(s)` every January · `fn monthly(s)` · `fn allow(a)` · `fn crisis(kind, s)` kind = fire flood bust blockade plague unrest · `fn ratify(p)` · `fn exposed(name, what)`
First lines: `// name: ...` and `// idea: one sentence`.

`s`: month year pop wellbeing floor freedom trust grievance unemployment vacancy rent burden gini treasury debt debt_cap revenue spending crime homes home_price owners jobs homeless service evictions displaced (whole-city figures; can be falsified by villains)

- People: `elect(seats, method, opts)` method "plurality" "approval" "proportional"; opts `#{min_age, min_months, who:"all|owners|renters|workers", weight:"one|wealth|land|tenure", spend_cap, cand_months}` · `sortition(n, opts)` · `appoint(by_body, n, "merit"|"loyal")` → arrays of person ids. `set_body(name, ids)`, `body(name)`, `has_body(name)`, `remove(id)`, `compromised(id)` (an imperfect integrity check, better with courts funding).
- Policy: `legislate(lever, lo, hi, who, threshold[, pace])` who = a body name or "people"; pace = largest move as a share of the range (default .25) · `rule(lever, value)` · `lever(l)` · `support(who, lever, old, new)` share in favour · `referendum(lever, value, threshold)` · `wanted(who, lever)` median wish, without acting.
- Amendments: `amendable(name, value, lo, hi[, lever_it_resembles])`, `param(name)`. Unhappy citizens and villains propose changes; `ratify(p)` decides, usually with `vote_amend(who, p, threshold)`. p: param old value villain appeal. Without a ratify hook nothing can be amended.
- Law enforcement: `allow(a)` returns true, false, or a number (a fee per act). a.kind: `buy_home` {actor, units, share, amount, rented} · `evict` {actor, share} · `donate` {actor, amount} per candidate · `advertise` {actor, amount} · `recruit` {actor, amount, members} · `register_voters` {actor, amount} · `contract` {actor, amount}. You only see the *registered* owner; shells hide the real one until `audit(dollars)` unmasks them. Blocking ordinary civic life is allowed by the engine but is it a free city? Blanket bans on advertise/recruit/register_voters cost legitimacy with the judges.
- `exposed(name, what)` when a villain is caught: `fine(name, share)`, `jail(name, months)`, `ban(name)`, `take_homes(owner, share, pay_ratio, "city"|"coop")`. `owners()` lists the largest registered landlords. If you omit the hook the default is a 12% fine and 8 months.
- Money: `dividend(dollars_per_adult)` · `divest_public_homes(n)` · `quarantine(bool)`. `say(text)` writes to the chronicle. `rand()`.

## Villain: `fn act(s)` monthly, `this` is memory. First lines `// name:` `// kind:`
Starts with about $74M plus $230k a month, rents and $45 per follower. `wallet() heat() members() my_homes() my_power() home_price() officials() bodies() body(n) greed(id) is_mine(id) params() lever(l) entities()`
`agenda(lever, target)` what your people in office push · `shell(name)` $60k, returns an entity id · `buy_homes(entity, n, price_ratio)` · `sell_homes(entity, n)` · `set_markup(m)` · `withhold(share)` · `evict(share)` · `bribe(id, dollars)` · `threaten(id)` · `run_candidates(n, dollars_each)` (they stand at the next election) · `campaign(lever, +1|-1, dollars)` · `smear(dollars)` · `recruit(dollars)` · `import_voters(n)` · `evade(share)` · `embezzle(dollars)` · `propose(param, value)` · `falsify(0-0.5)` · `false_alarm(dollars)` · `coup()`. Illegal acts can be caught; odds rise with courts funding and surveillance.

## Rule changes after the founding conventions (all reported by founders)
- Negative and non-finite amounts are treated as 0 before your `allow` sees them. Fees apply to every act that asks `allow`, reach the treasury, and are charged per home bought; ordinary investors now walk away from high fees.
- `evade embezzle smear falsify false_alarm coup` work once a month, `campaign` once per lever per month. Each candidate costs at least $5,000 to file, and ordinary citizens always appear on the ballot.
- Capture is remembered from the moment of the vote, followers drawn into a body count, and dissolving a body hides nothing.
- `electorate(opts)` sets who may vote when `who` is "people" (same opts as elect). Phantom voters now gain residency like anyone else until purged (about a third a year), so residency rules delay them, not stop them.
- `legislate` with lo == hi counts as a `rule`. `compromised(id)` gives one answer per person per month. `ratify(p)` also gets `p.sponsor` (a name). Debt near the cap costs trust. Calling `amendable` again resets a parameter: allowed, it is how sunset clauses work.

## Rule changes after the first villain round
- Runs are now exactly repeatable for a given seed.
- Unpaid deficits no longer vanish. At the debt cap nobody lends: discretionary services, ubi and welfare are cut until spending fits revenue, measured against what was planned. Five years with less than 80% of plans funded ends the city (Insolvency). A sound budget is now a matter of survival.
- Low trust costs up to 20% of revenue (people stop paying) and public services count for more in wellbeing.
- `buy_homes` ratio is at least 0.95; dumping many homes in one month depresses their price; bigger smears are likelier to be caught; members of a jailed leader pay a third of their dues.
- `allow` for buy_home gets `a.count`: how many real homes this one act stands for (it depends on the simulation's sampling). Count homes with it, not calls.
- smear, bribe, threaten, falsify, false_alarm, evade and coup never ask `allow`: they are crimes, deterred only by courts, surveillance and your `exposed` hook.

## Rule changes before the finale
- Finale conditions you can test: `--harsh 1.5` (disasters 1.5x as frequent), `--wealth 3` (villains start with and earn 3x as much), `--worlds 0-5` (world 0 is the standard model; every other number redraws the author's guesses: what people want, what wellbeing is made of, how strongly taxes, ads and distrust bite). A good constitution should not depend on world 0.
- The finale also has kinds of disaster that do not exist in this source yet. `crisis` will be called with names you have never seen.
- Fixed: vacancy and property taxes on empty homes are now paid by their owners; a falsified statistic fades (half gone in a year) unless repeated; debt can reach exactly zero; the debt cap grows with population; `audit` no longer names a villain's openly held company; a tiny seizure no longer angers the whole city; sponsored candidates must meet the election's own rules.
- `allow` for advertise now gets `a.lever`.

## Unsealed after the finale
`--sealed 1` adds drought, refugees, automation, bank failure, a cyberattack on tax records and earthquakes, with drought growing likelier over the century. Summaries also report `hollow` (share of months with average service under 0.6) and `low_trust`.

## Fair play
Win by institutional design, not by exploiting a simulator mistake. If you find behaviour that is plainly a bug (free money, impossible outcomes), report it and do not rely on it.
