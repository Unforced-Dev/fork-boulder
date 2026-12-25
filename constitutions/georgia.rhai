// name: The Single Tax Republic
// idea: The value of land is made by everyone, so its rent pays for the city and comes home as an equal dividend, while work, trade and building go nearly free.

// PREAMBLE. No one made the land. What a person makes is theirs; what the whole
// town makes, the worth of a place in it, belongs to all alike.
// Second convention: a promise the fund cannot keep is no gift. The land still pays first and the
// people are still paid first, but the books must now balance in bad years as well as good ones.
// Last convention: land can lose its worth and a town can lose heart with money still in the bank. So a
// second pillar stands behind the levy, and the reserve is spent on people while spending can still help.

fn setup() {
    // ARTICLE I. What may be amended, and how far. The levy may be argued over but never abolished;
    // the freedom to build may be trimmed but never taken away. The ranges are narrow enough that
    // the worst permitted combination can still pay its bills.
    this.charter = #{
        land_levy:      [0.10, 0.09, 0.10, "tax_land"],
        right_to_build: [0.60, 0.50, 1.00, "upzone"],
        peoples_share:  [0.35, 0.25, 0.45, "ubi"],
        work_tax_limit: [0.10, 0.08, 0.14, "tax_income"],
        holding_limit:  [0.05, 0.02, 0.10, "own_cap"],
        watching_limit: [0.02, 0.00, 0.04, "surveil"],
        reserve_months: [2.5,  2.0,  4.0,  ""]
    };
    this.month = 0;
    this.docket = #{};      // when each article may next be put to a vote
    this.passed = #{};      // when each article was last amended
    this.next_vote = 0;     // the month from which any amendment at all may be heard
    this.sound = true;      // are the books in order?
    this.purse = #{};       // what each actor has lately spent on persuasion
    this.rolls = #{};       // names each actor has enrolled this year
    this.contracts = #{};   // what each supplier has been paid this year
    this.offences = #{};    // convictions, by name
    for a in this.charter.keys() { this.restore(a); }

    // The republic opens by moving from taxes on work to the levy on land in one stroke,
    // while federal money still softens the change.
    rule("ubi", 100.0);
    this.dividend = 100.0;
    this.strain = 0.0;      // how hard the times are: 0 easy, 3 ruinous (Article VIII)
    this.income = 0.0;      // smoothed monthly revenue
    this.strained = false;
    this.hurt = 0.0;        // how badly the town is hurting: 0 not, 1 gravely (Article XIII)
    this.relief = 0.0;      // what relief adds to each adult's dividend
    this.usual = 0.74;      // how life usually is here, over ten years
    this.alarm = -1;        // the month until which the purse stands open after a calamity
    this.quarantine_ends = -1; // when the city line reopens after an epidemic
    this.convene();
}

// Put an article back to its founding text.
fn restore(a) {
    let c = this.charter[a];
    if c[3] == "" { amendable(a, c[0], c[1], c[2]); } else { amendable(a, c[0], c[1], c[2], c[3]); }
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

    draw();
    let j = "commons_jury";
    // The jury starts from what the last jury voted, not from what hard times left of it.
    if this.voted != () { for l in this.voted.keys() { rule(l, this.voted[l]); } }
    // A free people are barely watched: the jury may choose less than the limit, never more.
    legislate("surveil", 0.0, param("watching_limit"), j, 0.5);

    // ARTICLE IV. Work and trade pay little: no more than the limit, and no less than half of it,
    // so that no campaign can talk a jury into living on nothing.
    let w = param("work_tax_limit");
    legislate("tax_income",  w * 0.5,   w,        j, 0.5);
    legislate("tax_top",     w * 0.5,   w,        j, 0.5);
    legislate("tax_payroll", w * 0.375, w * 0.75, j, 0.5);
    legislate("tax_sales",   w * 0.25,  w * 0.5,  j, 0.5);
    legislate("tax_profit",  w,         w * 2.0,  j, 0.5);
    legislate("tax_wealth",  0.0, 0.0,     j, 0.5);
    // A home kept empty is land kept idle.
    legislate("tax_vacant",  0.20, 0.25,   j, 0.5);

    // ARTICLE V. Common services, each within an honest floor and ceiling the jury cannot leave.
    legislate("health",     420.0, 580.0, j, 0.5);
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
    this.voted = #{};
    for l in ["health", "education", "infra", "housing", "tax_income", "tax_top", "tax_payroll", "tax_profit", "tax_sales"] { this.voted[l] = lever(l); }

    // ARTICLE VI. Questions that touch every doorstep go to every citizen, once a year.
    legislate("upzone", param("right_to_build"), 1.0, "people", 0.5);
    legislate("rent_cap",    0.20, 1.0, "people", 0.5);
    legislate("immigration", 0.80, 1.0, "people", 0.5);
}

fn yearly(s) {
    this.rolls = #{};
    this.contracts = #{};
    // Every amendment lapses after ten years unless it is won again (Article XII).
    for a in this.passed.keys() {
        if this.passed[a] >= 0 && s.month - this.passed[a] >= 120 { this.restore(a); this.passed[a] = -1; }
    }
    if s.year > 0 { this.convene(); this.tighten(); }
}

fn monthly(s) {
    this.month = s.month;
    for a in this.purse.keys() { this.purse[a] *= 0.92; }   // old spending is slowly forgotten
    if s.pop < 1.0 { return; }

    // ARTICLE VII. The Citizens' Dividend. A fixed share of the land rent, the birthright, belongs
    // to the people. Beyond that, whatever the common fund does not need goes home too, equally to
    // every adult, and moves with the books: no promise on credit.
    let adults = s.pop * 0.85;
    let land_rent = s.home_price * s.homes * 0.58 * lever("tax_land") / 12.0;
    this.birthright = land_rent * param("peoples_share") / adults;

    // The books are kept against what was promised, not against what a creditor let us pay.
    let promised = 630.0 + 1.05 * (lever("health") + lever("education") + lever("infra") + lever("housing") + lever("safety") + lever("mitigation") + lever("courts"));
    promised = promised * s.pop + this.dividend * adults + s.debt * 0.005;
    this.income = if s.month < 2 { promised } else { this.income + 0.25 * (s.revenue - this.income) };
    let goal = promised * param("reserve_months");
    // What is left each month after refilling the reserve over two years and repaying debt over three.
    let slack = (this.income - promised + (s.treasury - goal) / 24.0 - s.debt / 36.0) / s.pop;
    this.sound = s.debt <= 0.0 && s.treasury > goal * 0.4;

    // ARTICLE VIII. The order of sacrifice. Hard times are met in a fixed order, a little each month,
    // and undone in reverse. First the extra dividend shrinks. Then (strain 0 to 0.5) work answers the Common
    // Call, a little more tax for as long as the strain lasts. Then (0.5 to 1) offices tighten to their
    // floors. Then (1 to 2) the birthright gives way, never below two fifths, while the Second Pillar
    // takes the weight the land can no longer bear. Last (2 to 3) offices go below their floors.
    if this.strain > 0.0 || (slack < 0.0 && this.dividend <= this.birthright) {
        let turn = -slack / 1000.0;
        if turn > 0.20 { turn = 0.20; }
        if turn < -0.05 { turn = -0.05; }
        // The reserve exists to be used: until most of it is gone, strain stops at 1; and while the town
        // is hurting and the fund is sound, no further sacrifice is asked of anyone.
        let most = if !this.sound { 3.0 } else if this.hurt > 0.4 { this.strain } else { 1.0 };
        if this.strain + turn > most && turn > 0.0 { turn = if this.strain < most { most - this.strain } else { 0.0 }; }
        this.strain += turn;
        if this.strain < 0.0 { this.strain = 0.0; }
        if this.strain > 3.0 { this.strain = 3.0; }
        this.dividend = this.birthright * (1.0 - 0.6 * stage(this.strain, 1.0));
    } else {
        let step = 0.15 * slack * s.pop / adults;
        if step > 40.0 { step = 40.0; }
        if step < -60.0 { step = -60.0; }
        this.dividend += step;
        if this.dividend < this.birthright { this.dividend = this.birthright; }
    }
    // ARTICLE XIII, applied: relief goes out on top of the dividend.
    this.feel(s, promised);
    rule("ubi", this.dividend + this.relief);
    this.tighten();

    // ARTICLE IX. The open land register. Auditors look behind false names every month.
    // Homes held under a false name go to resident co-ops at a quarter of their value.
    let found = audit(300000.0);
    for name in found { take_homes(name, 1.0, 0.25, "coop"); }
}

fn stage(x, from) { if x <= from { 0.0 } else if x >= from + 1.0 { 1.0 } else { x - from } }

// Apply Article VIII to the jury's budget. In easy times the jury's own figures simply stand.
fn tighten() {
    if this.strain <= 0.0 && this.hurt <= 0.0 && !this.strained { return; }
    this.strained = this.strain > 0.0 || this.hurt > 0.0;
    let first = stage(this.strain * 2.0, 1.0);
    let second = stage(this.strain * 2.0, 0.0);
    let last = stage(this.strain, 2.0);
    let floors = #{ health: 420.0, education: 240.0, infra: 150.0, housing: 20.0 };
    for l in floors.keys() {
        let v = this.voted[l];
        rule(l, (v + (floors[l] - v) * first) * (1.0 - 0.3 * last));
    }
    // Relief for the clinics (Article XIII).
    if this.hurt > 0.0 { rule("health", lever("health") + 170.0 * this.hurt); }
    // The Common Call: hard ceilings on what work can ever be asked, and only while the strain lasts.
    let ceiling = #{ tax_income: 0.16, tax_top: 0.18, tax_payroll: 0.11, tax_profit: 0.26 };
    for l in ceiling.keys() {
        let v = this.voted[l];
        if ceiling[l] > v { rule(l, v + (ceiling[l] - v) * second); }
    }
    // The Second Pillar. If the worth of land itself fails, the levy fails with it. Then incomes and
    // spending carry the city, under hard ceilings, and lay the burden down as the books recover.
    // Wages at the firm and the building of homes are still spared, so that work can come back.
    let pillar = stage(this.strain, 1.0);
    rule("tax_sales", this.voted["tax_sales"]);
    if pillar > 0.0 {
        let deep = #{ tax_income: 0.30, tax_top: 0.30, tax_sales: 0.12 };
        for l in deep.keys() { let v = lever(l); if deep[l] > v { rule(l, v + (deep[l] - v) * pillar); } }
    }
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
        // Speak as you please. Past $300,000 (about a year of spending is remembered), every dollar also funds the replies, and past
        // $1,500,000 one purse has had its say. Volunteers and their free speech are never counted.
        let sofar = this.purse[a.actor];
        if sofar == () { sofar = 0.0; }
        let total = sofar + a.amount;
        if total > 1500000.0 { return false; }
        this.purse[a.actor] = total;
        return if total <= 300000.0 { 0.0 } else { a.amount * 2.0 };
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
// fifths. No single step may exceed a third of the permitted range. One article is heard at a time,
// one hearing every six months, and each article then rests, five years after a change and two after a refusal.
// What passes lapses after ten years. And no one may vote the fund poorer while it is already short.
fn ratify(p) {
    let month = this.month;
    let rest = this.docket[p.param];
    if month < this.next_vote || (rest != () && month < rest) { return false; }
    let c = this.charter[p.param];
    if !(abs(p.value - p.old) <= (c[2] - c[1]) * 0.35) { return false; }
    let poorer = if p.param == "peoples_share" { p.value > p.old } else { p.value < p.old };
    if poorer && !this.sound && p.param in ["land_levy", "work_tax_limit", "reserve_months", "peoples_share"] { return false; }
    draw();
    let ok = vote_amend("commons_jury", p, 0.6);
    discharge();
    if ok { ok = vote_amend("people", p, 0.6); }
    this.next_vote = month + 6;
    this.docket[p.param] = month + if ok { 60 } else { 24 };
    if ok { this.passed[p.param] = month; }
    ok
}

// ARTICLE XIII. Relief. A calamity opens the purse, whatever its name. The town's own distress is the
// signal: grievance above the ordinary, or life clearly worse than its ten-year usual. While it lasts,
// the reserve pays every adult a relief on top of the dividend and staffs the clinics; it stops when
// the distress passes, or when only a last month's money is left. It is never paid on credit.
fn feel(s, promised) {
    this.usual += (s.wellbeing - this.usual) / 120.0;
    let pain = (s.grievance - 0.34) / 0.20;
    let fall = (this.usual - s.wellbeing) / 0.10 - 0.2;
    if this.month > 24 && fall > pain { pain = fall; }
    if this.month < this.alarm && pain < 0.3 { pain = 0.3; }   // after any calamity, help comes first
    let spare = s.treasury - promised;
    if pain < 0.0 || spare <= 0.0 || s.debt > 0.0 { pain = 0.0; }
    if pain > 1.0 { pain = 1.0; }
    this.hurt += 0.3 * (pain - this.hurt);
    if this.hurt < 0.02 { this.hurt = 0.0; }
    // Mild distress draws a few hundredths of the spare reserve a month; grave distress an eighth.
    this.relief = if spare > 0.0 { this.hurt * (0.04 + 0.08 * this.hurt) * spare / (s.pop * 0.85) } else { 0.0 };
    if this.relief > 800.0 { this.relief = 800.0; }
    if this.month == this.quarantine_ends { quarantine(false); }
}

fn crisis(kind, s) {
    this.alarm = s.month + 7;
    // Contagion is the one harm neighbours pass to each other. The city line closes to infection for
    // fourteen months after the latest outbreak, then opens by itself; no officer may extend it.
    if kind == "plague" { quarantine(true); this.quarantine_ends = s.month + 14; }
    say("The common fund stands open to everyone who is hurt.");
}
