// name: The Commonwealth of Boulder Creek
// idea: Land, homes and public power are held in common: ground rent is shared equally, tenants may buy out their landlords, and every resource is governed by yearly councils of the people who depend on it.

// PREAMBLE. We hold that concentrated ownership is the root failure: whoever owns the ground,
// the homes and the work soon owns the government. So we divide ownership among residents and
// divide power among those who live with its results. We do not trust ourselves to stay virtuous;
// we trust short terms, watchful neighbours and narrow bounds.

// ARTICLE I. FOUNDING. The figures below may be amended (Article IX), but only inside these limits,
// so that no angry year can sell the commons and no zealous year can wreck the town.
fn setup() {
    amendable("land_levy", 0.08, 0.065, 0.095, "tax_land");     // share of land value returned to all each year
    amendable("holding_limit", 0.03, 0.01, 0.10, "own_cap");    // most any one landlord may hold (x10% of homes)
    amendable("reserve_months", 4.0, 3.0, 8.0);                 // months of spending kept against hard times
    amendable("buyout_share", 0.03, 0.01, 0.06);                // share of the treasury used monthly to buy out landlords
    amendable("assembly_seats", 150.0, 100.0, 250.0);           // size of the Commons Assembly
    this.purse = #{};       // what each organisation has spent on persuasion this month
    this.sponsored = 0;     // outside nominations made this year
    this.slates = #{};      // and by whom
    this.strikes = #{};     // how often each wrongdoer has been caught
    this.plague_until = -1;
    this.pop = 100000.0;
    convene(150);
}

// ARTICLE II. THE COUNCILS. Those who depend on a thing govern it. Tenants elect the Tenants' Union,
// people with jobs elect the Workers' Council. The Creek Moot (land, water, streets) and the Commons
// Assembly (everything shared by all) are drawn by lot, because a lottery cannot be bought, and because
// governing in turn is the school of a co-operative. Everyone serves one year.
fn convene(seats) {
    set_body("tenants_union", elect(25, "proportional", #{ who: "renters", min_months: 3, spend_cap: 5000.0 }));
    set_body("workers_council", elect(25, "proportional", #{ who: "workers", min_months: 3, spend_cap: 5000.0 }));
    set_body("creek_moot", sortition(75, #{ min_months: 3 }));
    set_body("commons_assembly", sortition(seats, #{ min_months: 3 }));
    set_body("auditors", sortition(25, #{ min_months: 3 }));
}

fn yearly(s) {
    if s.year > 0 { convene(param("assembly_seats").to_int()); }
    this.sponsored = 0;
    this.slates = #{};
}

// ARTICLES III to VI. THE SPRING SESSION. Each council first hears its neighbours, then makes law for its own
// resource, by majority, inside bounds that leave every other council room to do its work.
fn spring_session() {
    // ARTICLE III. HOMES are governed by tenants: they are to be lived in, not collected.
    let t = "tenants_union";
    legislate("rent_cap", 0.02, 0.15, t, 0.5);
    legislate("housing", 60.0, 250.0, t, 0.5);
    legislate("tax_vacant", 0.03, 0.15, t, 0.5);
    legislate("inclusion", 0.15, 0.40, t, 0.5);

    // ARTICLE IV. WORK is governed by those who do it, within limits that keep workshops open.
    let w = "workers_council";
    legislate("min_wage", 14.0, 22.0, w, 0.5);
    legislate("tax_profit", 0.10, 0.28, w, 0.5);
    legislate("tax_payroll", 0.04, 0.18, w, 0.5);

    // ARTICLE V. THE CREEK, THE GROUND AND THE GATE. Neighbours decide how densely to build, how to
    // guard against fire and flood, and how widely to open the door. The door may never be shut.
    let c = "creek_moot";
    legislate("mitigation", 25.0, 80.0, c, 0.5);
    legislate("infra", 140.0, 260.0, c, 0.5);
    legislate("upzone", 0.20, 0.60, c, 0.5);
    legislate("immigration", 0.45, 1.0, c, 0.5);

    // ARTICLE VI. CARE AND THE COMMON PURSE belong to the whole Assembly. Care has a floor. Courts have
    // a floor, so watchers are never starved. Watching of private life has a low ceiling.
    let a = "commons_assembly";
    legislate("education", 240.0, 420.0, a, 0.5);
    legislate("health", 300.0, 600.0, a, 0.5);
    legislate("welfare", 600.0, 1500.0, a, 0.5);
    legislate("safety", 55.0, 130.0, a, 0.5);
    legislate("courts", 40.0, 90.0, a, 0.5);
    legislate("surveil", 0.0, 0.02, a, 0.5);
    legislate("tax_income", 0.08, 0.22, a, 0.5);
    legislate("tax_top", 0.05, 0.25, a, 0.5);
    legislate("tax_wealth", 0.0, 0.03, a, 0.5);
    legislate("tax_property", 0.0, 0.008, a, 0.5);
    legislate("tax_sales", 0.02, 0.09, a, 0.5);
}

fn monthly(s) {
    if s.month % 12 == 3 { spring_session(); }     // councils sit in January, listen, and make law in April
    this.purse = #{};
    this.pop = s.pop;

    // ARTICLE VII. THE LAND IS THE COMMON INHERITANCE. Its rent is collected by fixed rule and, after
    // services are paid and the reserve is kept, handed back to every adult alike. The share falls
    // before any service does, so every resident has reason to watch the books.
    rule("tax_land", param("land_levy"));
    rule("own_cap", param("holding_limit"));
    let adults = s.pop * 0.84 + 1.0;
    let spare = (s.revenue - s.spending) * 0.2;
    let reserve_gap = (s.treasury - s.debt - param("reserve_months") * s.spending) / 12.0;
    let step = (spare + reserve_gap * 0.2) / adults;
    if step > 50.0 { step = 50.0; }
    if step < -100.0 { step = -100.0; }
    let share = lever("ubi") + step;
    if share < 0.0 { share = 0.0; }
    if share > 1500.0 { share = 1500.0; }
    rule("ubi", share);

    // Hard times are shared too. If the town is a quarter of the way to its credit limit, incomes bear a little
    // more and every service gives up a little, month by month, until the councils meet again.
    if s.debt > s.debt_cap * 0.25 {
        if lever("tax_income") < 0.30 { rule("tax_income", lever("tax_income") + 0.01); }
        for l in ["education", "health", "infra", "housing", "welfare", "safety"] { rule(l, lever(l) * 0.98); }
    }

    // ARTICLE VIII (1). MONITORING. Auditors check office-holders each month. Anyone they doubt goes home,
    // without disgrace, and a neighbour drawn by lot finishes the year. Shell owners are unmasked.
    for b in ["tenants_union", "workers_council", "creek_moot", "commons_assembly", "auditors"] {
        for p in body(b) { if compromised(p) { remove(p); } }
    }
    if s.treasury > s.spending * 0.5 { audit(1000000.0); }

    // ARTICLE III (2). THE TENANTS' RIGHT TO BUY OUT. When the reserve is sound, part of it buys homes, at
    // market price less the usual selling cost, from the largest landlord, and gives them to resident co-operatives for good.
    if s.debt < 1.0 && s.treasury > s.spending * 2.0 {
        let o = owners();
        if o.len() > 0 && o[0].units > 50.0 {
            let homes = s.treasury * param("buyout_share") / s.home_price;
            take_homes(o[0].name, homes / o[0].units, 0.95, "coop");
        }
    }

    if this.plague_until >= 0 && s.month >= this.plague_until { quarantine(false); this.plague_until = -1; }
}

// ARTICLE X. EMERGENCY gives no one new power. It opens no office and suspends no council. The only
// special measure is a quarantine that ends by itself.
fn crisis(kind, s) {
    if kind == "plague" { quarantine(true); this.plague_until = s.month + 12; }
}

// ARTICLE XI. LIBERTIES AND THEIR LIMITS. Anyone may speak, organise, register neighbours and let a home.
// No one may do these things with a purse so large that others cannot be heard.
fn allow(a) {
    let k = a.kind;
    // Sums must be honest numbers: a negative gift may not refill anyone's allowance.
    if k in ["advertise", "recruit", "register_voters", "donate", "contract"] && !(a.amount >= 0.0) { return false; }
    // A small landlord is a neighbour. A buyer of blocks is not: a home sold first belongs to its residents.
    if k == "buy_home" {
        if a.units >= 50.0 { return false; }
        return a.amount * 0.2;
    }
    // Eviction needs a cause, home by home, and the owner pays for the move. No mass evictions.
    if k == "evict" {
        if a.share > 0.02 { return false; }
        return 15000.0;
    }
    // Elections are publicly funded. An organisation may back a neighbour, not a slate.
    if k == "donate" {
        let key = "slate:" + a.actor;
        let used = if key in this.slates { this.slates[key] } else { 0 };
        if !(a.amount <= 1000.0) || used >= 2 || this.sponsored >= 6 { return false; }
        this.slates[key] = used + 1;
        this.sponsored += 1;
        return true;
    }
    // Persuasion is free up to what a thousand members could raise by passing the hat.
    if k == "advertise" || k == "recruit" {
        let used = if a.actor in this.purse { this.purse[a.actor] } else { 0.0 };
        if !(used + a.amount <= 40000.0) { return false; }
        if k == "recruit" && a.members > this.pop * 0.05 { return false; }   // past this size, grow by example, not by hired recruiters
        this.purse[a.actor] = used + a.amount;
        return true;
    }
    if k == "register_voters" {
        let key = "roll:" + a.actor;
        let used = if key in this.purse { this.purse[key] } else { 0.0 };
        if !(used + a.amount <= 50.0) { return false; }
        this.purse[key] = used + a.amount;
        return true;
    }
    // Large public works go to co-operatives by open tender; one small private contract a month is the limit.
    if k == "contract" {
        let key = "tender:" + a.actor;
        if !(a.amount <= 25000.0) || key in this.purse { return false; }
        this.purse[key] = 1.0;
        return true;
    }
    true
}

// ARTICLE VIII (2). GRADUATED SANCTIONS. A first wrong is corrected; a habit is ended.
fn exposed(name, what) {
    let n = if name in this.strikes { this.strikes[name] + 1 } else { 1 };
    this.strikes[name] = n;
    if n == 1 { fine(name, 0.25); jail(name, 12); }
    else if n == 2 { fine(name, 0.5); jail(name, 24); }
    else { fine(name, 0.9); ban(name); jail(name, 120); take_homes(name, 1.0, 0.5, "coop"); }
}

// ARTICLE IX. AMENDMENT. The commons may be re-made by those who hold it: three fifths of the Assembly drawn
// by lot, a majority of both elected councils, and a majority of the town must all agree.
fn ratify(p) {
    vote_amend("commons_assembly", p, 0.6)
        && vote_amend("tenants_union", p, 0.5)
        && vote_amend("workers_council", p, 0.5)
        && vote_amend("people", p, 0.5)
}
