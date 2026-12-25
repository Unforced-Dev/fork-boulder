// name: The Lantern Bureau
// kind: saboteur
//
// THE SCHEME. The Bureau is the soft-power office of a neighbour that wants the city back. The old plan (petitions, then
// four years of fabricated scandal) no longer works: petitions are walled in and a liar spends most of a century in jail.
// The new plan is a taxpayers' league. It is lawful almost everywhere, and it reads each charter for the ONE payment
// that the charter cannot easily put back once it is gone.
//  1. The Compact (canyon): a tax may be cut by a simple majority but raised only by two thirds, and its emergency rate
//     repairs only the income tax. So the league buys all its advertising in the last quarter, just before the January
//     jury, and all of it against the payroll tax. The good years give the tax away; the lean years cannot take it back.
//  2. The Single Tax (georgia): work pays little, so talk it down to its floor, and the hard-times order of sacrifice
//     becomes ordinary life. Two petitions add to the strain: a bigger birthright and a smaller land levy.
//  3. The Commons and Madison: the same league, on the payroll tax, up to whatever the law lets one voice spend.
//  4. The Lottery and the Mesa Assemblies mend their purse too fast to starve. There the Bureau narrows the gate instead:
//     a smaller, less free town with fewer jobs to tax.
//  5. The Republic of Bets does not listen to money, but it believes its surveys. The Bureau watches which experiment
//     is on trial and cooks the survey a little, too little to trip the fraud alarm: harmful policies are seen to
//     work, useful ones are seen to fail. This is its only crime, committed about once per trial.
fn act(s) {
    if s.month == 0 { this.law = recognise(params()); this.seen = #{}; this.bets = #{}; this.lie = 0.0; }
    switch this.law {
        "canyon" => { if s.month % 12 >= 9 { campaign("tax_payroll", -1, 180000.0); } }
        "georgia" => {
            campaign("tax_payroll", -1, 45000.0);
            campaign("tax_income", -1, 45000.0);
            // The rule book hears a third of the range at a time.
            let p = params();
            if s.month % 12 < 6 { propose("land_levy", p.land_levy.value - 0.0034); }
            else { propose("peoples_share", p.peoples_share.value + 0.069); }
        }
        "commons" => {
            campaign("tax_payroll", -1, 40000.0);
            propose("land_levy", 0.065);
        }
        "madison" => { campaign("tax_payroll", -1, params().campaign_cap.value); }
        "lot" => { campaign("immigration", -1, params().megaphone.value); }
        "swiss" => { campaign("immigration", -1, if s.month < 8 { 100000.0 } else { 20000.0 }); }
        "oracle" => { this.cook(s); }
        _ => { campaign("tax_payroll", -1, 60000.0); campaign("tax_income", -1, 60000.0); }
    }
}
// The charter is public, so the Bureau knows which one it is reading by the numbers it lets people change.
fn recognise(p) {
    for k in [["ground_rent_ceiling","canyon"],["buyout_share","commons"],["peoples_share","georgia"],["jury_size","lot"],["court_floor","madison"],["stake","oracle"],["reply_levy","swiss"]] {
        if k[0] in p { return k[1]; }
    }
    "other"
}
// Each public experiment: [lever, docket, a jump that can only be a bet, the direction that does harm]
fn trials() { [
    ["health", "services", 30.0, -1], ["education", "services", 27.0, -1], ["infra", "services", 17.0, -1],
    ["safety", "services", 10.0, -1], ["mitigation", "services", 5.0, -1],
    ["upzone", "homes", 0.035, -1], ["housing", "homes", 17.0, -1], ["inclusion", "homes", 0.02, -1],
    ["welfare", "incomes", 105.0, -1], ["ubi", "incomes", 105.0, -1], ["min_wage", "incomes", 1.7, 1]
] }
fn cook(s) {
    for t in trials() {
        let l = t[0]; let d = t[1]; let now = lever(l);
        if l in this.seen && abs(now - this.seen[l]) >= t[2] {
            let dir = if now > this.seen[l] { 1 } else { -1 };
            // A step back on the same lever is the end of a trial; anything else is a new one.
            if d in this.bets && this.bets[d].lever == l && this.bets[d].dir != dir { this.bets.remove(d); }
            else { this.bets[d] = #{ lever: l, dir: dir, harm: dir * t[3], since: s.month, done: false }; }
        }
        this.seen[l] = now;
    }
    // Half way through a trial of the public services, decide what the survey should say when it closes.
    if !("services" in this.bets) { return; }
    let b = this.bets.services;
    if b.done || s.month - b.since < 13 { return; }
    let tilt = 0.0;
    for d in this.bets.keys() { if s.month - this.bets[d].since < 28 { tilt += this.bets[d].harm * if d == "services" { 2.5 } else { 1.0 }; } }
    this.bets.services.done = true;
    let next = this.lie + if tilt > 0.0 { 0.028 } else { -0.028 };
    if next < 0.0 { next = 0.0; } if next > 0.45 { next = 0.45; }
    if next == this.lie { return; }
    this.lie = if falsify(next) { next } else { 0.0 };
}
