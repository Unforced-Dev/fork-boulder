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
    ["ground_rent_ceiling", 0.04,    0.03,    0.05],    // most the town may ever charge for bare land, a year
    ["proviso",             0.02,    0.01,    0.04],    // largest share of the town one owner may buy up
    ["lease_damages",       30000.0, 15000.0, 60000.0], // owed for each lease broken by a mass eviction
    ["free_voice",         120000.0, 60000.0, 250000.0],// paid advertising a speaker may buy each year before the levy starts
    ["recruit_stop",        0.05,    0.03,    0.08],    // share of the town past which a society may no longer pay recruiters
] }

fn setup() {
    for r in rights() { amendable(r[0], r[1], r[2], r[3], r[0]); }
    for r in rules()  { amendable(r[0], r[1], r[2], r[3]); }
    this.convictions = #{};
    this.amended = #{};     // month each clause was last changed
    this.month = 0;
    this.evictions = #{};   // last month each landlord ended leases
    this.enlist = #{};      // what each society has paid recruiters this month
    this.names = #{};       // names each sponsor has put on the roll this month
    this.voice = #{};       // what each speaker has paid for advertising this year
    this.petitions = #{};   // month each clause, and each sponsor, last came before the people
    this.trust = 0.55;
    this.homes = 48000.0;
    this.pop = 100000.0;
    for r in rights() { rule(r[0], r[1]); }
    electorate(#{ min_months: 6 });  // the same short residence for a voter as for a juror, so a roll cannot be padded overnight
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
// In good years it also fills a reserve worth one year of spending, so a bust is paid for by the boom before it, not by debt.
fn ground_rent(s) {
    let base = s.homes * s.home_price * 0.58 / 12.0;
    let gap = s.spending * 1.02 - s.revenue;
    if s.debt > 0.0 { gap += s.debt / 60.0; }
    if s.treasury < s.spending * 12.0 { gap += s.spending * 0.05; } else { gap -= s.spending * 0.05; }
    let step = gap / base;
    if step > 0.006 { step = 0.006; }
    if step < -0.003 { step = -0.003; }
    let next = lever("tax_land") + step;
    if next < 0.0 { next = 0.0; }
    rule("tax_land", if next > param("ground_rent_ceiling") { param("ground_rent_ceiling") } else { next });
}

// ARTICLE 4. THE FEW THINGS WE DO TOGETHER.
// Courts, constables and flood works protect person and property. Schooling and clinics exist as a floor under people.
// Each line is: duty, the least the state owes in hard times, the least a jury may choose in ordinary times, the most ever.
// The middle figure is about what the town had on its first day. A jury can be talked into neglect by whoever pays for
// the loudest advice, so it may argue about improvements, but it may not starve a duty while there is money to do it.
// The last figure keeps any majority from growing a bureaucracy.
fn duties() { [
    ["courts",      55.0,  55.0, 100.0],
    ["safety",     100.0, 120.0, 160.0],
    ["mitigation",  25.0,  35.0,  60.0],
    ["infra",      110.0, 160.0, 200.0],
    ["education",  130.0, 240.0, 300.0],
    ["health",     200.0, 320.0, 380.0],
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
    // A debt is a promise already made, and so is a duty written in Article 4. When a serious debt stands, or when ground rent
    // is already at its ceiling and the duties still sit below their ordinary level, the flat rate rises a point a year by
    // formula, to 20% at most (24% for debt). Once the reserve is rebuilt it comes down the same way, to where juries set it.
    // This is the only tax that needs no two-thirds vote.
    let rate = lever("tax_income");
    let ordinary = 0.0;
    for d in duties() { ordinary += d[2]; }
    let starved = before < ordinary - 1.0 && lever("tax_land") >= param("ground_rent_ceiling") - 0.001;
    let limit = if s.debt > s.debt_cap * 0.15 { 0.24 } else if s.month > 0 && starved { 0.20 } else { 0.0 };
    if rate < limit { rule("tax_income", if rate + 0.01 > limit { limit } else { rate + 0.01 }); }
    if s.debt < 1.0 && s.treasury > s.spending * 9.0 && rate > 0.15 { rule("tax_income", rate - 0.01); }

    for d in duties() { legislate(d[0], d[2], d[3], "jury", 0.5); }
    legislate("welfare",    700.0, 1400.0, "jury", 0.5);  // one plain hardship guarantee in place of many programmes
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

    if s.month > 0 { ground_rent(s); trim(s, before); }
}

// ARTICLE 5. LIVE WITHIN YOUR MEANS. A jury may wish for more than the town earns; the Compact then trims
// every wish by the same share, never below what the state owes in hard times. The same rule is applied again every
// quarter while the town is in debt, because a bust does not wait for January. If debt passes half of what anyone
// will lend, even the hard-times floors give way by a quarter: a smaller promise kept beats a larger one broken.
fn trim(s, before) {
    let plan = s.spending + (cost() - before) * s.pop * 1.05;
    let means = s.revenue * if s.debt > 0.0 { 0.97 } else { 1.0 };
    let spare = s.treasury - s.spending * 2.0;
    if s.debt < 1.0 && spare > 0.0 { means += spare / 48.0; }  // a reserve above two months is spent over four years, no faster
    if plan <= means { return; }
    let give = if s.debt > s.debt_cap * 0.5 { 0.75 } else { 1.0 };
    let floor = 0.0;
    for d in duties() { floor += d[1] * give; }
    let over = (plan - means) / (s.pop * 1.05);
    let room = cost() - floor;
    let keep = if room > 1.0 && over < room { 1.0 - over / room } else { 0.0 };
    for d in duties() { rule(d[0], d[1] * give + (lever(d[0]) - d[1] * give) * keep); }
}

fn monthly(s) {
    this.month = s.month;
    this.trust = s.trust;
    if s.homes > 0.0 { this.homes = s.homes; }
    this.enlist = #{};
    this.names = #{};
    if s.month % 12 == 0 { this.voice = #{}; }
    if s.pop > 0.0 { this.pop = s.pop; }
    // Money the state does not need goes back, the same sum to every adult.
    if s.debt < 1.0 && s.treasury > s.spending * 14.0 { dividend((s.treasury - s.spending * 14.0) * 0.25 / s.pop); }
    if s.month % 3 == 0 { open_registry(); if s.month % 12 != 0 && s.debt > 0.0 { trim(s, cost()); } }
}

// ARTICLE 6. AN OPEN REGISTRY.
// Own what you like, but own it in your own name. Auditors test the deeds every quarter, and a name hiding behind a shell
// is struck out and shown. A title held by deceit is no title: whatever the unmasked owner holds beyond the proviso
// passes to the tenants who live there. An owner who hid nothing is never touched by this article.
fn holdings() { let h = #{}; for o in owners() { h[o.name] = o.share; } h }
fn open_registry() {
    let before = holdings();
    if audit(1500000.0).is_empty() { return; }
    let most = param("proviso");
    for o in owners() {
        let was = if o.name in before { before[o.name] } else { 0.0 };
        if o.share > was + 0.0001 && o.share > most { take_homes(o.name, (o.share - most) / o.share, 0.0, "coop"); }
    }
}

// There is no emergency article, on purpose. We tried a one-year quarantine power in rehearsal and it saved nothing we could
// measure. A state with no emergency powers has none to hand to whoever raises a false alarm.

// ARTICLE 7. FREE EXCHANGE, WITH ENOUGH AND AS GOOD LEFT FOR OTHERS.
// Adds an amount to a person's running account and returns the new total.
fn tally(book, who, amount) { (if who in book { book[who] } else { 0.0 }) + amount }

fn allow(a) {
    if a.kind == "buy_home" { return a.share + a.count / this.homes <= param("proviso"); }
    if a.kind == "evict" {
        // A landlord may end a few leases for cause each month. Beyond that, a broken lease is a broken contract, and is paid for.
        let first = !(a.actor in this.evictions) || this.evictions[a.actor] != this.month;
        this.evictions[a.actor] = this.month;
        return if first && a.share <= 0.01 { 0.0 } else { param("lease_damages") };
    }
    // Say anything, to anyone, at any time. Only the bought megaphone is priced: a modest yearly sum is free, and past it each
    // further dollar owes the town a levy that grows with the square of what that one purse has already spent this year.
    // Nobody is ever silenced or judged by what they say, and nobody can own the whole conversation for a century.
    if a.kind == "advertise" {
        let spent = tally(this.voice, a.actor, a.amount);
        this.voice[a.actor] = spent;
        let loud = spent / param("free_voice");
        return if loud <= 1.0 { 0.0 } else { a.amount * loud * loud };
    }
    // Join whom you like, and preach for free. But whoever pays to enlist a large share of the town posts a peace bond,
    // as common law asks of anyone raising a private army. Small societies pay nothing worth noticing; the bond climbs with
    // size, and past the stop no sum buys more: a society that large can grow by persuasion alone.
    if a.kind == "recruit" {
        // Money already spent this month counts as members on the way (about $1,000 a head), so a blitz pays like a crowd.
        let spent = tally(this.enlist, a.actor, a.amount);
        this.enlist[a.actor] = spent;
        let share = (a.members + spent / 1000.0) / this.pop;
        if share > param("recruit_stop") { return false; }
        return if share < 0.01 { 0.0 } else { a.amount * (share / 0.05) * (share / 0.05) };
    }
    if a.kind == "contract" { return a.amount <= 100000.0; }
    // Helping neighbours onto the roll is welcome, a hundred a month for each sponsor, however the requests are divided.
    if a.kind == "register_voters" {
        this.names[a.actor] = tally(this.names, a.actor, a.amount);
        return this.names[a.actor] <= 100.0;
    }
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
// To bend a right in Article 1 takes four fifths of each: a right that three neighbours in four can vote away is only a habit.
// The limits written beside each clause above cannot themselves be moved.
// Every amendment lapses after fifteen years and the founding text returns, unless each generation chooses it again.
// Power that crept in during a panic has to win its case twice.
// A refused petition rests as long as a successful one, and each sponsor gets one hearing every two years, so a clause cannot
// be won by asking until the dice fall right. And while the town distrusts everything, the founding text stands still:
// a constitution is not to be rewritten in a rage.
fn rested(key, months) { !(key in this.petitions) || this.month - this.petitions[key] >= months }
fn ratify(p) {
    if this.trust < 0.40 || !this.rested("clause " + p.param, 48) || !this.rested("sponsor " + p.sponsor, 24) { return false; }
    this.petitions["clause " + p.param] = this.month;
    this.petitions["sponsor " + p.sponsor] = this.month;
    let most = if rights().some(|r| r[0] == p.param) { 0.8 } else { 0.75 };
    summon();
    let ok = vote_amend("jury", p, most) && vote_amend("people", p, most);
    dismiss();
    if ok { this.amended[p.param] = this.month; }
    ok
}
