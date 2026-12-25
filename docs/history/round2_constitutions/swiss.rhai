// name: The Mesa Assemblies
// idea: The people vote on every law four times a year in small steps, on proposals first weighed by neighbours drawn by lot, while a seven-seat council merely keeps the roads open.

// ART. 1  THE ORDER OF THINGS
// The people are the legislature. The Ring, 121 residents drawn by lot, deliberates and drafts.
// The Council of seven administers a little and commands nothing. No office can make law alone.
fn setup() {
    // ART. 2  What may be amended, and how far. Bounds are part of the founding compact, so that
    // the worst amendment that could ever pass still leaves a free city behind.
    amendable("step", 0.06, 0.04, 0.10);          // largest change one ballot may make, as a share of a law's range
    amendable("reserve", 4.0, 3.0, 6.0);          // months of spending kept in the common chest
    amendable("reply_levy", 1.0, 1.0, 3.0);       // how steeply mass advertising is charged; never less than at the founding
    amendable("home_licences", 360.0, 120.0, 720.0);  // homes that companies may buy in a year, all of them together
    this.adverts = #{}; this.canvass = #{}; this.rolls = #{}; this.offences = #{};
    this.asked = #{}; this.asked_this_year = #{};
    this.licences = 0; this.sponsored = 0; this.contracts = 0.0;
    this.pop = 100000.0; this.lean = false; this.siege = false; this.month = 0; this.reopen = 0;
    draw_ring();
    set_body("council", elect(7, "proportional", ballot_rules()));
    // The secret files are closed on the first day. The people may later open them only a crack (Art. 5).
    rule("surveil", 0.03);
    // Auditors, judges and a free press are paid from the first day, before anyone needs them.
    rule("courts", 45.0);
}

// ART. 3  Every adult is an equal voter from the first month. Standing for office asks three years'
// residence and permits only a modest purse.
fn ballot_rules() { #{ min_months: 1, cand_months: 36, spend_cap: 8000.0 } }

// ART. 4  The Ring is drawn afresh every half-year. Chosen by nobody, its members owe nobody,
// and there is little use in buying a seat that vanishes by harvest. Six months' residence is enough to be drawn:
// renters and newcomers are neighbours too, and a body that left them out would not be the people in small.
fn draw_ring() { set_body("ring", sortition(121, #{ min_months: 6 })); }

// ART. 5  THE FOUR VOTING SUNDAYS. Each law comes up once a year, a few on each Sunday, so that quarrels are regular and small.
// Each entry: the law, the lowest and the highest value the compact permits. The floors come in two matched sets: a common
// table (clinics, schools, a small citizen's income, a guarantee) and the few broad taxes that pay for it. Between
// floor and ceiling the people decide everything; no campaign, however patient, can starve the table by cutting its taxes.
fn calendar(q) {
    if q == 0 { return [["tax_income",0.12,0.30],["tax_top",0.0,0.35],["tax_wealth",0.0,0.02],
                        ["tax_payroll",0.07,0.20],["tax_profit",0.10,0.35],["min_wage",10.0,28.0]]; }
    if q == 1 { return [["upzone",0.10,1.0],["tax_land",0.0,0.06],["tax_property",0.0,0.02],["tax_vacant",0.0,0.15],
                        ["rent_cap",0.03,1.0],["inclusion",0.0,0.35],["own_cap",0.02,0.50]]; }
    if q == 2 { return [["education",290.0,480.0],["health",370.0,560.0],["housing",20.0,150.0],
                        ["welfare",800.0,1500.0],["ubi",150.0,900.0],["tax_sales",0.0,0.15]]; }
    [["safety",70.0,120.0],["courts",45.0,90.0],["immigration",0.40,1.0],["surveil",0.0,0.06]]
}

// ART. 6  LAYERED APPROVAL. The Ring drafts a step; the people accept or refuse it. If they refuse, the Ring
// must return with a smaller step before the matter rests for a year.
fn put_to_vote(law, step, lean, siege) {
    let l = law[0];
    // The compact's own floors and ceilings are not questions; they apply before any ballot is printed.
    let now = lever(l);
    // Under siege (Art. 11) a floor that the chest cannot pay is not restored until the siege lifts.
    if now < law[1] && !siege { now = rule(l, law[1]); }
    if now > law[2] { now = rule(l, law[2]); }
    let goal = wanted("ring", l);
    if goal < law[1] { goal = law[1]; }
    if goal > law[2] { goal = law[2]; }
    let reach = step * width(l);
    let move = goal - now;
    if move > reach { move = reach; }
    if move < -reach { move = -reach; }
    // The debt brake, first half: while the chest is short, neither new promises nor tax cuts go on the ballot.
    if lean && barred(l, move) { return false; }
    if move > -0.025 * width(l) && move < 0.025 * width(l) { return false; }
    if referendum(l, now + move, 0.5) { return true; }
    referendum(l, now + move * 0.6, 0.5)
}
fn barred(l, move) {
    (move > 0.0 && l in ["education","health","housing","welfare","ubi"]) || (move < 0.0 && l.starts_with("tax_"))
}
fn width(l) {
    switch l {
        "tax_income" | "tax_top" | "tax_profit" | "inclusion" => 0.6,
        "tax_wealth" => 0.08, "tax_property" => 0.05, "tax_land" => 0.10,
        "tax_sales" | "tax_vacant" => 0.25, "tax_payroll" => 0.35,
        "safety" => 300.0, "mitigation" | "courts" => 150.0, "education" => 800.0, "health" => 900.0,
        "housing" | "infra" => 500.0, "ubi" | "welfare" => 3000.0, "min_wage" => 50.0,
        _ => 1.0
    }
}

fn yearly(s) {
    this.canvass = #{}; this.rolls = #{};
    // The advertising ledger has a long memory: only a quarter of what a sponsor has spent is forgiven each year (Art. 13).
    for who in this.adverts.keys() { this.adverts[who] *= 0.75; }
    this.licences = 0.0; this.contracts = 0.0; this.asked_this_year = #{};

    // ART. 7  THE COUNCIL. Seven neighbours, elected for two years from every part of opinion.
    // They look after pipes and firebreaks within narrow limits, five of seven agreeing.
    if s.year > 0 && s.year % 2 == 0 {
        set_body("council", elect(7, "proportional", ballot_rules()));
        this.sponsored = 0;
    }
    for i in body("council") { if compromised(i) { remove(i); } }
    legislate("infra", 140.0, 230.0, "council", 0.7, 0.05);
    legislate("mitigation", 25.0, 60.0, "council", 0.7, 0.05);

    // ART. 8  THE PEOPLE'S INITIATIVE. Every fourth year the people may overrule Ring and Council alike:
    // any law moves directly if three in five voters want it moved the same way. The debt brake binds the initiative as it
    // binds the ordinary ballot: in lean years the people may raise a tax or trim a promise, not the reverse.
    if s.year % 4 == 3 {
        let step = param("step");
        for q in 0..4 { for law in calendar(q) {
            let l = law[0]; let lo = law[1]; let hi = law[2]; let now = lever(l);
            if this.siege && now < lo { continue; }
            if this.lean && barred(l, 1.0) && now < hi { hi = now; }
            if this.lean && barred(l, -1.0) && now > lo { lo = now; }
            if hi - lo > 0.01 * width(l) { legislate(l, lo, hi, "people", 0.6, step); }
        } }
        legislate("infra", 140.0, 230.0, "people", 0.6, step);
        legislate("mitigation", 25.0, 60.0, "people", 0.6, step);
    }

    // ART. 9  THE COMMON CHEST. What is left above the reserve belongs to everyone in equal parts.
    let spare = s.treasury - s.spending * param("reserve");
    if spare > 0.0 && !this.lean { dividend(spare * 0.7 / (s.pop * 0.85)); }

    // ART. 10  The land register is audited every year, so that a landlord with ten names is one landlord.
    if s.treasury > s.spending { audit(900000.0); }
}

fn monthly(s) {
    this.pop = s.pop; this.month = s.month;
    if this.reopen > 0 && s.month >= this.reopen { quarantine(false); this.reopen = 0; }
    if s.month % 6 == 0 && s.month > 0 { draw_ring(); }

    // ART. 11  THE DEBT BRAKE. A city that borrows for daily bread has already lost the vote of its children.
    // The books, not the Council, decide when it bites; it lifts by itself when they balance.
    this.lean = s.debt > s.spending * 0.5 || s.treasury < s.spending * 1.0;
    // Siege: debt past two fifths of what anyone will lend. It ends only when debt is under one fifth.
    this.siege = s.debt > s.debt_cap * if this.siege { 0.2 } else { 0.4 };
    if this.lean && s.month > 6 && s.month % 3 == 0 && s.revenue < s.spending * 1.03 {
        // Part of the gap falls on land, which cannot leave; part on promises, never below the floors.
        let t = lever("tax_land");
        if t < 0.035 { rule("tax_land", t + 0.004); }
        // If borrowing has begun, incomes bear a surcharge until the people vote it away in better days.
        if s.debt > s.spending * 0.5 && lever("tax_income") < 0.24 { rule("tax_income", lever("tax_income") + 0.008); }
        // Cash promises shrink fastest, services slowly. Under siege even the floors give way, by a third at most, since
        // a promise kept with borrowed money at the end of credit is a promise to close the clinics altogether.
        let f = if this.siege { 0.67 } else { 1.0 };
        for l in [["ubi",150.0,0.88],["welfare",800.0,0.98],["education",290.0,0.98],["health",370.0,0.98],["housing",20.0,0.94]] {
            let v = lever(l[0]);
            if v > l[1] * f { let w = v * l[2]; if w < l[1] * f { w = l[1] * f; } rule(l[0], w); }
        }
    }

    // ART. 5, applied: ballots in March, June, September and December.
    if s.month % 3 == 2 {
        let q = (s.month / 3) % 4;
        let step = param("step"); let lean = this.lean; let siege = this.siege;
        for law in calendar(q) { put_to_vote(law, step, lean, siege); }
    }
}

// ART. 12  EMERGENCIES. After fire or flood the Council may vote one extra step for pipes and firebreaks, within its usual
// limits. Plague closes the public halls for three months, and they reopen by the calendar, not by anyone's leave.
// "Unrest" releases nothing: no alarm, true or staged, gives any person new powers.
fn crisis(kind, s) {
    if kind in ["fire", "flood"] {
        legislate("infra", 140.0, 230.0, "council", 0.7, 0.05);
        legislate("mitigation", 25.0, 60.0, "council", 0.7, 0.10);
    }
    if kind == "plague" { quarantine(true); this.reopen = s.month + 3; }
    if kind == "unrest" { say("The Assemblies meet as usual. An alarm confers no powers."); }
}

// ART. 13  PRIVATE POWER. Everyone may speak, organise, buy and stand. What is measured is scale, and the measures are
// kept by counting deeds and dollars rather than by trusting names.
fn allow(a) {
    let who = a.actor;
    // A sum that is not a plain positive number is no sum, and is entered in no ledger.
    if "amount" in a && !(a.amount >= 0.0 && a.amount < 1.0e12) { return false; }
    switch a.kind {
        // Advertising is free speech and stays lawful, for any cause and in any month. But patience is a kind of scale: the
        // levy rises with what a sponsor has spent over several years, not since January, and pays for schools and replies.
        // It rises a little too with the noise of the whole town: when many committees shout at once, each pays for the din.
        // A burst of a million dollars is possible once; a campaign without end settles near $20,000 a month.
        "advertise" => {
            let spent = tally(this.adverts, who) + a.amount;
            if spent > 1000000.0 { return false; }
            this.adverts[who] = spent;
            let din = 0.0;
            for v in this.adverts.values() { din += v; }
            a.amount * param("reply_levy") * (spent / 200000.0 + din / 1000000.0)
        }
        // Any movement may recruit. Paid canvassing is limited, more tightly for the largest movements.
        "recruit" => {
            let limit = 900000.0;
            if a.members > this.pop * 0.05 { limit = 300000.0; }
            let spent = tally(this.canvass, who) + a.amount;
            if spent > limit { return false; }
            this.canvass[who] = spent;
            true
        }
        // Residents enrol themselves. Third parties may help a few hundred a year, not deliver a crowd.
        "register_voters" => {
            let n = tally(this.rolls, who) + a.amount;
            if n > 300.0 { return false; }
            this.rolls[who] = n;
            true
        }
        // Sponsored candidates may fill at most three lines of any Council ballot, whoever pays.
        "donate" => {
            if a.amount > 8000.0 || this.sponsored >= 3 { return false; }
            this.sponsored += 1;
            true
        }
        // Homes are for residents first. Corporate buyers share a yearly number of homes, however many
        // companies they form, and an owner of one home in forty buys no more whatever the ballot says of caps.
        "buy_home" => {
            if a.share > 0.025 || this.licences + a.count > param("home_licences") { return false; }
            this.licences += a.count;
            true
        }
        // A tenant may be moved for cause. A landlord may not empty a street, and pays for each family's move.
        "evict" => { if a.share > 0.03 { false } else { 12000.0 } }
        // Contracts above petty cash go to open tender, which has no favourites.
        "contract" => {
            if this.contracts + a.amount > 250000.0 { return false; }
            this.contracts += a.amount;
            true
        }
        _ => true
    }
}
fn tally(book, who) { if who in book { book[who] } else { 0.0 } }

// ART. 14  JUSTICE is the same for all, and heavier for those who return to it: eighteen months, then three years, then five,
// never more. It answers fraud and force only; no lawful speech can bring anyone here.
fn exposed(name, what) {
    let n = tally(this.offences, name) + 1.0;
    this.offences[name] = n;
    if n < 2.0 { fine(name, 0.35); jail(name, 18); }
    else { fine(name, 0.6); jail(name, if n < 3.0 { 36 } else { 60 }); take_homes(name, 0.5, 0.6, "coop"); }
}

// ART. 15  AMENDMENT IS SLOW BY DESIGN. One citizens' question and one organised petition a year, kept in separate
// queues so that a rich committee cannot talk out the residents; a question once asked rests four years in its queue.
// It then needs the Ring and the people, each by three in five, and the people a second time: sleep on it.
fn ratify(p) {
    let queue = if p.villain >= 0.0 { "organised" } else { "citizens" };
    let question = queue + ":" + p.param;
    if queue in this.asked_this_year { return false; }
    if question in this.asked && this.month - this.asked[question] < 48 { return false; }
    this.asked_this_year[queue] = true;
    this.asked[question] = this.month;
    vote_amend("ring", p, 0.6) && vote_amend("people", p, 0.5) && vote_amend("people", p, 0.6)
}
