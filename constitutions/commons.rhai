// name: The Commonwealth of Boulder Creek
// idea: Land, homes and public power are held in common: ground rent is shared equally, tenants may buy out their landlords, and every resource is governed by yearly councils of the people who depend on it.

// PREAMBLE. We hold that concentrated ownership is the root failure: whoever owns the ground,
// the homes and the work soon owns the government. So we divide ownership among residents and
// divide power among those who live with its results. We do not trust ourselves to stay virtuous;
// we trust short terms, watchful neighbours and narrow bounds.

// ARTICLE I. FOUNDING. The figures below may be amended (Article IX), but only inside these limits,
// so that no angry year can sell the commons and no zealous year can wreck the town.
// A change lasts ten years. Then the founding figure returns, and those who want the change must win it again.
fn founding_text(clause) {
    switch clause {
        "land_levy" => amendable(clause, 0.08, 0.07, 0.095, "tax_land"),    // share of land value returned to all each year
        "holding_limit" => amendable(clause, 0.03, 0.01, 0.08, "own_cap"),   // most any one landlord may hold (x10% of homes)
        "reserve_months" => amendable(clause, 4.0, 3.0, 6.0),                // months of spending kept against hard times
        "buyout_share" => amendable(clause, 0.03, 0.01, 0.06),               // share of the treasury used monthly to buy out landlords
        "assembly_seats" => amendable(clause, 150.0, 100.0, 250.0)           // size of the Commons Assembly
    }
}
fn clauses() { ["land_levy", "holding_limit", "reserve_months", "buyout_share", "assembly_seats"] }

fn setup() {
    for c in clauses() { founding_text(c); }
    this.month = 0;
    this.expires = #{};     // when each amended clause returns to the founding text
    this.heard = #{};       // when each clause, and each petitioner's plea on it, may be heard again
    this.voted = #{};       // what the councils last granted each service, before any lean-year trimming
    this.belt = 1.0;        // share of those grants actually paid; below 1 only in lean years
    this.sold = 0.0;        // homes bought by non-residents this year
    this.homes = 45000.0;
    this.purse = #{};       // what each organisation has spent on persuasion this month
    this.year_purse = #{};  // and this year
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
// governing in turn is the school of a co-operative. Everyone serves one year. A newcomer
// depends on the commons at once, so a season's residence is enough for a voice, here and in votes of the whole town.
fn convene(seats) {
    electorate(#{ min_months: 3 });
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
    this.year_purse = #{};
    this.sold = 0.0;
}

// ARTICLES III to VI. THE SPRING SESSION. Each council first hears its neighbours, then makes law for its own
// resource, by majority, inside bounds that leave every other council room to do its work. The lower bound on
// each thing people cannot do without is set near what the founders found sufficient, not at the least the town
// could survive: a loud decade may trim the common table, but may not clear it.
fn spring_session() {
    // ARTICLE III. HOMES are governed by tenants: they are to be lived in, not collected.
    let t = "tenants_union";
    legislate("rent_cap", 0.02, 0.15, t, 0.5);
    legislate("housing", 60.0, 250.0, t, 0.5);
    legislate("tax_vacant", 0.03, 0.15, t, 0.5);
    legislate("inclusion", 0.15, 0.40, t, 0.5);

    // ARTICLE IV. WORK is governed by those who do it, within limits that keep workshops open.
    // Neither tax on work and trade may fall away altogether: each is one leg of the table the dividend stands on.
    let w = "workers_council";
    legislate("min_wage", 14.0, 22.0, w, 0.5);
    legislate("tax_profit", 0.15, 0.28, w, 0.5);
    legislate("tax_payroll", 0.07, 0.18, w, 0.5);

    // ARTICLE V. THE CREEK, THE GROUND AND THE GATE. Neighbours decide how densely to build, how to
    // guard against fire and flood, and how widely to open the door. The door may never be shut.
    // Protection has a higher floor than it once did, since the next misfortune may be one nobody here has met.
    let c = "creek_moot";
    legislate("mitigation", 38.0, 100.0, c, 0.5);
    legislate("infra", 140.0, 260.0, c, 0.5);
    legislate("upzone", 0.20, 0.60, c, 0.5);
    legislate("immigration", 0.60, 1.0, c, 0.5);

    // ARTICLE VI. CARE AND THE COMMON PURSE belong to the whole Assembly. Care has a floor. Courts have
    // a floor, so watchers are never starved. The income tax has a floor too, for what it pays is paid to all. Watching of private life has a low ceiling.
    let a = "commons_assembly";
    legislate("education", 320.0, 420.0, a, 0.5);
    legislate("health", 420.0, 600.0, a, 0.5);
    legislate("welfare", 800.0, 1500.0, a, 0.5);
    legislate("safety", 55.0, 130.0, a, 0.5);
    legislate("courts", 55.0, 110.0, a, 0.5);
    legislate("surveil", 0.0, 0.02, a, 0.5);
    legislate("tax_income", 0.14, 0.22, a, 0.5);
    legislate("tax_top", 0.05, 0.25, a, 0.5);
    legislate("tax_wealth", 0.0, 0.03, a, 0.5);
    legislate("tax_property", 0.0, 0.008, a, 0.5);
    legislate("tax_sales", 0.02, 0.09, a, 0.5);
}

fn shared_burdens() { ["education", "health", "infra", "housing", "welfare", "safety"] }

fn monthly(s) {
    this.month = s.month;
    this.homes = s.homes;
    for c in clauses() {        // a change that has had its ten years lapses (Article IX)
        if c in this.expires && s.month >= this.expires[c] { founding_text(c); this.expires.remove(c); }
    }
    // ARTICLE VIII (1). MONITORING. Auditors check office-holders each month, before any council makes law, so that
    // a bribe paid in March is looked for before the vote in April. Anyone they doubt goes home, without disgrace,
    // and in the councils of lot a neighbour is drawn to finish the year, so that suspicion can never empty them.
    // An elected seat stays vacant until January: no lot may fill it.
    for b in ["tenants_union", "workers_council", "creek_moot", "commons_assembly", "auditors"] {
        let gone = 0;
        for p in body(b) { if compromised(p) { remove(p); gone += 1; } }
        if gone > 0 && b != "tenants_union" && b != "workers_council" {
            set_body(b, body(b) + sortition(gone, #{ min_months: 3 }));
        }
    }

    if s.month % 12 == 3 {      // councils sit in January, listen, and make law in April
        spring_session();
        for l in shared_burdens() { this.voted[l] = lever(l); }
        this.voted["tax_income"] = lever("tax_income");
        this.voted["tax_sales"] = lever("tax_sales");
    }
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
    // With less than two months' money in hand and the books in deficit, the dividend falls fast enough to close
    // about half of the gap each month, so that a year of halved revenue is met in weeks and not in quarters.
    let short = if s.treasury - s.debt < s.spending * 2.0 && s.spending > s.revenue { (s.spending - s.revenue) / adults } else { 0.0 };
    step -= short * 0.3;
    let most = if short > 200.0 { short * 0.5 } else { 100.0 };
    if step > 100.0 { step = 100.0; }
    if step < -most { step = -most; }
    let share = lever("ubi") + step;
    if share < 0.0 { share = 0.0; }
    if share > 2000.0 { share = 2000.0; }
    rule("ubi", share);

    // LEAN YEARS are shared too, and early, while there is still something to share. The dividend goes first. If it
    // is spent and less than six weeks' money is left, services give up two parts in a hundred a month (four, once
    // the town owes more than it holds), to no less than three quarters of what the councils granted. Schools and safety
    // give up half as much as the rest, because a town that lets them go loses its employers and its nerve. The burden
    // on income and on spending rises a little, so that repair does not rest on one tax. As money returns the same
    // steps are climbed back, so no council's decision is lost, only postponed. Only if the debt passes two fifths of
    // what lenders will bear may the trimming go on to six tenths, and past four fifths to less than half: a thin
    // service outlives a bankrupt one.
    let cushion = (s.treasury - s.debt) / (s.spending + 1.0);
    let before = this.belt;
    if cushion < 1.5 && lever("ubi") < 50.0 && s.revenue < s.spending * 1.03 { this.belt -= if cushion < 0.0 { 0.04 } else { 0.02 }; }
    else if cushion > 0.5 && s.revenue > s.spending { this.belt += 0.02; }
    let least = if s.debt > s.debt_cap * 0.8 { 0.45 } else if s.debt > s.debt_cap * 0.4 { 0.6 } else { 0.75 };
    if this.belt < least { this.belt = if before < least { before } else { least }; }
    if this.belt > 1.0 { this.belt = 1.0; }
    if (this.belt < 1.0 || before < 1.0) && "tax_income" in this.voted {
        for l in shared_burdens() {
            let paid = if l == "education" || l == "safety" { (1.0 + this.belt) / 2.0 } else { this.belt };
            rule(l, this.voted[l] * paid);
        }
        rule("tax_income", this.voted["tax_income"] + (1.0 - this.belt) * 0.25);
        rule("tax_sales", this.voted["tax_sales"] + (1.0 - this.belt) * 0.15);
    }

    // ARTICLE VIII (1), continued. Shell owners are unmasked, whenever the town can afford the auditors.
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

// ARTICLE X. EMERGENCY gives no one new power, whatever the emergency is called. It opens no office and suspends no
// council. A misfortune with a new name is met by what does not depend on its name: the reserve, the falling dividend
// and the lean-year steps of Article VII. The only special measure is a quarantine that ends by itself.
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
    // And however many names the buyers use, no more than one home in a hundred may leave residents' reach in a year
    // (a permit counts when it is granted, even if the sale then falls through).
    if k == "buy_home" {
        if a.units + a.count > 50.0 || this.sold + a.count > this.homes * 0.01 { return false; }
        this.sold += a.count;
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
    // Persuasion is free up to what a thousand members could raise by passing the hat. A campaign may be loud for a
    // season, but no one purse may be loud all year, every year: six full months' worth is the year's allowance.
    if k == "advertise" || k == "recruit" {
        let used = if a.actor in this.purse { this.purse[a.actor] } else { 0.0 };
        let whole = if a.actor in this.year_purse { this.year_purse[a.actor] } else { 0.0 };
        if !(used + a.amount <= 40000.0) || whole + a.amount > 240000.0 { return false; }
        if k == "recruit" && a.members > this.pop * 0.05 { return false; }   // past this size, grow by example, not by hired recruiters
        this.purse[a.actor] = used + a.amount;
        this.year_purse[a.actor] = whole + a.amount;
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
// by lot, a majority of both elected councils, and a majority of the town must all agree. To lower the land levy
// or let one owner hold more is to spend an inheritance that also belongs to those not yet born, so for that the
// Assembly and the town must each agree by two thirds; to put it back, the ordinary majorities serve. No vote is taken by
// attrition. The first councils govern two years before the text is reopened. A refused petitioner waits three
// years to ask about the same clause again, while others may still ask. A clause that has been changed rests for
// five years, and after ten returns to the founding text unless the town renews its consent.
fn ratify(p) {
    let plea = p.sponsor + " on " + p.param;
    if this.month < 24 { return false; }
    for k in [p.param, plea] { if k in this.heard && this.month < this.heard[k] { return false; } }
    this.heard[plea] = this.month + 36;
    let sells = (p.param == "land_levy" && p.value < p.old && p.value < 0.08) || (p.param == "holding_limit" && p.value > p.old && p.value > 0.03);
    let agreed = vote_amend("commons_assembly", p, if sells { 0.667 } else { 0.6 })
        && vote_amend("tenants_union", p, 0.5)
        && vote_amend("workers_council", p, 0.5)
        && vote_amend("people", p, if sells { 0.667 } else { 0.5 });
    if agreed {
        this.heard[p.param] = this.month + 60;
        this.expires[p.param] = this.month + 120;
    }
    agreed
}
