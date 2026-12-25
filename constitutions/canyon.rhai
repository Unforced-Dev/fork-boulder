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
    this.voice = #{};       // what each speaker has paid for advertising over a rolling year
    this.petitions = #{};   // month each clause, and each sponsor, last came before the people
    this.trust = 0.55;
    this.mercy = 0.0;        // share of wage and sales tax forgiven this quarter
    this.storm = 0.0;        // how far taxes stand from the people's rates (0) toward the storm rates (1)
    this.chosen = #{};      // the rates the people chose, kept safe while a storm levy runs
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
// Each line is: tax, the most the people may set, and the storm rate (see below).
fn taxes() { [
    ["tax_income",   0.25, 0.26],
    ["tax_sales",    0.15, 0.13],
    ["tax_property", 0.01, 0.016],
    ["tax_payroll",  0.10, 0.13],
    ["tax_profit",   0.20, 0.22],
] }
fn levy(name, ceiling, short) {
    let now = lever(name);
    if !short { legislate(name, 0.0, now, "jury", 0.5, 0.02); }
    if lever(name) >= now { legislate(name, now, ceiling, "people", param("tax_majority"), 0.05); }
}

// THE STORM LEVY. A tax cut in fat years is a loan from lean ones. The rates the people chose are written down and kept; when
// the books cannot carry the ordinary duties of Article 4, or the reserve runs thin, every tax moves together, by the same share of the way, from the
// chosen rate toward its storm rate. No single base has to carry the town, so losing one, to a bust or to an
// advertiser, does not sink it. Nobody votes the storm levy in, and nobody can keep it: when the reserve is rebuilt it
// recedes by formula, and the people's own rates return exactly as they left them.
fn set_storm(share) {
    this.storm = if share < 0.0 { 0.0 } else if share > 1.0 { 1.0 } else { share };
    for t in taxes() {
        let own = this.chosen[t[0]];
        let rate = if t[2] > own { own + (t[2] - own) * this.storm } else { own };
        // What a household pays on its wages and its groceries is what mercy forgives.
        if t[0] == "tax_income" || t[0] == "tax_sales" { rate *= 1.0 - this.mercy; }
        rule(t[0], rate);
    }
}

// MERCY. We keep a reserve, not a hoard, and we give no official an emergency power. When the town is grieving, whatever the
// cause and whether or not anyone has a name for it, the state's first duty is to take less. Every quarter in which grievance
// is high and more than six weeks of spending lie in the bank, part of the tax on wages and purchases is forgiven: the
// fuller the chest the larger the part, four fifths at most. An empty chest forgives nothing, so mercy is never borrowed.
fn grieving(s) { s.grievance > 0.40 }
fn weigh_mercy(s) {
    let m = if s.month > 0 && grieving(s) && s.debt < 1.0 { (s.treasury / s.spending - 1.5) * 0.25 } else { 0.0 };
    this.mercy = if m < 0.0 { 0.0 } else if m > 0.8 { 0.8 } else { m };
}

// One more tax needs no vote, and that is ground rent. Nobody made the land, so its rent is the natural fund for the common bills:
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
// The middle figure is about what the town had on its first day, or a little more. A jury can be talked into neglect by
// whoever pays for the loudest advice, so it may argue about improvements, but it may not starve a duty while there is money to do it.
// The last figure keeps any majority from growing a bureaucracy.
// Clinics have the most generous ceiling, because a healthy town is the one that comes through a calamity nobody foresaw.
fn duties() { [
    ["courts",      55.0,  55.0, 100.0],
    ["safety",     100.0, 120.0, 160.0],
    ["mitigation",  25.0,  45.0,  60.0],
    ["infra",      110.0, 160.0, 240.0],
    ["education",  130.0, 240.0, 300.0],
    ["health",     200.0, 340.0, 540.0],
] }
fn cost() { let c = 0.0; for d in duties() { c += lever(d[0]); } c }

fn yearly(s) {
    let before = cost();
    summon();
    let short = s.month > 0 && (s.debt > 0.0 || s.treasury < s.spending * 3.0 || s.revenue < s.spending * 1.03 || this.storm > 0.0);
    // The people's business is done on their own rates; the storm levy is laid on top afterwards.
    for t in taxes() {
        if t[0] in this.chosen { rule(t[0], this.chosen[t[0]]); }
        levy(t[0], t[1], short);
        this.chosen[t[0]] = lever(t[0]);
    }
    // The levy rises fastest while a real debt stands. It also rises when ground rent is at its ceiling and either the duties
    // still sit below their ordinary level or less than three months of spending are left in the bank: the time to refill the
    // chest is before the next calamity. It recedes, more slowly, once six months are saved.
    let ordinary = 0.0;
    for d in duties() { ordinary += d[2]; }
    let spent = s.month > 0 && lever("tax_land") >= param("ground_rent_ceiling") - 0.001;
    let starved = spent && before < ordinary - 1.0;
    let thin = spent && s.treasury < s.spending * 3.0;
    let owing = s.debt > s.spending * 0.5;
    let step = if owing { 0.3 } else if starved { 0.2 } else if thin { 0.15 } else if s.debt < 1.0 && s.treasury > s.spending * 6.0 { -0.1 } else { 0.0 };
    this.weigh_mercy(s);
    this.set_storm(this.storm + step);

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

    if s.month > 0 { if this.mercy == 0.0 { ground_rent(s); } trim(s, before); }
}

// ARTICLE 5. LIVE WITHIN YOUR MEANS. A jury may wish for more than the town earns; the Compact then trims
// every wish by the same share, never below what the state owes in hard times. The same rule is applied again every
// quarter while the town is in debt, because a bust does not wait for January. If debt passes half of what anyone
// will lend, even the hard-times floors give way by a quarter: a smaller promise kept beats a larger one broken.
// Savings above two months are there to keep promises whole: they may be spent over two years, or over eight months in a time of grief.
fn trim(s, before) {
    let plan = s.spending + (cost() - before) * s.pop * 1.05;
    let means = s.revenue * if s.debt > 0.0 { 0.97 } else { 1.0 };
    let spare = s.treasury - s.spending * 2.0;
    if s.debt < 1.0 && spare > 0.0 { means += spare / if grieving(s) { 8.0 } else { 24.0 }; }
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
    for k in this.voice.keys() { this.voice[k] = this.voice[k] * 11.0 / 12.0; }  // a rolling year: no fresh allowance on New Year's Day
    if s.pop > 0.0 { this.pop = s.pop; }
    // Money the state does not need goes back, the same sum to every adult.
    if s.debt < 1.0 && s.treasury > s.spending * 14.0 { dividend((s.treasury - s.spending * 14.0) * 0.25 / s.pop); }
    if s.month % 3 == 0 { 
        open_registry();
        if s.month % 12 != 0 {   // the quarterly look at the books; January's is done in yearly()
            this.weigh_mercy(s);
            this.set_storm(this.storm);
            if s.debt > 0.0 { trim(s, cost()); }
        }
    }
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

// There is no emergency article, on purpose. We tried a quarantine power again before this text was frozen, and in
// the frailest town it did help against epidemics, a little more than mercy does. We still decline it. A state with no emergency powers has none to hand to whoever raises a false alarm.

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
    // further dollar owes the town a levy that grows with the square of what that one purse has already spent in the past year or so.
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
        // Money already spent this month counts as members on the way, so a blitz pays like a crowd. A head costs about $1,000
        // in a trusting town and far less in a bitter one, so the bond bites sooner when people are easily led.
        let head = if this.trust >= 0.5 { 1000.0 } else if this.trust > 0.15 { this.trust * 2000.0 } else { 300.0 };
        let spent = tally(this.enlist, a.actor, a.amount);
        this.enlist[a.actor] = spent;
        let share = (a.members + spent / head) / this.pop;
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
