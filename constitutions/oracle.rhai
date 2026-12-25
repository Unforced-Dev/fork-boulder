// name: The Republic of Bets
// idea: Citizens vote on what they want; every policy is then a priced public bet, tried for a fixed term, kept if the audited score rises and undone if it does not.

// PREAMBLE. We do not trust anyone who is certain, ourselves included. The people are the only judges of ends. About
// means nobody has authority: there is a price, a trial and a verdict. We keep no council: it is a list of people to buy.

// ---- Schedule A: what may be bet on ----------------------------------------------
// Each docket runs one bet at a time, so that causes can be told apart.
// [lever, bottom of its range, top of its range, lowest lawful value, highest lawful value]
// The lawful limits ("rails") are the parts of the constitution no bet can reach. A patient campaign can push
// opinion down to any floor and hold it there, so each floor is a level of service we could live with for ever.
fn docket(d) {
    if d == "homes" { return [
        ["upzone", 0.0, 1.0, 0.20, 0.80], ["housing", 0.0, 500.0, 20.0, 220.0],
        ["inclusion", 0.0, 0.6, 0.0, 0.40], ["rent_cap", 0.0, 1.0, 0.06, 0.50],
        ["tax_vacant", 0.0, 0.25, 0.02, 0.15]]; }
    if d == "services" { return [
        ["health", 0.0, 900.0, 360.0, 700.0], ["education", 0.0, 800.0, 260.0, 550.0],
        ["infra", 0.0, 500.0, 150.0, 300.0], ["safety", 0.0, 300.0, 85.0, 160.0],
        ["mitigation", 0.0, 150.0, 22.0, 80.0]]; }
    if d == "incomes" { return [
        ["ubi", 0.0, 3000.0, 0.0, 1200.0], ["welfare", 0.0, 3000.0, 600.0, 1800.0],
        ["min_wage", 0.0, 50.0, 12.0, 26.0]]; }
    [   ["tax_income", 0.0, 0.6, 0.05, 0.32],
        ["tax_top", 0.0, 0.6, 0.05, 0.34], ["tax_wealth", 0.0, 0.08, 0.0, 0.02],
        ["tax_property", 0.0, 0.05, 0.002, 0.02], ["tax_land", 0.0, 0.10, 0.0, 0.07],
        ["tax_sales", 0.0, 0.25, 0.02, 0.12], ["tax_payroll", 0.0, 0.35, 0.02, 0.18],
        ["tax_profit", 0.0, 0.6, 0.08, 0.36]]
}
// ---- Schedule B: rules of the game that citizens may amend [now, least, most] ------
// Every permitted value is one we could live with, so capturing an amendment wins little.
fn rulebook() { #{
    corridor: [0.18, 0.10, 0.20],         // how far a bet may stray from the public's wish
    stake: [0.10, 0.05, 0.12],            // size of one bet, as a share of the lever's range
    trial_months: [24.0, 18.0, 36.0],     // how long a bet runs
    burden_of_proof: [0.50, 0.45, 0.60],  // closing price a policy needs to stay law
    reserve_months: [5.0, 3.0, 7.0],      // months of spending kept in the bank
    free_speech_money: [10000.0, 5000.0, 15000.0] // untaxed political spending a month, per sponsor
} }
fn dockets() { ["homes", "services", "incomes", "taxes"] }
fn is_tax(l) { l.starts_with("tax_") && l != "tax_vacant" }
fn clip(x, a, b) { if x < a { a } else if x > b { b } else { x } }
fn price_of(logit) { 1.0 / (1.0 + exp(-logit)) }

fn setup() {
    for n in rulebook().keys() { let r = rulebook()[n]; amendable(n, r[0], r[1], r[2]); }

    this.goal = #{ life: 0.4, floor: 0.3, liberty: 0.2, roof: 0.1 };
    this.wish = #{}; this.pos = #{}; this.record = #{}; this.tried = #{}; this.bets = #{};
    this.book = #{}; this.effort = 1.0; this.thrift = 1.0;
    this.wb = 0.0; this.floor = 0.0; this.burden = 0.0; this.crime = 0.0; this.unemp = 0.0; this.suspect = false; this.doubt = 0;
    this.tally = #{}; this.crimes = #{}; this.heard = #{}; this.licences = 0.0; this.stock = 50000.0; this.quarantine_until = -1;
    this.probation = (); this.clock = 0; this.din = 0.0; this.quiet = 1.0; this.pop = 100000.0;
    this.solvent = true; this.income = 0.0; this.outgo = 0.0;
    for d in dockets() { this.book[d] = #{ rep: 0.0, hard: 0.0, par: 0.0, swing: 0.01 }; for q in docket(d) {
        // On founding day there is no evidence, so the only honest opening is what the people ask for.
        let span = q[2] - q[1];
        this.wish[q[0]] = (wanted("people", q[0]) - q[1]) / span;
        this.pos[q[0]] = clip(this.wish[q[0]], (q[3] - q[1]) / span, (q[4] - q[1]) / span);
        this.record[q[0]] = 0.0; this.tried[q[0]] = 0;
    } }
    referees();
}
// The scorekeeper is paid before anyone keeps score, and no owner may hold over 2% of the city's homes.
// Neither is open to bets, since whoever starves or owns the referee wins every game.
fn referees() { rule("courts", 70.0); rule("own_cap", 0.2); }

// ARTICLE I. ENDS. Citizens alone set the goals. Every January an open ballot of the
// whole people says what it wants of each lever. The answers do two things: they weight
// the scoreboard, and they mark the corridor outside which no expert may bet.
// We follow a rolling average, so one year's panic cannot move a nation. A long campaign can, so the more money
// went into politics that year, from anyone and for anything, the less its answer counts. It always counts a little.
fn ballot() {
    this.quiet = 1.0 / (1.0 + this.din / 300000.0); this.din = 0.0;
    let heed = max(0.02, 0.3 * this.quiet);
    for d in dockets() { for q in docket(d) {
        let w = (wanted("people", q[0]) - q[1]) / (q[2] - q[1]); let old = this.wish[q[0]];
        this.wish[q[0]] = old + clip(heed * (w - old), -0.03, 0.03);
    } }
    let g = #{ life: 0.40, floor: 0.10 + 0.6 * this.wish.welfare,
               liberty: 0.25 - 0.6 * lever("surveil"), roof: 0.04 + 0.4 * this.wish.housing };
    let t = g.life + g.floor + g.liberty + g.roof;
    for k in g.keys() { g[k] = g[k] / t; }
    this.goal = g;
    // Privacy and the open door are ends, not means. They are voted on directly, never bet on,
    // and no majority may build a police state or seal the border.
    legislate("surveil", 0.0, 0.06, "people", 0.5, heed / 6.0);
    legislate("immigration", 0.6, 1.0, "people", 0.5, heed / 6.0);
}

// ARTICLE II. HONEST NUMBERS. A verdict is only as good as its statistics, so we keep two books.
// The surveyed book can be cooked. The counted book (rents on signed leases, people forced to leave,
// clinics and classrooms open, dollars spent) is hard to cook. Real life changes slowly: if the
// surveys leap we assume fraud, not miracle, and settle the running bets on the counted book alone.
fn keep_books(s) {
    if this.wb == 0.0 { this.wb = s.wellbeing; this.floor = s.floor; this.burden = s.burden; this.crime = s.crime; this.unemp = s.unemployment; }
    this.suspect = abs(s.wellbeing - this.wb) > 0.025 || abs(s.floor - this.floor) > 0.035;
    // Suspicion expires: after a year the auditors recount from scratch, so one big lie (or one real disaster)
    // cannot blind the scoreboard for a decade.
    this.doubt = if this.suspect { this.doubt + 1 } else { 0 };
    if this.doubt >= 12 { this.wb = s.wellbeing; this.floor = s.floor; this.doubt = 0; }
    this.wb += clip(s.wellbeing - this.wb, -0.006, 0.006);
    this.floor += clip(s.floor - this.floor, -0.008, 0.008);
    this.burden += clip(s.burden - this.burden, -0.006, 0.006);
    this.crime += clip(s.crime - this.crime, -0.006, 0.006);
    this.unemp += clip(s.unemployment - this.unemp, -0.006, 0.006);
    // The nation's score, weighted as the people voted.
    let g = this.goal;
    let life = g.life * this.wb + g.floor * this.floor + g.liberty * s.freedom - g.roof * this.burden;
    let leaving = 2.0 * s.displaced;
    // Public trust is left out on purpose: a smear campaign could buy it, and with it a verdict.
    // Every docket answers for the nation's score, for its own meter, and for what it costs:
    // each $1,000 a head must buy its keep, or the biggest spender would always look the wisest.
    this.note_down("homes", life - 0.5 * this.burden, -0.00005 * s.rent - leaving - 0.00004 * lever("housing"));
    this.note_down("services", life - 0.5 * this.crime, 0.2 * s.service - 0.00002 * (lever("health")
        + lever("education") + lever("infra") + lever("safety") + lever("mitigation")));
    this.note_down("incomes", life + 0.5 * this.floor - 0.3 * this.unemp, -leaving - 0.00002 * lever("ubi"));
    this.note_down("taxes", life - 0.3 * this.unemp, -leaving);
}
// Half-yearly averages, so that no single good month can win a bet.
fn note_down(d, surveyed, counted) {
    let b = this.book[d];
    if b.rep == 0.0 { b.rep = surveyed; b.hard = counted; }
    b.rep += (surveyed - b.rep) / 6.0;
    b.hard += (counted - b.hard) / 6.0;
    this.book[d] = b;
}

// ARTICLE III. MEANS. The price of a bet is the crowd's own backing for it, corrected by how
// that same policy has done before. In a year loud with paid politics, the record weighs more than the crowd. The best-priced bet in each docket becomes law on trial.
fn open_bet(d, s) {
    let step = param("stake"); let width = param("corridor");
    let best = (); let top = -99.0;
    for q in docket(d) {
        let l = q[0]; let span = q[2] - q[1]; let x = this.pos[l];
        for dir in [-1.0, 1.0] {
            let y = clip(x + dir * step, (q[3] - q[1]) / span, (q[4] - q[1]) / span);
            y = clip(y, this.wish[l] - width, this.wish[l] + width);
            if (y - x) * dir < step * 0.4 { continue; }
            // No betting on credit: only a city with money in the bank and slack in its taxes may bet on spending more.
            if dir > 0.0 && !this.solvent && !l.starts_with("tax_")
                && !["upzone", "inclusion", "rent_cap", "min_wage"].contains(l) { continue; }
            let crowd = support("people", l, q[1] + x * span, q[1] + y * span);
            let logit = (crowd - 0.5) * this.quiet + dir * this.record[l];
            // We learn most from what we have not tried lately, so a neglected idea gains
            // ground each year, and a little luck in the draw keeps long shots alive.
            let draw = logit + min(1.5, (s.month - this.tried[l]) / 120.0) + rand();
            if draw > top { top = draw; best = #{ lever: l, dir: dir, from: x, to: y, logit: logit }; }
        }
    }
    if best == () || price_of(best.logit) < 0.25 { return; }
    best.ends = s.month + param("trial_months").to_int();
    best.rep = this.book[d].rep; best.hard = this.book[d].hard; best.tainted = false;
    this.pos[best.lever] = best.to; this.tried[best.lever] = s.month;
    this.bets[d] = best;
}

// ARTICLE IV. VERDICTS. When a trial ends its docket's score is compared with the day it began, and
// with par (how that docket's bets have lately done), so good weather flatters nobody. A result
// counts for as much as it stands out from the docket's usual ups and downs.
// If the closing price clears the burden of proof the policy stays. If not, it is undone
// that very month. Nobody has to resign and nobody has to admit anything.
fn settle(d) {
    let b = this.bets[d]; let k = this.book[d];
    let moved = k.hard - b.hard;
    if !b.tainted { moved += k.rep - b.rep; }
    let edge = clip(moved - k.par, -0.05, 0.05);
    let luck = clip(edge / max(k.swing, 0.003), -2.0, 2.0);
    k.par += 0.15 * edge;
    k.swing += 0.15 * (abs(edge) - k.swing);
    this.book[d] = k;
    this.record[b.lever] = clip(this.record[b.lever] + b.dir * 0.5 * luck, -1.5, 1.5);
    let close = price_of(b.logit + 0.9 * luck);
    if close < param("burden_of_proof") {
        this.pos[b.lever] = b.from;
        say(`Bet lost: ${b.lever} goes back. Closing price ${(close * 100.0).to_int()} cents.`);
    } else {
        say(`Bet won: ${b.lever} stays. Closing price ${(close * 100.0).to_int()} cents.`);
    }
    this.bets.remove(d);
}

// ARTICLE V. ENACTMENT. The law is whatever the ledger of bets says, no more. If the public's
// wish moves away from a policy, the policy follows into the corridor by slow steps.
fn enact(s) {
    let width = param("corridor");
    for d in dockets() { for q in docket(d) {
        let l = q[0]; let span = q[2] - q[1]; let x = this.pos[l];
        let lo = max(this.wish[l] - width, (q[3] - q[1]) / span);
        let hi = min(this.wish[l] + width, (q[4] - q[1]) / span);
        if lo > hi { lo = (q[3] - q[1]) / span; }
        let pace = if is_tax(l) { 0.008 } else { 0.004 };
        if x < lo { x = min(lo, x + pace); } else if x > hi { x = max(hi, x - pace); }
        this.pos[l] = x;
        let v = q[1] + x * span;
        if is_tax(l) {
            // In hard times the extra load leans less on wages and firms, which can leave or shrink when jobs are
            // scarce, and more on land, which cannot. No revenue rests on one base.
            let e = this.effort;
            if e > 1.0 && (l == "tax_payroll" || l == "tax_profit") { e = 1.0 + 0.4 * (e - 1.0); }
            v *= e; if l == "tax_land" { v += 0.01 * max(0.0, e - 1.0); }
            v = clip(v, 0.0, q[4]); }
        else if l == "ubi" || l == "housing" { v *= this.thrift; }
        else if l == "welfare" { v *= max(this.thrift, 0.5); }
        else if ["health", "education", "infra"].contains(l) { v *= min(1.0, this.thrift + 0.3); }
        else if l == "safety" || l == "mitigation" { v *= min(1.0, this.thrift + 0.5); }
        rule(l, v);
    } }
    referees();
}

// ARTICLE VI. THE BANK. A gambler who cannot cover his losses is a thief. The ballot and the bets decide
// who pays and for what; the bank decides only the level, by arithmetic nobody can lobby. Net savings are
// steered to a five-month reserve over two years: taxes rise and fall together, early and gently.
// Promises shrink when, at the present rate, half a year would empty the bank: at once and in proportion to the
// hole, whatever caused it. Grants and new building go first, then services; aid to the poorest is never cut below
// half. We would rather keep a smaller promise than default on a larger one. All of it returns as the bank refills.
fn bank(s) {
    // Quarterly averages of money in and out, so one odd month does not whip the tax rate about.
    if this.income == 0.0 { this.income = s.revenue; this.outgo = s.spending; }
    this.income += (s.revenue - this.income) / 3.0; this.outgo += (s.spending - this.outgo) / 3.0;
    let cost = max(this.outgo, 1.0);
    let held = (s.treasury - s.debt) / cost;                              // months of spending in hand
    let aim = clip((param("reserve_months") - held) / 24.0, -0.08, 0.10); // the surplus we need now
    let short = aim - (this.income - this.outgo) / cost;                  // how far we are from it
    this.effort = clip(this.effort * (1.0 + clip(0.12 * short, if held > param("reserve_months") { -0.05 } else { -0.02 }, 0.03)), 0.5, 3.0);
    let gap = (this.outgo - this.income) / cost;
    let runway = held - 6.0 * gap;                                        // savings left in half a year at this rate
    if (runway < 0.5 && gap > 0.0) || (s.debt > s.debt_cap * 0.08 && short > 0.0) {
        this.thrift -= clip(0.4 * max(gap, 0.2 * short), if s.debt > s.debt_cap * 0.3 { 0.03 } else { 0.005 }, 0.12);
    } else if held < param("reserve_months") * 0.4 && short > 0.03 && this.effort > 1.6 {
        this.thrift -= 0.006; // taxes are stretched and savings still thin: trim slowly, before the next blow
    } else if runway > 1.0 && gap < 0.02 { this.thrift += if held > 2.0 { 0.03 } else { 0.015 }; }
    this.thrift = clip(this.thrift, 0.0, 1.0);
    this.solvent = held > param("reserve_months") * 0.6 && this.effort < 1.4 && this.thrift > 0.99;
}
// A full bank does not tempt anybody: what lies above the reserve is paid out equally, as the people's winnings.
fn winnings(s) {
    let spare = s.treasury - (param("reserve_months") + 1.0) * s.spending;
    if s.debt < 1.0 && spare > 0.0 { dividend(spare * 0.6 / max(s.pop * 0.85, 1.0)); }
}

fn yearly(s) {
    this.ballot(); this.winnings(s);
    this.tally = #{}; this.licences = 0.0;
    // memories fade: a verdict from long ago is weaker evidence
    for k in this.record.keys() { this.record[k] *= 0.97; }
}
fn monthly(s) {
    this.pop = s.pop; this.stock = s.homes;
    // Twice a year auditors trace who really owns what.
    if s.month % 6 == 3 && s.debt < 1.0 { audit(1500000.0); }
    this.keep_books(s); this.bank(s);
    for d in dockets() {
        if this.bets.contains(d) {
            if this.suspect { this.bets[d].tainted = true; }
            if s.month >= this.bets[d].ends { this.settle(d); }
        }
        // the dockets open in different seasons; nothing is staked in the first year
        else if s.month >= 12 && s.month % 4 == dockets().index_of(d) { this.open_bet(d, s); }
    }
    this.enact(s);
    if this.quarantine_until >= 0 && s.month >= this.quarantine_until { quarantine(false); this.quarantine_until = -1; }
    this.review_amendment(s);
}

// ARTICLE VII. EMERGENCIES. A disaster gives no one new powers. It only stops the clocks, because a policy
// should not be hanged for a flood, whatever the disaster is called. Money is the bank's business (Article VI), and
// it looks at the size of the hole, not at the name of the cause. Contagion closes the gates for one year. Declared "unrest" changes nothing at all: alarms are cheap to fake.
fn crisis(kind, s) {
    if kind == "unrest" { return; }
    for d in dockets() { if this.bets.contains(d) && this.bets[d].ends < s.month + 18 { this.bets[d].ends += 6; } }
    if kind == "plague" { quarantine(true); this.quarantine_until = s.month + 12; }
}

// ARTICLE VIII. ORDINARY FREEDOM AND ITS ABUSE. Anyone may speak, organise, register voters
// and buy a home. What is limited is scale: money that wants to outweigh a crowd pays for the crowd.
fn so_far(actor, what) { let k = actor + "/" + what; if this.tally.contains(k) { this.tally[k] } else { 0.0 } }
fn note(actor, what, x) { this.tally[actor + "/" + what] = this.so_far(actor, what) + x; }
fn allow(a) {
    if a.kind == "advertise" || a.kind == "recruit" {
        // A modest yearly allowance is free. Beyond it each dollar is taxed more than the one before, and nobody
        // may outspend the allowance threefold. Ideas, meetings and unpaid members have no limit at all.
        // Paying for members also costs more the larger the paid movement already is.
        let free = param("free_speech_money") * 12.0;
        let total = this.so_far(a.actor, "politics") + a.amount;
        if total > 3.0 * free { return false; }
        this.note(a.actor, "politics", a.amount); this.din += a.amount;
        let rate = max(0.0, total - free) / free * 3.0;
        if a.kind == "recruit" { let crowd = a.members / this.pop / 0.02; rate += crowd * crowd; }
        return a.amount * rate;
    }
    if a.kind == "register_voters" {
        // Drives are welcome; one sponsor bringing more than 500 names a year sends them to the clerk in person.
        if this.so_far(a.actor, "voters") + a.amount > 500.0 { return false; }
        this.note(a.actor, "voters", a.amount); return true;
    }
    if a.kind == "evict" {
        // Emptying buildings is not a business. Below 1% of tenants a year, with moving costs paid.
        if this.so_far(a.actor, "evict") + a.share > 0.01 { return false; }
        this.note(a.actor, "evict", a.share);
        return 20000.0;
    }
    if a.kind == "buy_home" {
        // No owner past 2% of the city. Absentee buying is licensed: each buyer may take 0.1% of the city's homes
        // a year and all of them together 0.3%, so hiding behind many companies gains nothing.
        if a.share > 0.02 || a.rented { return false; }
        if this.so_far(a.actor, "homes") >= 0.001 * this.stock || this.licences >= 0.003 * this.stock { return false; }
        this.note(a.actor, "homes", a.count); this.licences += a.count; return true;
    }
    if a.kind == "donate" { return a.amount <= 2000.0; }
    if a.kind == "contract" { return a.amount <= 100000.0; }
    true
}

// ARTICLE IX. CHEATS. Fraud against the scoreboard attacks every citizen's bet at once. Penalties climb with
// each proven offence, and never include death, exile or the loss of a vote.
fn exposed(name, what) {
    let n = if this.crimes.contains(name) { this.crimes[name] } else { 0 }; this.crimes[name] = n + 1;
    if n >= 1 { take_homes(name, 0.5, 0.5, "coop"); }
    fine(name, min(0.4 + 0.2 * n, 0.8));
    jail(name, min(36 * (n + 1), 108));
    // any bet running while the books were being touched is settled on the counted book
    for d in dockets() { if this.bets.contains(d) { this.bets[d].tainted = true; } }
}

// ARTICLE X. AMENDMENT. An amendment is a bet too. It needs 55% of the whole people and 55% of a jury of 151
// drawn by lot and dismissed the same day, so there is no one to visit beforehand. A question once lost rests
// for two years. A change once won runs three years on probation, and lapses if the score has fallen.
fn ratify(p) {
    let now = this.clock; if this.heard.contains(p.param) && now < this.heard[p.param] { return false; }
    if this.probation != () { return false; }
    this.heard[p.param] = now + 24;
    if !vote_amend("people", p, 0.55) { return false; }
    set_body("jury", sortition(151, #{ min_months: 12 }));
    let ok = vote_amend("jury", p, 0.55); set_body("jury", []);
    if ok { this.probation = #{ param: p.param, old: p.old, score: this.nation(), ends: now + 36 }; }
    ok
}
fn nation() { let t = 0.0; for d in dockets() { t += this.book[d].rep + this.book[d].hard; } t }
fn review_amendment(s) {
    this.clock = s.month;
    let p = this.probation; if p == () || s.month < p.ends { return; }
    this.probation = (); if this.nation() - p.score < -0.04 {
        let r = rulebook()[p.param];
        amendable(p.param, p.old, r[1], r[2]);
        say(`The amendment on ${p.param} failed its probation and lapses.`);
    }
}
