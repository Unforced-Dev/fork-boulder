// name: The Lottery Republic
// idea: Nobody is elected: every law is made by a fresh jury of ordinary residents, drawn by lot that morning and sent home that night.

// PREAMBLE. Elections pick the ambitious, the rich and the loud. A lottery picks us.
// Power that no one can win is power no one can buy. We rule and are ruled in turn.
//
// How it works, in one breath: each month the lot draws the QUESTIONS (some of the levers of state),
// then draws a new JURY for each question. The jury votes and is dissolved before anyone can learn its
// names. A small standing Council of Stewards, also drawn by lot and replaced by a quarter every month,
// swears in the juries and gives amendments their first hearing, but can make no law.

// ARTICLE 1. The lot. Every adult who has lived here three months is in the urn, one ticket each.
// (Three months, so that names invented last week cannot be drawn.) No wealth, land or schooling test.
fn urn() { #{ min_age: 18, min_months: 3 } }
fn draw_jury() { set_body("jury", sortition(param("jury_size").to_int(), urn())); }
fn dismiss_jury() { set_body("jury", []); }

// ARTICLE 2. Bounds. A jury may decide anything within these bounds: they stop one unlucky draw, or one
// season of paid panic, from doing what a later jury could not undo. Each row: question, least, most.
// Spending rows also carry the ceiling that applies in a year when the purse is empty (Article 5),
// and the last-resort figure for a year when almost nobody will lend to us any more.
// Newcomers: the gate may be narrowed but never more than halfway shut, since those outside have no ticket in the urn.
fn taxes() { [
    ["tax_income", 0.04, 0.30], ["tax_top", 0.0, 0.32], ["tax_wealth", 0.0, 0.02], ["tax_property", 0.0, 0.02],
    ["tax_land", 0.0, 0.05], ["tax_sales", 0.02, 0.16], ["tax_payroll", 0.03, 0.20], ["tax_profit", 0.05, 0.36], ["tax_vacant", 0.03, 0.20],
] }
fn services() { [
    ["safety", 50.0, 160.0, 65.0, 45.0], ["mitigation", 20.0, 80.0, 25.0, 20.0], ["education", 180.0, 450.0, 230.0, 130.0],
    ["health", 260.0, 600.0, 300.0, 200.0], ["housing", 0.0, 200.0, 10.0, 0.0], ["infra", 130.0, 300.0, 150.0, 90.0],
    ["ubi", 0.0, 1200.0, 0.0, 0.0], ["welfare", 400.0, 1600.0, 700.0, 450.0],
] }
fn rules_of_life() { [
    ["rent_cap", 0.02, 1.0], ["upzone", 0.12, 1.0], ["inclusion", 0.0, 0.5], ["min_wage", 8.0, 28.0], ["immigration", 0.55, 1.0], ["own_cap", 0.02, 0.5],
] }

// Each guarded clause: name, founding value, least, most, which direction loosens the limit, the law it resembles.
fn guarded() { [
    ["watching", 0.05, 0.0, 0.10, 1, "surveil"],            // most the state may watch its people
    ["audit_fund", 60.0, 45.0, 90.0, -1, "courts"],         // least spent on courts, auditors and press
    ["megaphone", 30000.0, 20000.0, 60000.0, 1, ""],        // most anyone may spend a month on paid persuasion
] }
fn restore(g) {
    if g[5] == "" { amendable(g[0], g[1], g[2], g[3]); } else { amendable(g[0], g[1], g[2], g[3], g[5]); }
}

fn setup() {
    // ARTICLE 3. What may be amended, and how far. The lot itself is not on this list.
    amendable("jury_size", 151, 101, 301);                  // big enough to look like the town
    amendable("questions", 6, 4, 10);                       // questions drawn each month
    amendable("pace", 0.06, 0.03, 0.12);                    // the furthest one jury may move a law
    // The last three are the limits on power itself: on the watchers, on the auditors' pay, on paid persuasion.
    // They are GUARDED: Article 9 makes them harder to loosen, and any loosening lapses by itself.
    for g in guarded() { restore(g); }
    this.lent = #{}; this.closed = #{};
    this.belt = 0.5; this.topic = #{}; this.now = 0; this.shut = 0; this.last_hearing = -99; this.spent = #{}; this.enrolled = #{}; this.heard = #{}; this.record = #{}; this.evicted = #{};
    set_body("stewards", sortition(40, urn()));
    rule("courts", 60.0);   // the only law ever made without a jury: auditors must exist before the first draw
}

// ARTICLE 4. The question of the month goes to its own jury, which then ceases to exist.
fn put_question(l, s, purse, haste) {
    let belt = min(max(purse, 0.0), 1.0); let brink = max(purse - 1.0, 0.0); let plenty = max(-purse, 0.0);
    let lo = 0.0; let hi = 0.0;
    // In a thin year every tax has a rising minimum, so that no single base carries the country. Land's rises furthest:
    // jobs, shoppers and profits can leave in a bad year, and land cannot.
    let push = if l == "tax_land" { 0.75 } else { 0.5 };
    for q in taxes() { if q[0] == l { lo = q[1] + (belt * push + brink * 0.2) * (q[2] - q[1]); hi = q[2]; } }
    for q in services() { if q[0] == l { lo = q[1] + plenty * 0.4 * (q[2] - q[1]); hi = q[2] + belt * (q[3] - q[2]) + brink * (q[4] - q[3]); lo = min(lo, hi); } }
    for q in rules_of_life() { if q[0] == l { lo = q[1]; hi = q[2]; } }
    // The watchers' budget and the watchers' powers have bounds the people can amend.
    if l == "courts" { lo = param("audit_fund"); hi = 120.0; }
    if l == "surveil" { lo = 0.0; hi = param("watching"); }
    // The founding year moves faster: there is a country to set up.
    let pace = if s.year < 2 { 0.15 } else { param("pace") * haste };
    draw_jury();
    legislate(l, lo, hi, "jury", 0.5, pace);
    dismiss_jury();
}
fn money_questions() {
    let v = [];
    for q in taxes() { v.push(q[0]); }
    for q in services() { v.push(q[0]); }
    v
}
fn all_questions() {
    let v = money_questions();
    v.push("courts"); v.push("surveil");
    for q in rules_of_life() { v.push(q[0]); }
    v
}

fn monthly(s) {
    this.now = s.month;
    this.spent = #{}; this.enrolled = #{};
    if this.shut > 0 { this.shut -= 1; if this.shut == 0 { quarantine(false); } }
    // A quarter of the Stewards go home every month; any who fail an integrity check go with them.
    let keep = [];
    let old = body("stewards");
    for i in 0..old.len() { if i >= 10 && !compromised(old[i]) { keep.push(old[i]); } }
    let fresh = sortition(40 - keep.len(), urn());
    for i in fresh { if !(i in keep) { keep.push(i); } }
    set_body("stewards", keep);

    // ARTICLE 5. The purse. One number, set each quarter from the account books alone, from -1 (full) to 1 (empty).
    // It aims at eight months of spending in the bank, because the next disaster may be one nobody has named yet.
    // Empty: the belt tightens. Spending ceilings close in on the emergency column and the least taxes rise, because
    // juries wish for more than a small country can pay. Full: the least each service may get rises instead, so that
    // no season of advertising can starve the clinics while the money for them sits in the bank.
    let months = (s.treasury - s.debt) / max(s.spending, 1.0);
    if s.month % 3 == 0 {
        let gap = (s.revenue - s.spending) / max(s.spending, 1.0);
        let want = gap + (months - 8.0) * 0.02;
        this.belt = min(1.0, max(-1.0, this.belt - max(-0.15, min(if months > 6.0 { 0.10 } else { 0.05 }, want * 0.5))));
    }
    // HARD TIMES are declared by the account books and by nobody else: savings that would be gone within the year at the
    // present rate of loss, or already below six weeks of spending. While they last the belt tightens monthly, more
    // questions of tax and spending go to juries, and a jury may move a law twice as far.
    let loss = (s.spending - s.revenue) / max(s.spending, 1.0);
    let hard = s.year >= 2 && (months < 1.5 || (loss > 0.10 && months < loss * 12.0));
    // THE BRINK. Once debt passes a seventh of all that anyone will lend us, ceilings sink on towards the last-resort
    // column, in step with the debt, and rise again as it is repaid. A smaller promise kept beats a larger one broken.
    let brink = min(1.0, max(0.0, (s.debt / max(s.debt_cap, 1.0) - 0.15) / 0.5));
    if brink > 0.0 { this.belt = 1.0; hard = true; }
    if hard {
        if loss > 0.0 { this.belt = min(1.0, max(this.belt, 0.0) + loss * 0.5); }
        docket(if loss > 0.10 { 6 } else { 3 }, s, this.belt + brink, money_questions(), 2.0);
    }

    docket(if s.year < 2 { 12 } else { param("questions").to_int() }, s, this.belt + brink, all_questions(), 1.0);
}

// The lot draws the questions too, so nobody can time a campaign for the day of the vote.
fn docket(n, s, belt, left, haste) {
    for k in 0..n {
        let j = min((rand() * left.len()).to_int(), left.len() - 1);
        put_question(left[j], s, belt, haste);
        left.remove(j);
    }
}

fn yearly(s) {
    this.evicted = #{}; this.topic = #{};
    audit(1500000);
    // A loosened guard lapses after three years (Article 9) and the founding figure returns.
    for g in guarded() {
        if g[0] in this.lent && this.now - this.lent[g[0]] >= 36 {
            this.lent.remove(g[0]);
            this.closed[g[0]] = this.now + 108;
            restore(g);
            say(`The amendment to ${g[0]} has lapsed. The founding figure returns.`);
        }
    }
    // ARTICLE 6. No landlord may be bigger than the town can argue with. Auditors look behind front companies each year,
    // and an owner a quarter over the limit sells the excess to tenants' cooperatives, at market price less the 15% duty
    // that a buyer who hid behind a front never declared. (The quarter's grace is for honest growth and rounding.)
    let most = lever("own_cap") * 0.1;
    for o in owners() { if o.share > most * 1.25 && o.share > 0.01 { take_homes(o.name, 1.0 - most / o.share, 0.85, "coop"); } }
    // Savings beyond eleven months of spending are more than prudence needs. Money left over belongs to everyone equally.
    if s.debt <= 0.0 && s.treasury > s.spending * 11.0 { dividend((s.treasury - s.spending * 10.0) / max(s.pop, 1.0)); }
}

// ARTICLE 7. Liberties and their limits. Anyone may speak, gather, join, preach and complain, free and without a
// licence. What is rationed is only money used to drown out the others, and the ration is the same for all,
// counted over the whole month however many small payments it is split into.
fn allow(a) {
    let amt = if "amount" in a { a.amount } else { 0.0 };
    // A sum that is not a proper sum is refused, so nobody can confuse the ledger.
    if !(amt >= 0.0 && amt < 1.0e12) { return false; }
    if a.kind == "advertise" || a.kind == "recruit" {
        let used = if a.actor in this.spent { this.spent[a.actor] } else { 0.0 };
        if used + amt > param("megaphone") { return false; }
        // Nor may one voice hold one question down for ever: three full months' ration a year on any single law.
        if a.kind == "advertise" && "lever" in a {
            let key = `${a.actor}/${a.lever}`;
            let year = if key in this.topic { this.topic[key] } else { 0.0 };
            if year + amt > param("megaphone") * 3.0 { return false; }
            this.topic[key] = year + amt;
        }
        this.spent[a.actor] = used + amt;
        return true;
    }
    // Anyone may help neighbours register, up to 200 a month; past that, people come to the counter themselves.
    if a.kind == "register_voters" {
        let used = if a.actor in this.enrolled { this.enrolled[a.actor] } else { 0.0 };
        if used + amt > 200.0 { return false; }
        this.enrolled[a.actor] = used + amt;
        return true;
    }
    // There are no candidates here, so there is nothing for a large donation to buy.
    if a.kind == "donate" { return amt <= 2000.0; }
    // No private side-contracts with the treasury. The city hires, and buys, in the open.
    if a.kind == "contract" { return false; }
    // A landlord may evict up to 3 in 100 tenants a year, and pays each household's move. More than that is a purge.
    if a.kind == "evict" {
        let used = if a.actor in this.evicted { this.evicted[a.actor] } else { 0.0 };
        if !(a.share >= 0.0 && used + a.share <= 0.03) { return false; }
        this.evicted[a.actor] = used + a.share;
        return 15000.0;
    }
    // Buying a home to rent out, not to live in, carries a 15% duty.
    if a.kind == "buy_home" { return amt * 0.15; }
    true
}

// ARTICLE 8. Those caught corrupting the republic lose money and time, never their life or their vote.
// Penalties rise with each conviction, are fixed here in advance, and are the same for everyone.
fn exposed(name, what) {
    let n = if name in this.record { this.record[name] } else { 0 };
    this.record[name] = n + 1;
    fine(name, if n == 0 { 0.35 } else { 0.7 });
    if n > 0 { ban(name); }   // a repeat offender may buy no more homes
    jail(name, if n == 0 { 24 } else if n == 1 { 60 } else { 120 });
}

// ARTICLE 9. Amendment. Any citizen or society may petition. One sponsor is heard at most once in two years, so
// nobody wins by asking every week. A petition must persuade the Stewards and then two juries drawn separately,
// and it can only move a number inside the range printed in Article 3. The lot itself cannot be amended away.
//
// Guarded clauses are different, because there the people are asked to loosen their own protection, often when they
// are frightened or have been advertised at for a year. Loosening one needs two thirds of all three bodies, lasts
// three years, and then the clause rests nine years before anyone may ask again. A refusal rests it two years,
// whoever asked, so a crowd of front societies cannot take turns. Tightening a guard is an ordinary amendment.
fn ratify(p) {
    let who = p.sponsor; let clause = p.param;
    if who in this.heard && this.now - this.heard[who] < 24 { return false; }
    let loosens = false;
    for g in guarded() { if g[0] == clause && (p.value - g[1]) * g[4] > 0.0 { loosens = true; } }
    if loosens && clause in this.closed && this.now < this.closed[clause] { return false; }
    this.heard[who] = this.now;
    let need = if loosens { 0.667 } else { 0.5 };
    let yes = vote_amend("stewards", p, need);
    for reading in 0..2 {
        if !yes { break; }
        draw_jury();
        yes = vote_amend("jury", p, need);
        dismiss_jury();
    }
    // A second loosening while the first still runs does not restart its clock.
    if loosens && yes && !(clause in this.lent) { this.lent[clause] = this.now; }
    if loosens && !yes { this.closed[clause] = this.now + 24; }
    yes
}

// ARTICLE 10. Emergencies. An emergency suspends no right and gives nobody new powers, so there is no profit in
// faking one. In an epidemic, gatherings pause for six months and then resume by law. Unrest earns a hearing:
// three extra questions go to juries, at most twice a year.
fn crisis(kind, s) {
    if kind == "plague" { this.shut = 6; quarantine(true); }
    if kind == "unrest" && this.now - this.last_hearing >= 6 {
        this.last_hearing = this.now;
        docket(3, s, this.belt, all_questions(), 1.0);
    }
    // Whatever the disaster is called, its bill is still to come. If savings are under four months, tighten now.
    if (s.treasury - s.debt) < s.spending * 4.0 { this.belt = min(1.0, max(this.belt, 0.0) + 0.15); }
}
