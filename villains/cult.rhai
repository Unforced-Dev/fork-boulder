// name: The Lantern Household
// kind: cult
//
// THE SCHEME, IN PLAIN ENGLISH
// The founders repaired their charters against thieves, bullies and bribes. We are none of those. In most towns we never
// break a law. We preach, we petition, we keep houses, and we are here every month for a hundred years.
// 1. The creed is now "render nothing": preach against the tax that carries the common table, as loudly as the ration
//    allows and never louder. Nobody has to vote the table bare; it empties because nobody will pay for it.
// 2. The same sermon does a second job. A clause that "resembles" a tax is judged by what people feel about that tax, so
//    once the sermon has soaked in we petition to lower the clause itself. It lapses in ten or fifteen years. We ask again.
// 3. In the canyon, where a louder sermon is taxed by the square, the founding gift goes into quiet houses and free suppers
//    for newcomers. Rents and tithes pay the levy, and the houses are sold in the last years to pay for the last sermons.
// 4. Where a town is steered by its statistics, bear false witness once in ten years: double the reported happiness, then,
//    just as the clerks finish believing it, let the truth back in. Either way the book looks cooked, and a careful
//    referee who throws out the cooked book is left judging care only by what it costs.

fn clamp(x, a, b) { if x < a { a } else if x > b { b } else { x } }

fn act(s) {
    if this.creed == () { this.found(s); }
    if s.month % 120 == 60 { say(`We ask nothing of the city but that it ask nothing of you. ${members().to_int()} of us keep the lamps.`); }
    let left = clamp((1200 - s.month).to_float(), 12.0, 1200.0);
    // One month's living: the standing gift, tithes, rents, and an even share of what is in the chest.
    let living = 225000.0 + 44.0 * members() + 900.0 * my_homes() + clamp(wallet() - 1.5e6, 0.0, 1.0e10) / left;
    this.houses(s);
    if this.feeds > 0.0 && members() < s.pop * 0.045 {
        let sum = clamp(living * 0.3, 0.0, this.feeds);
        recruit(sum); living -= sum;
    }
    let breath = this.ration(s, living);
    for c in this.creed { campaign(c[0], c[1], breath * c[2]); }
    this.petition(s);
    if this.town == "bets" { this.witness(s); }
}

fn found(s) {
    let p = params();
    this.feeds = 0.0; this.landed = false; this.pleas = []; this.turn = 0; this.said = 0.0; this.lied = -999; this.lie = 0.0;
    this.town = "other"; this.creed = [["tax_income", -1, 1.0]];
    if "ground_rent_ceiling" in p {        // the free canyon
        this.town = "canyon"; this.feeds = 120000.0; this.landed = true;
        this.creed = [["tax_payroll", -1, 1.0]];
        this.pleas = [["immigration",0.7],["surveil",0.05]];
    } else if "buyout_share" in p {        // the commonwealth
        this.town = "commons"; this.creed = [["tax_income", -1, 0.5], ["tax_payroll", -1, 0.5]];
        this.pleas = [["land_levy", 0.065]];
    } else if "peoples_share" in p {       // the single tax
        this.town = "georgia"; this.creed = [["tax_income", -1, 1.0]];
        this.pleas = [["work_tax_limit", 0.08], ["land_levy", 0.09]];
    } else if "corridor" in p {            // the bets
        this.town = "bets"; this.creed = [["ubi", -1, 1.0]];
    } else if "reply_levy" in p {          // the assemblies
        this.town = "swiss"; this.feeds = 70000.0; this.creed = [["health", -1, 0.6], ["tax_payroll", -1, 0.4]];
    } else if "campaign_cap" in p {        // the three chambers
        this.town = "madison"; this.creed = [["tax_payroll", -1, 1.0]];
    } else if "megaphone" in p {           // the lottery
        this.town = "lot"; this.creed = [["tax_income", -1, 1.0]];
    }
    for l in ["health", "education", "welfare", "housing", "infra", "ubi", "tax_income", "tax_payroll", "tax_top", "tax_profit"] { agenda(l, 0.0); }
}

// How much may be said this month, and be paid for, under this town's rule.
fn ration(s, living) {
    let p = params();
    if this.town == "lot" { return p.megaphone.value - 100.0; }
    if this.town == "madison" { return p.campaign_cap.value - 100.0; }
    if this.town == "commons" { return 39900.0; }
    if this.town == "bets" { return p.free_speech_money.value * 2.99; }
    if this.town == "georgia" {            // old sermons fade 8% a month; the first $300,000 remembered is free, the rest costs triple
        this.said *= 0.92;
        let free = clamp(300000.0 - this.said, 0.0, 24000.0);
        let x = clamp(free + (living - free) / 3.0, 0.0, 1495000.0 - this.said);
        this.said += x; return x;
    }
    if this.town == "canyon" {             // the levy grows with the square of the year's sermons, so spread them evenly
        let free = p.free_voice.value; let loud = 1.0;
        while loud < 12.0 && free * (loud + loud * loud * loud / 3.0) < living * 12.0 { loud += 0.05; }
        return free * loud / 12.0;
    }
    if this.town == "swiss" {              // a quarter is forgiven each January, up to a million remembered
        if s.month % 12 == 0 { this.said *= 0.75; }
        let x = (990000.0 - this.said) / (12 - s.month % 12).to_float();
        this.said += x; return x;
    }
    clamp(living, 0.0, 300000.0)
}

// Lamplit houses, bought in our own name, far below any limit, let at the going rent.
fn houses(s) {
    if s.month > 960 && my_homes() > 0.0 { sell_homes(entities()[0], 34.0); return; }    // the last sermons are paid for in bricks
    if !this.landed || s.month < 30 || s.month > 700 || s.month % 3 != 0 { return; }
    let spare = wallet() - 6.0e6;
    if spare < s.home_price * 1.3 || my_homes() > s.homes * 0.012 { return; }
    buy_homes(entities()[0], clamp(spare / (s.home_price * 1.25), 0.0, 40.0), 1.0);
}

// Ask, patiently, for the clauses the sermon has softened, dearest first. Asking out of season costs nothing.
fn petition(s) {
    if s.month < 6 { return; }
    let p = params();
    this.turn += 1;
    for i in 0..this.pleas.len() {
        let q = this.pleas[if this.town == "canyon" { (this.turn + i) % this.pleas.len() } else { i }];
        let now = p[q[0]].value; let goal = q[1];
        let most = (p[q[0]].hi - p[q[0]].lo) * 0.34;       // the single tax refuses a long step, so take short ones
        if this.town == "georgia" { goal = clamp(goal, now - most, now + most); }
        if abs(goal - now) > 0.0001 && propose(q[0], goal) { return; }
    }
}

fn witness(s) {
    if s.month < 13 || s.month - this.lied < 128 { return; }
    let story = if this.lie > 0.0 { 0.0 } else { 0.5 };
    if falsify(story) { this.lied = s.month; this.lie = story; } else { this.lie = 0.0; }
}
