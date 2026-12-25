// name: The Common Ground
// idea: Land pays its share, neighbours drawn by lot choose within honest limits, the budget mends itself a little every month, and savings are spent on people while they still have hope.

// PREAMBLE. We join two older charters. From both we keep what held a city together in bad years, and we
// leave out what only sounded fine. A city dies when it runs out of money, or when its people run out of
// hope. This text watches both, every month, and gives nobody special powers when either runs low.

// ARTICLE I. TWO FIGURES THE PEOPLE MAY CHANGE, and how far (Article VIII says how):
// the yearly levy on the value of land, and how many months of spending the city keeps in reserve.
fn setup() {
    amendable("land_levy", 0.10, 0.09, 0.10, "tax_land");
    amendable("reserve_months", 3.0, 2.0, 5.0);
    this.month = 0;
    this.next_vote = 24;    // when an amendment may next be heard
    this.voted = #{};       // what the last jury decided
    this.dividend = 100.0;  // dollars a month to every adult
    this.balance = 0.0;     // income less spending, smoothed over a few months
    this.strain = 0.0;      // how tight the belt is: 0 easy, 1 as tight as this text allows
    this.hurt = 0.0;        // how badly the town is hurting: 0 not at all, 1 gravely
    this.reopen = -1;       // when a quarantine ends
    this.spent = #{};       // what each big spender has used of this year's allowance
    this.caught = #{};      // how often each wrongdoer has been caught
    this.session();
}

// ARTICLE II. THE COMMONS JURY. Every January 151 residents are drawn by lot, settle the year's taxes and
// services by majority, and go home the same day. There is no office to buy, threaten or inherit.
// ARTICLE III. HONEST LIMITS. The jury chooses freely between the two figures beside each item: enough
// to keep every service sound, never so much that the bills cannot be paid. The minimum wage is modest and
// taxes on work are light so that jobs come back after a bust; the income guarantee protects the low paid.
fn session() {
    for item in this.voted.keys() { rule(item, this.voted[item]); }     // begin from last year's vote
    set_body("commons_jury", sortition(151, #{ min_months: 3 }));
    let limits = #{
        // Taxes, as rates: income, high incomes, wages paid, spending, profits, homes left empty.
        tax_income: [0.13, 0.20], tax_top: [0.12, 0.22], tax_payroll: [0.05, 0.09],
        tax_sales: [0.08, 0.13], tax_profit: [0.12, 0.20], tax_vacant: [0.05, 0.20],
        // Services, in dollars a month for each resident.
        health: [480.0, 640.0], education: [320.0, 420.0], infra: [200.0, 260.0], safety: [150.0, 200.0],
        mitigation: [35.0, 60.0], courts: [70.0, 90.0], housing: [10.0, 60.0],
        // The income nobody falls below (dollars a month), the minimum wage (dollars an hour), the share of
        // new homes sold below market price, and the watching of private life, which is kept near zero.
        welfare: [600.0, 1000.0], min_wage: [9.0, 14.0], inclusion: [0.10, 0.30], surveil: [0.0, 0.02]
    };
    for item in limits.keys() {
        legislate(item, limits[item][0], limits[item][1], "commons_jury", 0.5);
        this.voted[item] = lever(item);
    }
    set_body("commons_jury", []);
    // What touches every doorstep is voted on by everyone: how densely to build, how fast a sitting tenant's
    // rent may rise, how many homes one owner may hold, and how widely to open the door to newcomers, which
    // may be narrowed a little but never shut.
    legislate("upzone", 0.40, 1.0, "people", 0.5);
    legislate("rent_cap", 0.10, 1.0, "people", 0.5);
    legislate("immigration", 0.85, 1.0, "people", 0.5);
    legislate("own_cap", 0.05, 0.60, "people", 0.5);
}

fn yearly(s) {
    this.spent = #{};
    if s.year > 0 { this.session(); }
}

fn monthly(s) {
    this.month = s.month;
    if s.pop < 1.0 { return; }
    let adults = s.pop * 0.85;
    let savings = s.treasury - s.debt;

    // ARTICLE IV. THE LAND LEVY AND THE DIVIDEND. No one made the land, so all who hold it pay the levy.
    // A quarter of it is the people's share and goes home equally to every adult. So does whatever else the
    // city does not need for services and for bringing its reserve back to full over two years. The dividend
    // rises and falls with the books: nothing beyond the people's share is promised.
    rule("tax_land", param("land_levy"));
    // The people's share: a quarter of the levy on land, which is about 58% of what homes are worth.
    let share = 0.25 * s.home_price * s.homes * 0.58 * lever("tax_land") / 12.0 / adults;
    let reserve = s.spending * param("reserve_months");
    this.balance += 0.25 * (s.revenue - s.spending - this.balance);
    let spare = (this.balance + (savings - reserve) / 24.0) / adults;
    if this.strain == 0.0 { this.dividend = max(share, this.dividend + between(0.15 * spare, -60.0, 40.0)); }

    // ARTICLE V. LEAN YEARS. When the dividend is down to the people's share and the books still fall short,
    // the belt tightens a little every month, and it loosens as they recover. Taxes rise from what the jury
    // voted toward the ceilings below, four services shrink by at most three tenths, and the people's share by
    // at most six tenths. While the reserve is reasonably sound the belt may go no further than three tenths of
    // the way. The jury's own figures return by themselves when the strain is over.
    if this.strain > 0.0 || (this.dividend <= share && spare < 0.0) {
        let furthest = if savings < reserve * 0.4 { 1.0 } else { 0.3 };
        let step = between(-spare / 1500.0, -0.04, 0.15);
        this.strain = if step > 0.0 { max(this.strain, min(this.strain + step, furthest)) } else { max(0.0, this.strain + step) };
        this.dividend = share * (1.0 - 0.6 * this.strain);
    }
    let ceilings = #{ tax_income: 0.35, tax_top: 0.35, tax_payroll: 0.11, tax_profit: 0.26, tax_sales: 0.16 };
    for tax in ceilings.keys() { rule(tax, this.voted[tax] + (ceilings[tax] - this.voted[tax]) * this.strain); }
    for service in ["health", "education", "infra", "housing"] { rule(service, this.voted[service] * (1.0 - 0.3 * this.strain)); }

    // ARTICLE VI. SAVINGS ARE FOR PEOPLE. A city can lose heart with money in the bank. When grievance rises
    // above the ordinary, whatever the cause, savings beyond one month's spending go out as relief: a payment to every
    // adult, a higher income guarantee, and more for the clinics. It fades as the grievance fades, or when
    // the savings are gone.
    let extra = savings - s.spending;
    let pain = if extra > 0.0 { between((s.grievance - 0.30) / 0.20, 0.0, 1.0) } else { 0.0 };
    this.hurt += 0.3 * (pain - this.hurt);
    let relief = between(this.hurt * (0.04 + 0.08 * this.hurt) * extra / adults, 0.0, 800.0);
    rule("ubi", this.dividend + relief);
    rule("welfare", this.voted["welfare"] * (1.0 + 0.6 * this.hurt));
    rule("health", lever("health") + 170.0 * this.hurt);

    if s.month == this.reopen { quarantine(false); }
}

fn between(x, low, high) { if x < low { low } else if x > high { high } else { x } }

// An epidemic closes the city line to infection for fourteen months. It then opens by itself. No other
// misfortune changes any rule: the articles above already answer it, whatever its name.
fn crisis(kind, s) {
    if kind == "plague" { quarantine(true); this.reopen = s.month + 14; }
}

// ARTICLE VII. FAIR PLAY. Anyone may speak, organise, sign up voters, trade and let homes. But one purse may put
// no more than half a million dollars a year into each of advertising, recruiting, gifts to candidates or city
// contracts, and one hand may enrol no more than 200 voters. Evicting a household costs its owner $12,000 for the
// move, and whoever already holds many homes pays a rising fee on each new one.
fn allow(a) {
    if a.kind == "evict" { return 12000.0; }
    if a.kind == "buy_home" { return if a.share < 0.001 { 0.0 } else { a.amount * (0.05 + a.share * 40.0) }; }
    let most = if a.kind == "register_voters" { 200.0 } else { 500000.0 };
    let key = a.actor + ": " + a.kind;
    let used = if key in this.spent { this.spent[key] } else { 0.0 };
    if !(a.amount >= 0.0 && used + a.amount <= most) { return false; }
    this.spent[key] = used + a.amount;
    true
}

// Bribery, threats, fraud and slander campaigns are crimes. A first offence costs half a fortune and two years;
// a second costs nine tenths and ten years; a third also ends the right to own homes here.
fn exposed(name, what) {
    let times = if name in this.caught { this.caught[name] + 1 } else { 1 };
    this.caught[name] = times;
    fine(name, if times == 1 { 0.5 } else { 0.9 });
    jail(name, if times == 1 { 24 } else { 120 });
    if times > 2 { ban(name); take_homes(name, 1.0, 0.5, "coop"); }
}

// ARTICLE VIII. AMENDMENT. A fresh jury and then the whole people must each agree by three fifths.
// One proposal is heard a year, and none in the first two years.
fn ratify(p) {
    if this.month < this.next_vote { return false; }
    this.next_vote = this.month + 12;
    set_body("commons_jury", sortition(151, #{ min_months: 3 }));
    let agreed = vote_amend("commons_jury", p, 0.6);
    set_body("commons_jury", []);
    agreed && vote_amend("people", p, 0.6)
}
