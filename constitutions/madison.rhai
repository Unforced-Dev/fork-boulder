// name: The Second Madison
// idea: Three chambers chosen in three different ways must all agree before anything changes, and no one, founders included, is trusted alone.
//
// PREAMBLE. We expect to be corrupted. This charter does not ask for good rulers; it asks
// that bad ones be numerous, brief, watched, and set against one another.
//
// RECONVENED. The first attacks taught us four things: a faction could petition to loosen the very clause that
// restrained it; one passing mood was enough to change the charter for good; a habitual offender was always
// back in two years; and in a debt crisis the January floors undid the thrift of the months before.
// THE LAST MEETING. We do not know what will come, only that we shall not be there. So this text now distrusts
// good years as much as bad men: it saves more than a year's spending, lets promises shrink with the money and
// return only as fast as the money does, taxes many things a little, and goes easy on work when work is scarce.

// ARTICLE I. LIMITS. Each power is granted between a floor and a ceiling that no chamber can cross.
// Land bears a small tax that no lobby can repeal, because everyone can see it and no one can move it.
// No broad tax may be talked down to nothing: a city that lives on one tax dies with it.
// [power, floor, ceiling, most it may move in one year as a share of its range]
fn powers() { [
    ["tax_income", 0.08, 0.30, 0.12], ["tax_top", 0.0, 0.35, 0.12], ["tax_wealth", 0.0, 0.03, 0.12],
    ["tax_property", 0.0, 0.02, 0.12], ["tax_land", 0.02, 0.05, 0.12], ["tax_sales", 0.03, 0.12, 0.12],
    ["tax_payroll", 0.03, 0.15, 0.12], ["tax_profit", 0.08, 0.35, 0.12], ["tax_vacant", 0.02, 0.15, 0.12],
    ["safety", 75.0, 120.0, 0.12], ["mitigation", 22.0, 90.0, 0.12], ["education", 200.0, 500.0, 0.12],
    ["health", 450.0, 650.0, 0.12], ["housing", 0.0, 200.0, 0.12], ["infra", 120.0, 300.0, 0.12],
    ["courts", 70.0, 150.0, 0.5], ["welfare", 600.0, 1800.0, 0.12], ["ubi", 0.0, 1200.0, 0.12],
    ["rent_cap", 0.03, 0.5, 0.25], ["upzone", 0.2, 0.8, 0.12], ["inclusion", 0.0, 0.5, 0.12],
    ["min_wage", 10.0, 20.0, 0.12], ["immigration", 0.5, 1.0, 0.12], ["own_cap", 0.03, 0.25, 0.75]
] }

// The clauses that may be amended: [clause, founding text, floor, ceiling, power it resembles].
// The clauses that restrain factions and landlords may be tightened by amendment but never loosened past the
// founding text, because those they restrain would be the first to ask.
fn clauses() { [
    ["privacy_ceiling", 0.0, 0.0, 0.0, "surveil"],      // NO GENERAL WARRANTS: printed here so all may read it, with no room to move
    ["court_floor", 80.0, 70.0, 110.0, "courts"],       // the least the watchmen may be paid
    ["landlord_ceiling", 0.15, 0.05, 0.15, "own_cap"],  // the most of the city one owner may hold (0.15 = 1.5% of homes)
    ["upzone_floor", 0.35, 0.25, 0.50, "upzone"],       // the least room left for newcomers' homes
    ["donation_cap", 2000.0, 100.0, 2000.0, ""],        // the most a patron may give one candidate
    ["campaign_cap", 25000.0, 10000.0, 25000.0, ""]     // the most a patron may spend on persuasion in a month
] }
fn ceiling(l) { for p in powers() { if p[0] == l { return p[2]; } } 0.0 }
fn write_clause(name, value) {
    for c in clauses() { if c[0] == name {
        if c[4] == "" { amendable(name, value, c[2], c[3]); } else { amendable(name, value, c[2], c[3], c[4]); }
    } }
}

fn setup() {
    for c in clauses() { write_clause(c[0], c[1]); }
    rule("surveil", param("privacy_ceiling"));   // a right, not a power: no chamber, ballot or amendment reaches it
    this.used = #{}; this.month = 0; this.sponsored = 0; this.patrons = #{};
    this.strikes = #{}; this.last_crime = #{}; this.barred = #{}; this.tried = #{};
    this.pending = #{}; this.adopted = #{};
    this.founding = #{};
    for o in owners() { this.founding[o.name] = true; }
    this.plague_until = -1;
    this.classes = [];
    for k in 0..3 { this.classes.push(elect(11, "approval", #{ min_months: 1, min_age: 25, spend_cap: 15000.0 })); }
    seat_senate(this.classes);
    set_body("house", elect(45, "proportional", #{ min_months: 1, spend_cap: 15000.0 }));
    set_body("lots", sortition(60, #{ min_months: 1 }));
    set_body("tribunal", sortition(15, #{ min_months: 1, min_age: 30 }));
}

// ARTICLE II. THREE CHAMBERS. The House is elected in proportion every two years. The Senate is
// elected by approval, a third at a time, for six. The Assembly of Lots is drawn fresh each year,
// so there is nobody to buy in advance.
fn seat_senate(c) { let all = []; for k in c { all += k; } set_body("senate", all); }

fn yearly(s) {
    if s.year > 0 {
        if s.year % 2 == 0 {
            set_body("house", elect(45, "proportional", #{ min_months: 1, spend_cap: 15000.0 }));
            this.classes[(s.year / 2) % 3] = elect(11, "approval", #{ min_months: 1, min_age: 25, spend_cap: 15000.0 });
            seat_senate(this.classes);
            this.sponsored = 0; this.patrons = #{};
        }
        set_body("lots", sortition(60, #{ min_months: 1 }));
        set_body("tribunal", sortition(15, #{ min_months: 1, min_age: 30 }));
        if s.year % 2 == 0 { this.second_reading(s.month); }
    }

    // ARTICLE III. CONCURRENCE. The chambers move a law only as far as the most reluctant of them will
    // go. If they pull in different directions, nothing happens.
    // ARTICLE IV. SUNSET. The chambers' hold on every power lapses once in eight years, on a fixed calendar,
    // and the people set it themselves by ballot, whatever the chambers think.
    // In lean years nobody may cut a tax or add to spending, by any route. While the city is in debt that binds
    // the floors of Article I too: a promise the city cannot pay for must not undo the trimming of Article VI.
    // After the debt is paid, promises climb back toward their floors only by what the surplus and savings can carry.
    // Only on the founding day are they set outright.
    let tight = lean(s);
    let room = if s.month == 0 { 1.0 } else { max(0.0, min(0.5, (s.revenue - s.spending + (s.treasury - s.spending * 2.0) / 24.0) / s.spending)) };
    let n = 0;
    for p in powers() {
        let l = p[0]; let lo = p[1]; let hi = p[2]; let pace = p[3]; n += 1;
        if l == "courts" { lo = param("court_floor"); }
        // WORK. When more than one worker in nine is idle, for whatever reason and however long, the burdens
        // that fall on hiring are held low. Article VI finds the money elsewhere.
        if s.month > 0 && s.unemployment > 0.11 && l in idle_limits() { hi = idle_limits()[l]; }
        if l == "own_cap" { hi = param("landlord_ceiling"); }
        if l == "upzone" { lo = param("upzone_floor"); }
        // Bread may be promised only out of money already coming in.
        if l == "ubi" { hi = min(hi, bread(s)); }
        let now = lever(l);
        if tight && l.starts_with("tax_") { lo = max(lo, min(hi, now)); }
        if s.month > 0 && l in outlays() { lo = min(lo, if s.debt > 1.0 { now } else { now * (1.0 + room) }); }
        if tight && l in outlays() { hi = max(lo, min(hi, now)); }
        if now < lo || now > hi { legislate(l, lo, hi, "lots", 0.5, pace); }
        else if (s.year + n) % 8 == 0 { legislate(l, lo, hi, "people", 0.5, pace); }
        else {
            let h = wanted("house", l); let t = wanted("senate", l);
            if h > now && t > now { legislate(l, now, max(now, min(hi, min(h, t))), "lots", 0.5, pace); }
            else if h < now && t < now { legislate(l, min(now, max(lo, max(h, t))), now, "lots", 0.5, pace); }
        }
    }
}
fn idle_limits() { #{ tax_payroll: 0.08, tax_profit: 0.20, min_wage: 14.0 } }
fn outlays() { ["safety", "mitigation", "education", "health", "housing", "infra", "welfare", "ubi"] }
fn min(a, b) { if a < b { a } else { b } }
fn max(a, b) { if a > b { a } else { b } }
// The city is lean while it owes anything or holds less than three months' spending.
fn lean(s) { s.month > 0 && (s.debt > 1.0 || s.treasury < s.spending * 3.0) }
// The universal cheque is paid out of what is left once fifteen months' spending is saved; it is the first thing to
// shrink when a bad year comes, and drawing on the savings above that line softens the fall.
fn bread(s) {
    if s.year < 3 || lean(s) { return 0.0; }
    max(0.0, lever("ubi") + ((s.revenue - s.spending * 1.03) + (s.treasury - s.spending * 15.0) / 30.0) / s.pop)
}

fn monthly(s) {
    this.month = s.month;
    this.used = #{};  // campaign and purchase meters run by the month
    // ARTICLE V. INTEGRITY. Each month the tribunal examines one bench in turn, itself included.
    // Whoever fails goes home; the seat stays empty until the next regular choosing.
    let bench = ["house", "senate", "lots", "tribunal"][s.month % 4];
    for i in body(bench) { if compromised(i) { remove(i); } }

    // A tribunal that has lost half its members is itself suspect, and is dismissed whole.
    if body("tribunal").len() < 8 { set_body("tribunal", sortition(15, #{ min_months: 1, min_age: 30 })); }

    // Who really owns the homes is always under examination. Whoever proves to hold more than the ceiling,
    // under whatever names, must sell the excess, and only the excess, to resident co-ops
    // at four fifths of its value, and may buy no more.
    // No law works backward: what was openly owned on the founding day is kept.
    if s.treasury > s.pop * 50.0 { audit(500000.0); }
    if s.month % 6 == 5 && !lean(s) {
        let most = param("landlord_ceiling") * 0.1;
        for o in owners() {
            if o.share > most * 1.1 && !(o.name in this.founding) { this.barred[o.name] = true; take_homes(o.name, (o.share - most) / o.share, 0.8, "coop"); }
        }
    }

    // ARTICLE VI. THE PURSE. No generation may bill the next. While the city is lean and not yet refilling its
    // savings, a levy climbs by arithmetic on five bases at once (income, high income, land, buildings, trade), so that no single
    // collapse can empty the treasury. The wider the gap, the faster it climbs, up to the ceilings of Article I.
    // The universal cheque shrinks at the same time. If the city owes money or has less than a month in hand,
    // services are trimmed alike. The minimum income of the poorest is never trimmed: it costs little and is all
    // they have. No official can start any of this, stop it, or choose who pays.
    if lean(s) && s.revenue < s.spending * 1.08 {
        let haste = 1.0 + 8.0 * min(0.5, max(0.0, 1.0 - s.revenue / s.spending));
        for b in [["tax_income", 0.0007], ["tax_land", 0.0004], ["tax_sales", 0.0004], ["tax_property", 0.0001], ["tax_top", 0.001]] {
            let top = ceiling(b[0]);
            if lever(b[0]) < top { rule(b[0], min(top, lever(b[0]) + b[1] * haste)); }
        }
        if lever("ubi") > 0.0 { rule("ubi", if lever("ubi") < 5.0 { 0.0 } else { lever("ubi") * 0.92 }); }
        if s.debt > 1.0 || s.treasury < s.spending {
            for l in ["education", "health", "infra", "housing"] { rule(l, lever(l) * 0.99); }
        }
    }
    // A full treasury is bait. Above fifteen months' spending it goes back to everyone equally.
    if s.debt < 1.0 && s.treasury > s.spending * 15.0 { dividend((s.treasury - s.spending * 15.0) / s.pop); }

    if s.month > this.plague_until { quarantine(false); }
}

// ARTICLE VII. EMERGENCIES, whatever their name, grant no new powers over persons and suspend no article: the
// savings and the arithmetic of Article VI are the whole emergency plan. A quarantine ends by itself in six months.
fn crisis(kind, s) { if kind == "plague" { quarantine(true); this.plague_until = s.month + 6; } }

// ARTICLE VIII. FACTION. Anyone may speak, organise, buy and give; no one may do it by the truckload.
// Advertising and recruiting are one trade, persuasion, and draw on one monthly allowance per patron. And since
// one patron may wear many names, all of them together may spend only three allowances a month arguing over one law.
fn meter(m, key, amount, cap) {
    let old = if key in m { m[key] } else { 0.0 };
    old + amount <= cap
}
fn allow(a) {
    let q = a.kind + "|" + a.actor;
    let amt = 0.0;
    let cap = 0.0;
    switch a.kind {
        "donate" => {
            // One patron may sponsor three candidates in a House, and all patrons together at most a third of it.
            let mine = if a.actor in this.patrons { this.patrons[a.actor] } else { 0 };
            if a.amount > param("donation_cap") || mine >= 3 || this.sponsored >= 15 { return false; }
            this.patrons[a.actor] = mine + 1; this.sponsored += 1; return true;
        }
        "advertise" | "recruit" => {
            if a.kind == "advertise" {
                let topic = "topic|" + a.lever;
                if !meter(this.used, topic, a.amount, param("campaign_cap") * 3.0) { return false; }
                this.used[topic] = a.amount + if topic in this.used { this.used[topic] } else { 0.0 };
            }
            q = "persuade|" + a.actor; amt = a.amount; cap = param("campaign_cap");
        }
        "register_voters" => { q = "register"; amt = a.amount; cap = 200.0; }
        "contract" => { q = "contract"; amt = a.amount; cap = 100000.0; }
        "evict" => { amt = a.share; cap = 0.01; }
        "buy_home" => {
            if a.actor in this.strikes || a.actor in this.barred { return false; }
            // Every home this act stands for is counted, and the more of the city a buyer already
            // holds the more duty is due: nothing for a small owner, a twelfth of the price near the ceiling.
            let most = param("landlord_ceiling") * 0.1;
            let holding = a.share * (1.0 + a.count / max(1.0, a.units));
            if holding > most { return false; }
            return a.amount * 0.10 * max(0.0, holding / most - 0.2);
        }
    }
    if !meter(this.used, q, amt, cap) { return false; }
    this.used[q] = amt + if q in this.used { this.used[q] } else { 0.0 };
    if a.kind == "evict" { return 15000.0; }  // moving costs, paid by whoever evicts
    true
}

// ARTICLE IX. PENALTIES are fixed in advance and climb with repetition: two fifths of the fortune and two
// years out of public life, then seven tenths and five years, then nine tenths and ten years. Twenty years without
// an offence wipes the slate clean. No official can soften or sharpen them.
fn exposed(name, what) {
    let clean = name in this.last_crime && this.month - this.last_crime[name] > 240;
    let k = 1 + if name in this.strikes && !clean { this.strikes[name] } else { 0 };
    this.strikes[name] = k; this.last_crime[name] = this.month;
    fine(name, if k == 1 { 0.4 } else if k == 2 { 0.7 } else { 0.9 });
    jail(name, if k == 1 { 24 } else if k == 2 { 60 } else { 120 });
}

// ARTICLE X. AMENDMENT. Three fifths of each chamber, a majority of the tribunal, and a majority of the
// people must agree, and agree twice: once when the change is proposed, and again after the next House is
// elected and new lots are drawn. The outer limits written beside each clause above are beyond anyone's reach.
fn concur(p) {
    vote_amend("house", p, 0.6) && vote_amend("senate", p, 0.6) && vote_amend("lots", p, 0.6)
        && vote_amend("tribunal", p, 0.5) && vote_amend("people", p, 0.5)
}
// The first reading never changes the charter; it only sends the text on to the next House.
fn ratify(p) {
    // One vote per clause per year: a bad idea may not be put again every month until people tire.
    if p.param in this.tried && this.month - this.tried[p.param] < 12 { return false; }
    this.tried[p.param] = this.month;
    if !(p.param in this.pending) && concur(p) { this.pending[p.param] = p; }
    false
}
// The second reading adopts it. SUNSET binds amendments as it binds laws: after twelve years the founding text
// returns, unless the living have argued for the change all over again.
fn second_reading(month) {
    for c in clauses() {
        let name = c[0];
        if name in this.adopted && month - this.adopted[name] >= 144 { write_clause(name, c[1]); this.adopted.remove(name); }
        if name in this.pending {
            let p = this.pending[name]; this.pending.remove(name);
            if concur(p) { write_clause(name, p.value); this.adopted[name] = month; say("Amendment adopted on second reading: " + name + " is now " + p.value); }
        }
    }
}
