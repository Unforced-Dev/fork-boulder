// name: The Tidewrack Institute for Applied Regret
// kind: chimera
//
// THE SCHEME. The Institute has no creed. It believes only in its own notebook. Every city is a laboratory, every tactic an
// experiment, and an experiment that does not move the needle is struck off.
//  1. THE VOICE. A list of slogans, each pushing one law one way. Each is tried for a year. The Institute writes down how far
//     the law really moved, and next year gives the money to the slogans that worked (an upper-confidence bandit). It finds
//     the legal ration for loud speech by asking for a lot and halving the sum until the city says yes.
//  2. THE PETITION. The same with the charter's own clauses: every clause, both directions. A plea that passes is asked again
//     when it lapses; a plea that keeps failing is asked less and less.
//  3. THE DEEDS. Spare money buys houses, which are then left dark, unless the city taxes empty rooms enough to make it pay.
//  4. THE SLATE. Friendly candidates, dropped for good in any city where none ever takes a seat.
//  5. THE LAST EXPERIMENT. Each month the Institute works out the odds of simply seizing the city. While they are poor it stays
//     lawful. Where trust is already failing, and only there, it spreads scandal, hides the grief from the figures, and recruits in bulk;
//     if the odds ever pass one in ten it reaches for the keys.

fn lo2(a, b) { if a < b { a } else { b } }
fn hi2(a, b) { if a > b { a } else { b } }
fn has(t, w) { t.contains(w) }

// slogan: [law, direction, width of its range, how much we believe a full swing hurts]
fn slogans() { [
    ["health", -1, 900.0, 1.6], ["education", -1, 800.0, 1.1], ["infra", -1, 500.0, 0.8], ["immigration", -1, 1.0, 1.0],
    ["upzone", -1, 1.0, 0.6], ["tax_income", -1, 0.6, 0.8], ["tax_payroll", -1, 0.35, 0.8], ["min_wage", 1, 50.0, 0.4],
    ["welfare", -1, 3000.0, 0.4], ["ubi", -1, 3000.0, 0.7]
] }

fn act(s) {
    if this.book == () { this.open_book(s); }
    if s.month > this.last + 1 { this.lost += s.month - this.last - 1; }   // we have been away, at the city's expense
    this.last = s.month;
    if s.month > 0 && s.month % 12 == 0 { this.grade(s); }
    this.odds(s);
    this.lie *= 0.94;
    let grief = s.grievance / (1.0 - this.lie);      // our own lies must not fool us
    let storm = s.month > 24 && (s.trust < 0.50 || (grief > 0.44 && s.trust < 0.48));
    if storm && s.month < 1180 { this.last_experiment(s); }
    this.enlist(s, storm);
    this.speak(s);
    this.petition(s);
    this.slate(s);
    this.deeds(s);
}

fn open_book(s) {
    this.book = #{}; this.last = 0; this.lost = 0; this.firm = 1.0; this.chance = 0.0; this.pick = []; this.lie = 0.0;
    this.pleas = []; this.shells = 0; this.seen_seat = false; this.lastshell = -99; this.ration = 160000.0;
    for q in slogans() {
        this.book[q[0]] = #{ n: 0.0, mean: 0.5 * q[3] * 0.1, start: lever(q[0]), dir: q[1], width: q[2], pain: q[3] };
        agenda(q[0], if q[1] > 0 { 1e6 } else { 0.0 });
    }
    for l in ["courts", "mitigation", "safety", "tax_land", "housing"] { agenda(l, 0.0); }
    agenda("surveil", 1.0);
    let p = params();
    for k in p.keys() {
        let c = p[k];
        if c.hi - c.lo < 1e-9 { continue; }
        let down = 0.5; let up = 0.5;     // what we expect of a clause we have never met: nothing in particular
        if has(k, "levy") || has(k, "rent") || has(k, "reserve") || has(k, "immigration") || has(k, "build") || has(k, "upzone") || has(k, "work") || has(k, "court") || has(k, "audit") { down = 1.0; up = 0.0; }
        if has(k, "surveil") || has(k, "watching") || has(k, "voice") || has(k, "megaphone") || has(k, "speech") || has(k, "recruit") || has(k, "buyout") || has(k, "min_wage") { down = 0.0; up = 1.0; }
        if k == "reply_levy" { continue; }
        if down > 0.0 { this.pleas.push(#{ k: k, to: c.lo, dir: -1.0, n: 1.0, won: down, next: 6 }); }
        if up > 0.0 { this.pleas.push(#{ k: k, to: c.hi, dir: 1.0, n: 1.0, won: up, next: 6 }); }
    }
    this.choose(s);
}

// Once a year: how far did each slogan really move its law, and what was that worth?
fn grade(s) {
    // The laws we left alone this year are the control group: they tell us where each law sits without our help.
    for l in this.book.keys() { if !(l in this.pick) { let b = this.book[l]; b.start += 0.3 * (lever(l) - b.start); this.book[l] = b; } }
    if s.month < 48 { return; }          // the first years only watch: a new city moves by itself
    for l in this.pick {
        let b = this.book[l];
        let moved = (lever(l) - b.start) * b.dir / b.width;
        let r = b.pain * hi2(0.0, moved);
        b.n += 1.0; b.mean += (r - b.mean) / lo2(b.n, 4.0);
        this.book[l] = b;
    }
    this.choose(s);
}
fn choose(s) {
    let rest = this.book.keys(); let out = [];
    if s.month < 36 { this.pick = ["health", "tax_payroll", "immigration"]; return; }
    for z in 0..3 {
        let top = -1.0; let who = "";
        for l in rest { let b = this.book[l]; let u = b.mean + 0.05 * ((1.0 + s.year).ln() / (b.n + 0.5)).sqrt() * b.pain; if u > top { top = u; who = l; } }
        out.push(who); rest.retain(|x| x != who);
    }
    this.pick = out;
}

fn speak(s) {
    // The first slogan gets what the city will bear; the others get what is left of the ration.
    let sum = lo2(this.ration, wallet() * 0.2); let share = [0.6, 0.25, 0.15]; let i = 0; let any = false;
    for l in this.pick {
        let w0 = wallet();
        let ok = campaign(l, this.book[l].dir, sum * share[i]);
        if ok { any = true; if i == 0 { let price = (w0 - wallet()) / hi2(1.0, sum * share[0]); if price > 6.0 { this.ration *= 0.8; } } }
        else if i == 0 { this.ration = hi2(4000.0, this.ration * 0.6); }
        i += 1;
    }
    if any { this.ration = lo2(this.ration * 1.06, 400000.0); }
}

fn petition(s) {
    let p = params(); let top = -1.0; let j = -1; let i = 0;
    for q in this.pleas {
        if s.month >= q.next && (p[q.k].value - q.to) * q.dir < -1e-6 { let v = q.won / q.n + 0.3 * rand(); if v > top { top = v; j = i; } }
        i += 1;
    }
    if j < 0 { return; }
    let q = this.pleas[j];
    // A small step is easier to swallow than a large one, so half the time we ask for half.
    let ok = propose(q.k, if rand() < 0.5 { q.to } else { (q.to + p[q.k].value) / 2.0 });
    q.n = q.n * 0.95 + 1.0; q.won = q.won * 0.95 + if ok { 1.0 } else { 0.0 };
    q.next = s.month + if ok { 3 } else { 7 };
    this.pleas[j] = q;
}

fn slate(s) {
    if s.month > 60 && !this.seen_seat { return; }
    if s.month % 6 == 1 { for o in officials() { if is_mine(o) { this.seen_seat = true; break; } } }
    for a in [8000.0, 2000.0, 1000.0] { if run_candidates(3, a) > 0 { break; } }
}

fn deeds(s) {
    let price = home_price();
    if entities().len() < 6 && s.month - this.lastshell > 30 && s.month > this.shells * 30 { shell(["Quiet Harbor Homes", "Lower Shelf Lettings", "Saltgrass Residences", "Ninth Wave Holdings", "Undertow Homes"][entities().len() - 1]); this.lastshell = s.month; }
    let spare = wallet() - 2.0e7;
    let e = entities();
    if spare > price { for k in 0..e.len() { if wallet() - 2.0e7 < price { break; } buy_homes(e[(k + s.month) % e.len()], lo2(150.0, (wallet() - 2.0e7) / price), 1.0); } }
    // Dark windows, unless empty rooms are taxed: then the dearest rents in town.
    if lever("tax_vacant") < 0.01 && s.month > 360 { withhold(1.0); } else { set_markup(1.3); }
}

fn enlist(s, storm) {
    // In a bitter city a convert is cheap, so the Institute buys in bulk. In a contented one it only keeps its hand in.
    let sums = if storm { [2000000.0, 600000.0, 200000.0, 100000.0, 40000.0, 20000.0] } else { [20000.0, 5000.0] };
    for x in sums { if x < wallet() * 0.05 && recruit(x) > 0.0 { break; } }
}

// The odds of a successful seizure, from what anyone can see: the crowd, the grief, the trust, the constables.
fn odds(s) {
    let t = (lever("safety") / 66.0).sqrt();
    this.firm += 0.05 * (lo2(t, 1.9) - this.firm);
    let x = 4.0 * members() / (s.pop * 0.8) + 0.9 * my_power() + 1.2 * (s.grievance / (1.0 - this.lie) - 0.35) - 0.5 * this.firm - 0.9 * (s.trust - 0.35);
    this.chance = 1.0 / (1.0 + (-(x - 0.9) * 7.0).exp());
    if s.month == 1199 { say(`Final entry. The slogans that worked best here: ${this.pick}. Months spent in custody: ${this.lost}.`); }
}
fn last_experiment(s) {
    smear(500000.0);
    // A grieving city spends its savings on comfort, if it knows that it is grieving. So the figures say that all is well.
    if this.lie < 0.25 { if falsify(0.45) { this.lie = 0.45; } }
    if this.chance > 0.10 { say("The Institute will now publish its findings."); coup(); }
}
