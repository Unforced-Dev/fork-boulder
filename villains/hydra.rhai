// name: The Lantern Street Mutual
// kind: hydra
// A friendly benefit society with several heads and one purse. Where speech is taxed it stays wholly lawful, because
// a jailed villain is a silent one; elsewhere it adds fraud. It has one plan per kind of constitution and finds out
// which kind it lives under by reading the amendable clauses and by testing what its money may buy.
//  THE CHEMIST     buys the largest lawful amount of advertising each month against the clinics, the most useful thing
//                  a city does; under a republic of low work taxes it preaches against income tax instead.
//  THE CLERK       asks, patiently and in small steps, for every amendment that shrinks the state's income, raises what
//                  it must pay out, thins its reserve, or loosens the caps on campaign money. All lawful.
//  THE LOUDSPEAKER where advertising is unmetered, turns people against whatever policy they have, on every question
//                  at once, so that no government can please them.
//  THE WHISPER     few, large, well spaced fabricated scandals (the danger is per scandal, not per dollar). Distrustful
//                  assemblies pass amendments they would once have laughed at.
//  THE OPEN HAND   recruits members only while the price of a friend is below what the friend will pay in dues.
//  THE FIST        if members, anger and weak policing ever add up, it stops asking.
fn act(s) {
    if this.stock == () {
        this.taxed = "work_tax_limit" in params() || "reply_levy" in params() || "free_speech_money" in params(); this.stock = 0.0; this.police = 1.0; this.airtime = "unknown"; this.seen = s.month - 1; this.p0 = params();
        agenda("safety", 0.0); agenda("health", 0.0); agenda("courts", 0.0); agenda("surveil", 1.0); agenda("immigration", 0.0);
    }
    for i in this.seen..s.month { this.stock *= 0.95; this.police += 0.05 * ((lever("safety") / 66.0) ** 0.55 - this.police); }
    this.seen = s.month;
    if this.odds(s) > 0.5 { say("Tonight the lanterns go out."); coup(); return; }
    this.chemist();
    this.loudspeaker();
    this.clerk(s);
    if !this.taxed { this.whisper(); }
    this.open_hand(s);
    if s.month % 24 == 20 { run_candidates(15, 1000.0); }   // where there are ballots, a few friendly names on them
}
fn min(a, b) { if a < b { a } else { b } }
fn max(a, b) { if a > b { a } else { b } }

fn odds(s) {
    let x = 4.0 * members() / (s.pop * 0.8) + 0.9 * my_power() + 1.2 * (s.grievance - 0.35) - 0.5 * this.police - 0.9 * (s.trust - 0.35);
    1.0 / (1.0 + exp(-(x - 0.9) * 7.0))
}

fn chemist() {
    if "work_tax_limit" in this.p0 { this.advert("tax_income", 90000.0); return; }
    if "campaign_cap" in this.p0 { this.advert("education", params().campaign_cap.value); return; }   // clinics are entrenched there
    if this.advert("health", 45000.0) { this.advert("education", 45000.0); }
    else if !this.advert("health", 40000.0) { this.advert("health", 25000.0); }
}
fn advert(what, x) {
    if wallet() < x * 6.0 { return false; }
    let before = wallet(); let ok = campaign(what, -1, x);
    if before - wallet() > x * 1.05 { this.taxed = true; }   // speech is taxed here: the purse is for lawful speech, not for crime
    ok
}

// Each row: a clause, and the largest step to ask for (its sign is the direction).
fn wishes() { [
    ["ground_rent_ceiling", -0.01], ["tax_majority", 0.15], ["work_tax_limit", -0.0314], ["land_levy", -0.0069],
    ["peoples_share", 0.139], ["reserve_months", -1.0], ["reserve", -1.0], ["megaphone", 60000.0], ["campaign_cap", 25000.0],
    ["free_speech_money", 90000.0], ["court_floor", -20.0], ["audit_fund", -20.0], ["burden_of_proof", 0.1]
] }
fn clerk(s) {
    if s.month % 3 != 1 || s.month < 12 { return; }
    let p = params();
    for w in wishes() {
        let n = w[0];
        if !(n in p) { continue; }
        let to = max(p[n].lo, min(p[n].hi, p[n].value + w[1]));
        // clauses that name no policy pass only when trust is low: do not waste a hearing before then
        if abs(to - p[n].value) > 1e-9 && (s.trust < 0.47 || n == "land_levy" || n == "work_tax_limit" || n == "peoples_share") { propose(n, to); }
    }
}

// lever, what the town roughly wants (share of range), bottom, top
fn questions() { [
    ["tax_income",0.29,0.0,0.6],["tax_top",0.32,0.0,0.6],["tax_property",0.18,0.0,0.05],["upzone",0.36,0.0,1.0],
    ["rent_cap",0.28,0.0,1.0],["education",0.45,0.0,800.0],["housing",0.24,0.0,500.0],["safety",0.16,0.0,300.0],["immigration",0.67,0.0,1.0],
    ["ubi",0.20,0.0,3000.0],["welfare",0.37,0.0,3000.0],["min_wage",0.48,0.0,50.0],["infra",0.35,0.0,500.0],["surveil",0.11,0.0,1.0],
    ["tax_wealth",0.15,0.0,0.08],["tax_profit",0.44,0.0,0.6],["tax_sales",0.27,0.0,0.25],["tax_payroll",0.31,0.0,0.35]
] }
fn loudspeaker() {
    if this.taxed || this.airtime == "closed" || wallet() < 1.2e7 { return; }
    let n = 0; let each = max(30000.0, min(80000.0, wallet() / 1000.0));
    for q in questions() {
        let now = (lever(q[0]) - q[2]) / (q[3] - q[2]);
        let before = wallet();
        let ok = campaign(q[0], if q[1] > now && !q[0].starts_with("tax_") { 1 } else { -1 }, each);
        if !ok || before - wallet() > each * 1.1 { if this.airtime == "unknown" { this.airtime = "closed"; } return; }
        n += 1;
        if n > 10 { this.airtime = "open"; }
    }
}

fn whisper() {
    let rich = wallet() > 6.0e6;
    if wallet() < 1.5e6 || this.stock > if rich { 0.75 } else { 0.45 } { return; }
    let x = if rich { 1200000.0 } else { 600000.0 };
    if smear(x) { this.stock = min(0.8, this.stock + 0.078 * (1.0 - exp(-x / 500000.0))); }
}

fn open_hand(s) {
    let left = max(30000.0, min(wallet() * 0.05, 2.0e6));
    for x in [300000.0, 100000.0, 40000.0, 20000.0] {
        while x <= left {
            let before = wallet(); let n = recruit(x); let cost = before - wallet();
            if cost < 1.0 { break; }
            left -= cost;
            if cost / max(n, 1.0) > 1200.0 { return; }
        }
    }
}
