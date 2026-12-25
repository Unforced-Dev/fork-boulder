// name: The Free Canyon Compact
// idea: A night-watchman state with no standing politicians: juries that serve one day, taxes that need two thirds of the people, and nearly everything else left to free contract.

// ARTICLE 1. RIGHTS BEFORE GOVERNMENT.
// These are limits on the state, not policies. No jury can vote them away; only the amendment process can bend them,
// and only a little. Each entry is: lever, founding value, the furthest it may ever be amended (lo, hi).
fn rights() { [
    ["upzone",     1.0, 0.8, 1.0],   // Your land is yours to build on.
    ["rent_cap",   1.0, 0.25, 1.0],   // Landlord and tenant set the price, not the state.
    ["inclusion",  0.0, 0.0, 0.1],   // No one may be made to hand over homes as the price of a permit.
    ["min_wage",   0.0, 0.0, 10.0],  // Any two adults may agree on a wage.
    ["immigration", 1.0, 0.7, 1.0], // Free people may come, and may leave.
    ["surveil",    0.0, 0.0, 0.05],  // No warrant, no watching.
    ["tax_top",    0.0, 0.0, 0.05],  // One flat rate: no citizen is singled out for being rich,
    ["tax_wealth", 0.0, 0.0, 0.005], // savings already taxed are not taxed again,
    ["tax_vacant", 0.0, 0.0, 0.03],  // and leaving a room empty is not an offence.
    ["housing",    0.0, 0.0, 40.0],  // The state is not a builder.
] }

// The working rules of the Compact, written the same way.
fn rules() { [
    ["tax_majority",        0.667,   0.6,     0.75],    // share of the voting people needed to raise a tax
    ["ground_rent_ceiling", 0.035,   0.025,   0.05],    // most the town may ever charge for bare land, a year
    ["proviso",             0.02,    0.01,    0.04],    // largest share of the town one owner may buy up
    ["lease_damages",       30000.0, 15000.0, 60000.0], // owed for each lease broken by a mass eviction
] }

fn setup() {
    for r in rights() { amendable(r[0], r[1], r[2], r[3], r[0]); }
    for r in rules()  { amendable(r[0], r[1], r[2], r[3]); }
    this.convictions = #{};
    this.amended = #{};     // month each clause was last changed
    this.month = 0;
    this.evictions = #{};   // last month each landlord ended leases
    this.enlist = #{};      // what each society has paid recruiters this month
    this.enlist_month = 0;
    this.pop = 100000.0;
    for r in rights() { rule(r[0], r[1]); }
}

// ARTICLE 2. THE DAY JURY.
// There is no council, mayor or career in office. Every January 151 settled residents are drawn by lot,
// decide the year's business in one sitting and go home. There is nobody to lobby in February.
fn summon() { set_body("jury", sortition(151, #{ min_months: 6 })); }
fn dismiss() { set_body("jury", []); }

// ARTICLE 3. TAXES.
// Any jury may cut a tax by simple majority, a little each year. Raising one takes two thirds of the voting people.
// No tax may be cut on credit: while the town owes money or runs short, the cut waits.
fn levy(name, ceiling, short) {
    let now = lever(name);
    if !short { legislate(name, 0.0, now, "jury", 0.5, 0.02); }
    if lever(name) >= now { legislate(name, now, ceiling, "people", param("tax_majority"), 0.05); }
}

// The one exception is ground rent. Nobody made the land, so its rent is the natural fund for the common bills:
// it rises when the books are short, falls when they are not, and never passes its constitutional ceiling.
fn ground_rent(s) {
    let base = s.homes * s.home_price * 0.58 / 12.0;
    let gap = s.spending * 1.02 - s.revenue;
    if s.debt > 0.0 { gap += s.debt / 120.0; } else if s.treasury > s.spending * 3.5 { gap -= s.spending * 0.03; }
    let step = gap / base;
    if step > 0.006 { step = 0.006; }
    if step < -0.003 { step = -0.003; }
    let next = lever("tax_land") + step;
    if next < 0.0 { next = 0.0; }
    rule("tax_land", if next > param("ground_rent_ceiling") { param("ground_rent_ceiling") } else { next });
}

// ARTICLE 4. THE FEW THINGS WE DO TOGETHER.
// Courts, constables and flood works protect person and property. Schooling and clinics exist as a floor under people.
// Each has a least sum the state owes and a most it may ever spend, so no majority can grow a bureaucracy.
fn duties() { [
    ["courts",      55.0, 100.0],
    ["safety",     120.0, 160.0],
    ["mitigation",  22.0,  60.0],
    ["infra",      110.0, 200.0],
    ["education",  130.0, 300.0],
    ["health",     200.0, 380.0],
] }
fn cost() { let c = 0.0; for d in duties() { c += lever(d[0]); } c }

fn yearly(s) {
    let before = cost();
    summon();
    let short = s.month > 0 && (s.debt > 0.0 || s.treasury < s.spending * 3.0 || s.revenue < s.spending * 1.03);
    levy("tax_income",   0.25, short);
    levy("tax_sales",    0.15, short);
    levy("tax_property", 0.01, short);
    levy("tax_payroll",  0.10, short);
    levy("tax_profit",   0.20, short);
    // A debt is a promise already made. While a serious one stands, the flat rate rises a point a year by formula,
    // and comes down again by jury vote once it is paid. This is the only tax that needs no two-thirds vote.
    if s.debt > s.debt_cap * 0.15 && lever("tax_income") < 0.24 { rule("tax_income", lever("tax_income") + 0.01); }

    for d in duties() { legislate(d[0], d[1], d[2], "jury", 0.5); }
    legislate("welfare",    400.0, 1000.0, "jury", 0.5);  // one plain hardship guarantee in place of many programmes
    legislate("own_cap",      0.2,    1.0, "jury", 0.5);  // how much of the town one name may hold
    dismiss();
    for r in rights() + rules() {   // Article 9: old amendments lapse
        if r[0] in this.amended && s.month - this.amended[r[0]] >= 180 {
            if r in rights() { amendable(r[0], r[1], r[2], r[3], r[0]); } else { amendable(r[0], r[1], r[2], r[3]); }
            this.amended.remove(r[0]);
            say("The amendment to " + r[0] + " lapses after fifteen years; the founding text returns.");
        }
    }
    for r in rights() { rule(r[0], param(r[0])); }

    // ARTICLE 5. LIVE WITHIN YOUR MEANS. A jury may wish for more than the town earns; the Compact then trims
    // every wish by the same share, never below what the state owes.
    if s.month > 0 {
        ground_rent(s);
        let plan = s.spending + (cost() - before) * s.pop * 1.05;
        let means = s.revenue * if s.debt > 0.0 { 0.97 } else { 1.0 };
        if s.debt < 1.0 { means += s.treasury / 60.0; }
        if plan > means {
            let floor = 0.0;
            for d in duties() { floor += d[1]; }
            let over = (plan - means) / (s.pop * 1.05);
            let room = cost() - floor;
            let keep = if room > 1.0 && over < room { 1.0 - over / room } else { 0.0 };
            for d in duties() { rule(d[0], d[1] + (lever(d[0]) - d[1]) * keep); }
        }
    }
}

fn monthly(s) {
    this.month = s.month;
    if s.pop > 0.0 { this.pop = s.pop; }
    // Money the state does not need goes back, the same sum to every adult.
    if s.debt < 1.0 && s.treasury > s.spending * 4.0 { dividend((s.treasury - s.spending * 4.0) * 0.5 / s.pop); }
    // Auditors test the deeds registry every quarter; a name hiding behind a shell is struck out and shown.
    if s.month % 3 == 0 { audit(1500000.0); }
}

// ARTICLE 7. FREE EXCHANGE, WITH ENOUGH AND AS GOOD LEFT FOR OTHERS.
fn allow(a) {
    if a.kind == "buy_home" {
        if a.share >= param("proviso") { return false; }
        return true;
    }
    if a.kind == "evict" {
        // A landlord may end a few leases for cause each month. Beyond that, a broken lease is a broken contract, and is paid for.
        let first = !(a.actor in this.evictions) || this.evictions[a.actor] != this.month;
        this.evictions[a.actor] = this.month;
        return if first && a.share <= 0.01 { 0.0 } else { param("lease_damages") };
    }
    // Join whom you like, and preach for free. But whoever pays to enlist a large share of the town posts a peace bond,
    // as common law asks of anyone raising a private army. Small societies pay nothing worth noticing; the bond climbs with size.
    if a.kind == "recruit" {
        // Money already spent this month counts as members on the way (about $1,000 a head), so a blitz pays like a crowd.
        if this.enlist_month != this.month { this.enlist_month = this.month; this.enlist = #{}; }
        let spent = a.amount + if a.actor in this.enlist { this.enlist[a.actor] } else { 0.0 };
        this.enlist[a.actor] = spent;
        let share = (a.members + spent / 1000.0) / this.pop / 0.05;
        return if share < 0.2 { 0.0 } else { a.amount * share * share };
    }
    if a.kind == "contract" { return a.amount <= 100000.0; }
    if a.kind == "register_voters" { return a.amount <= 100.0; }
    true
}

// ARTICLE 8. FORCE AND FRAUD.
fn exposed(name, what) {
    let n = 1;
    if name in this.convictions { n = this.convictions[name] + 1; }
    this.convictions[name] = n;
    fine(name, 0.5);
    jail(name, if n == 1 { 24 } else if n == 2 { 60 } else { 120 });
    if n > 1 { ban(name); take_homes(name, 0.5, 0.0, "coop"); jail(name, if n == 2 { 60 } else { 120 }); }
}

// ARTICLE 9. AMENDMENT AND SUNSET.
// Three quarters of a fresh jury, then three quarters of the voting people, and no clause twice in four years.
// The limits written beside each clause above cannot themselves be moved.
// Every amendment lapses after fifteen years and the founding text returns, unless each generation chooses it again.
// Power that crept in during a panic has to win its case twice.
fn ratify(p) {
    if p.param in this.amended && this.month - this.amended[p.param] < 48 { return false; }
    summon();
    let ok = vote_amend("jury", p, 0.75) && vote_amend("people", p, 0.75);
    dismiss();
    if ok { this.amended[p.param] = this.month; }
    ok
}
