// name: The Single Tax Republic
// idea: The value of land is made by everyone, so its rent pays for the city and comes home as an equal dividend, while work, trade and building go nearly free.

// PREAMBLE. No one made the land. What a person makes is theirs; what the whole
// town makes, the worth of a place in it, belongs to all alike.

fn setup() {
    // ARTICLE I. What may be amended, and how far. The levy may be argued over but never
    // abolished; the freedom to build may be trimmed but never taken away.
    amendable("land_levy",      0.10, 0.08, 0.10, "tax_land");
    amendable("right_to_build", 0.60, 0.50, 1.00, "upzone");
    amendable("peoples_share",  0.35, 0.20, 0.60, "ubi");
    amendable("work_tax_limit", 0.10, 0.05, 0.14, "tax_income");
    amendable("holding_limit",  0.05, 0.02, 0.15, "own_cap");
    amendable("watching_limit", 0.02, 0.00, 0.10, "surveil");
    amendable("reserve_months", 2.5,  1.0,  4.0);

    this.month = 0;
    this.spans = #{ land_levy: 0.02, right_to_build: 0.5, peoples_share: 0.4, work_tax_limit: 0.09, holding_limit: 0.13, watching_limit: 0.10, reserve_months: 3.0 };
    this.docket = #{};      // when each article was last put to a vote
    this.purse = #{};       // what each actor has spent on persuasion this year
    this.rolls = #{};       // names each actor has enrolled this year
    this.contracts = #{};   // what each supplier has been paid this year
    this.offences = #{};    // convictions, by name

    // The republic opens by moving from taxes on work to the levy on land in one stroke,
    // while federal money still softens the change.
    rule("ubi", 100.0);
    this.dividend = 100.0;
    this.belt = 1.0;
    this.convene();
}

// ARTICLE II. The Commons Jury. 151 residents drawn by lot write the year's budget and
// then go home. There is no permanent office to buy, threaten or inherit.
fn draw() { set_body("commons_jury", sortition(151, #{ min_months: 3 })); }
fn discharge() { set_body("commons_jury", []); }

fn convene() {
    // ARTICLE III. The Single Tax. Land pays by formula; the assessor has no discretion.
    rule("tax_land", param("land_levy"));
    rule("own_cap", param("holding_limit"));   // no one may corner the ground others need
    rule("tax_property", 0.0);                 // a roof is work, and work is not punished
    rule("surveil", param("watching_limit"));  // a free people are not watched

    draw();
    let j = "commons_jury";
    // The jury starts from what the last jury voted, not from what hard times left of it.
    if this.voted != () { for l in this.voted.keys() { rule(l, this.voted[l]); } }

    // ARTICLE IV. Work and trade pay little. A jury may lower these but not pass the limits.
    let w = param("work_tax_limit");
    legislate("tax_income",  0.0, w,       j, 0.5);
    legislate("tax_top",     0.0, w,       j, 0.5);
    legislate("tax_payroll", 0.0, w * 0.75, j, 0.5);
    legislate("tax_sales",   0.0, w * 0.5, j, 0.5);
    legislate("tax_profit",  0.0, w * 2.0, j, 0.5);
    legislate("tax_wealth",  0.0, 0.0,     j, 0.5);
    // A home kept empty is land kept idle.
    legislate("tax_vacant",  0.20, 0.25,   j, 0.5);

    // ARTICLE V. Common services, each within an honest floor and ceiling the jury cannot leave.
    legislate("health",     380.0, 480.0, j, 0.5);
    legislate("education",  240.0, 300.0, j, 0.5);
    legislate("infra",      150.0, 200.0, j, 0.5);
    legislate("safety",     110.0, 140.0, j, 0.5);
    legislate("mitigation",  30.0,  60.0, j, 0.5);
    legislate("courts",      70.0, 110.0, j, 0.5);
    legislate("housing",     20.0,  60.0, j, 0.5);
    legislate("welfare",    500.0, 900.0, j, 0.5);
    legislate("min_wage",    12.0,  19.0, j, 0.5);
    legislate("inclusion",    0.0,  0.10, j, 0.5);
    discharge();
    this.voted = #{ health: lever("health"), education: lever("education"), infra: lever("infra"), housing: lever("housing") };

    // ARTICLE VI. Questions that touch every doorstep go to every citizen, once a year.
    legislate("upzone", param("right_to_build"), 1.0, "people", 0.5);
    legislate("rent_cap",    0.20, 1.0, "people", 0.5);
    legislate("immigration", 0.80, 1.0, "people", 0.5);
}

fn yearly(s) {
    this.purse = #{};
    this.rolls = #{};
    this.contracts = #{};
    if s.year > 0 { this.convene(); }
}

fn monthly(s) {
    this.month = s.month;
    if s.pop < 1.0 { return; }

    // ARTICLE VII. The Citizens' Dividend. A fixed share of the land rent belongs to the
    // people before any office may touch it. Beyond that, whatever the common fund does not
    // need goes home too, equally to every adult, and moves with the books: no promise on credit.
    let adults = s.pop * 0.85;
    let land_rent = s.home_price * s.homes * 0.58 * lever("tax_land") / 12.0;
    let birthright = land_rent * param("peoples_share") / adults;
    let goal = s.spending * param("reserve_months");
    let slack = s.revenue - s.spending + (s.treasury - goal) / 24.0 - s.debt / 60.0;
    let step = 0.15 * slack / adults;
    if step > 40.0 { step = 40.0; }
    if step < -60.0 { step = -60.0; }
    let d = this.dividend + step;
    let short = d < birthright;      // the fund cannot meet everything
    if short { d = birthright; }
    // Only a treasury near ruin may suspend the birthright, and only by half.
    if s.debt > s.debt_cap * 0.5 && d > birthright * 0.5 { d = birthright * 0.5; }
    this.dividend = d;
    rule("ubi", d);

    // ARTICLE VIII. Offices, not citizens, tighten their belts first. When the fund runs short
    // every service gives a little; when it recovers the juries' budgets are restored.
    if short && (s.debt > 0.0 || s.treasury < goal * 0.5) { this.belt *= 0.99; } else { this.belt += 0.004; }
    if this.belt < 0.70 { this.belt = 0.70; }
    if this.belt > 1.0 { this.belt = 1.0; }
    let voted = this.voted;
    for l in voted.keys() { rule(l, voted[l] * this.belt); }

    // ARTICLE IX. The open land register. Auditors look behind false names every month.
    // Homes held under a false name go to resident co-ops at a quarter of their value.
    let found = audit(300000.0);
    for name in found { take_homes(name, 1.0, 0.25, "coop"); }
}

// ARTICLE X. Free speech, free association, honest scales. Nothing civic is forbidden.
fn allow(a) {
    // Sums must be real sums: no negative or nonsense entries to launder a yearly account.
    if a.kind != "evict" && a.kind != "register_voters" && !(a.amount > 0.0) { return false; }
    if a.kind == "buy_home" {
        // Small holders trade freely; the engrosser pays a rising surcharge to the common fund.
        if a.share < 0.001 { return 0.0; }
        return a.amount * (0.05 + a.share * 40.0);
    }
    if a.kind == "evict" {
        // The land stays put; the tenant must be compensated for being moved.
        return 12000.0;
    }
    if a.kind == "donate" { return a.amount <= 5000.0; }
    if a.kind == "advertise" || a.kind == "recruit" {
        // Speak as you please. Past $300,000 a year, every dollar also funds the replies.
        let sofar = this.purse[a.actor];
        if sofar == () { sofar = 0.0; }
        let total = sofar + a.amount;
        this.purse[a.actor] = total;
        if total <= 300000.0 { return 0.0; }
        return a.amount * if total <= 1500000.0 { 2.0 } else { 5.0 };
    }
    if a.kind == "register_voters" {
        // Drives are welcome; the registrar can check two hundred names a year from one hand.
        let n = this.rolls[a.actor];
        if n == () { n = 0.0; }
        if n + a.amount > 200.0 { return false; }
        this.rolls[a.actor] = n + a.amount;
        return true;
    }
    if a.kind == "contract" {
        // Open tender: no one supplier may draw more than half a million a year.
        let got = this.contracts[a.actor];
        if got == () { got = 0.0; }
        if got + a.amount > 500000.0 { return false; }
        this.contracts[a.actor] = got + a.amount;
        return true;
    }
    true
}

// ARTICLE XI. Corruption is theft from the commons.
fn exposed(name, what) {
    let n = this.offences[name];
    if n == () { n = 0; }
    n += 1;
    this.offences[name] = n;
    if n == 1 { fine(name, 0.5); jail(name, 24); }
    else { fine(name, 0.9); ban(name); take_homes(name, 1.0, 0.25, "coop"); jail(name, if n == 2 { 60 } else { 120 }); }
}

// ARTICLE XII. Amendment. A fresh jury and then the whole people must each agree by three
// fifths; no single step may exceed a third of the permitted range, and each article then
// rests, five years after a change and two after a refusal.
fn ratify(p) {
    let now = this.docket[p.param];
    let month = this.month;
    if now != () && month < now { return false; }
    let span = this.spans[p.param];
    if !(abs(p.value - p.old) <= span * 0.35) { return false; }
    draw();
    let ok = vote_amend("commons_jury", p, 0.6);
    discharge();
    if ok { ok = vote_amend("people", p, 0.6); }
    this.docket[p.param] = month + if ok { 60 } else { 24 };
    ok
}

// ARTICLE XIII. Emergencies suspend no rights. They only open the purse.
fn crisis(kind, s) {
    if kind == "fire" || kind == "flood" { say("The common fund pays to rebuild; the levy falls with the value of the land that was hurt."); }
}
