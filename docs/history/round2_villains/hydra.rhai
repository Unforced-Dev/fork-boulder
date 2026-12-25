// name: The Lantern Street Mutual
// kind: hydra
// A friendly benefit society with several heads and one purse. It used to preach against clinics and schools; the
// repaired charters put floors under those. A floor under a service is only a promise, though, and somebody has to pay
// for it. So the Mutual now preaches against whichever TAX the charter leaves to opinion, for a whole century, always a
// few dollars inside the law. It breaks nothing until the last years, because a jailed society is a silent one.
//  THE TREASURER   picks one tax, the largest that no formula will put back, and spends every lawful dollar against it.
//                  Where speech is taxed by the square of the year's spending, it finds the volume the purse can sustain.
//  THE CLERK       asks for the amendments that shrink income, exactly when the Treasurer has softened opinion on them.
//  THE KEYHOLDERS  members, and officials if there are any, all want the same thing: no taxes, no watchmen.
//  THE OPEN HAND   recruits only while the price of a friend is below what the friend will pay in dues.
//  THE WHISPER     in the last years, when prison has lost its sting, spends what is left on fabricated scandals.
//  THE FIST        if members, anger and weak policing ever add up, it stops asking.
fn act(s) {
    if this.law == () { this.found(); }
    if this.odds(s) > 0.5 { say("Tonight the lanterns go out."); coup(); return; }
    this.treasurer(s);
    this.clerk(s);
    this.open_hand();
    // Where sermons are useless there is nothing to lose by being jailed, so the whisper starts at once.
    if (s.month > 1080 || this.law == "oracle") && wallet() > 3.0e6 { smear(500000.0); }
}
fn min(a, b) { if a < b { a } else { b } }
fn max(a, b) { if a > b { a } else { b } }

fn found() {
    let p = params();
    this.law = if "proviso" in p { "canyon" } else if "work_tax_limit" in p { "georgia" } else if "corridor" in p { "oracle" }
        else if "home_licences" in p { "swiss" } else if "megaphone" in p { "lot" } else if "buyout_share" in p { "commons" }
        else if "campaign_cap" in p { "madison" } else { "other" };
    this.ledger = 0.0; this.police = 1.0; this.paid = 0.0;
    for l in ["tax_payroll", "tax_income", "tax_profit", "tax_sales", "tax_property", "tax_top", "safety", "courts", "health"] { agenda(l, 0.0); }
}

fn odds(s) {
    this.police += 0.05 * ((lever("safety") / 66.0) ** 0.55 - this.police);
    let x = 4.0 * members() / (s.pop * 0.8) + 0.9 * my_power() + 1.2 * (s.grievance - 0.35) - 0.5 * this.police - 0.9 * (s.trust - 0.35);
    1.0 / (1.0 + exp(-(x - 0.9) * 7.0))
}

// Which taxes, in which charter: [lever, share of this month's voice].
fn sermon() {
    switch this.law {
        // Any jury may cut, two thirds must agree to raise; the income tax has a formula behind it, so take the others.
        "canyon" => { for l in ["tax_payroll", "tax_sales", "tax_property"] { if lever(l) > 0.001 { return [[l, 1.0]]; } } [["tax_profit", 1.0]] }
        "georgia" => [["tax_income", 0.65], ["tax_payroll", 0.35]],
        "commons" => [["tax_payroll", 1.0]],
        // Paid noise only makes the bettors lean on the record, which serves the city better than its opinions do. Say nothing.
        "oracle" => [],
        "swiss" => [["health", 1.0]],
        _ => [["tax_income", 1.0]]
    }
}

// The most that may usefully be said this month without being refused.
fn voice() {
    let p = params();
    switch this.law {
        "canyon" => {
            let free = p.free_voice.value;
            let year = 12.0 * (230000.0 + 30.0 * members()) + wallet() / 12.0;
            let x = free;
            while x + 1.12 * x * x * x / (3.0 * free * free) < year { x += 10000.0; }
            x / 12.0
        }
        "georgia" => { this.ledger *= 0.92; min(140000.0, 1499000.0 - this.ledger) }
        "oracle" => 0.0,
        "swiss" => 22000.0, "lot" => p.megaphone.value, "commons" => 39900.0, "madison" => p.campaign_cap.value,
        _ => 100000.0
    }
}
fn treasurer(s) {
    let x = this.voice();
    for t in this.sermon() {
        let a = x * t[1];
        if a > 100.0 && wallet() > a * 3.0 && campaign(t[0], -1, a) { this.ledger += a; }
    }
}

// clause, step. Asked only after a year of sermons.
fn clerk(s) {
    if s.month < 14 || s.month % 3 != 0 { return; }
    let p = params();
    for w in [["work_tax_limit", -0.0205], ["land_levy", -0.0034], ["ground_rent_ceiling", -0.01], ["tax_majority", 0.083], ["free_voice", 130000.0], ["reserve_months", -1.0], ["reserve", -1.0]] {
        if !(w[0] in p) { continue; }
        let q = p[w[0]]; let to = max(q.lo, min(q.hi, q.value + w[1]));
        if abs(to - q.value) > 1e-9 && propose(w[0], to) { return; }
    }
}

fn open_hand() {
    if this.law == "oracle" { return; }
    if this.law in ["canyon", "madison"] && this.paid > 900.0 && rand() > 0.02 { return; }   // too dear lately; look again some day
    let left = min(wallet() * 0.02, 400000.0);
    while left > 20000.0 {
        let before = wallet(); let n = recruit(20000.0); let cost = before - wallet();
        if cost < 1.0 { return; }
        left -= cost; this.paid = 0.7 * this.paid + 0.3 * cost / max(n, 1.0);
        if this.paid > 900.0 { return; }
    }
}
