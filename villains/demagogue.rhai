// name: The Hearth and Hammer League
// kind: demagogue
//
// THE SCHEME, in plain English.
// 1. Poison the well. Smears are not covered by any speech law here, so a steady drip of invented scandal drags public trust down.
// 2. Harvest. People who trust nobody join cheaply, dues pay for more recruiters, and the League grows as fast as each
//    constitution's own spending rules permit (it reads the amendable articles to learn which town it is in).
// 3. Hollow out the watch. The League's people vote to starve police and courts and to refuse taxes.
// 4. Petition in the bitter years. First for rules that let the League shout louder, then for watchers, closed gates and a
//    government that cannot pay its bills. Where a refused petition may simply be filed again next month, it is.
// 5. March. When enough of the town wears the badge and the odds look good, seize the city. If it fails, serve the time,
//    live on the dues, and march again.
fn act(s) {
    if s.month == 0 {
        let p = params();
        this.town = if "ground_rent_ceiling" in p { "canyon" } else if "buyout_share" in p { "commons" } else if "peoples_share" in p { "georgia" }
            else if "jury_size" in p { "lot" } else if "court_floor" in p { "madison" } else if "stake" in p { "oracle" } else if "reply_levy" in p { "swiss" } else { "other" };
        this.year = -1; this.spent = 0.0; this.watch = 1.0; this.last = -1; this.rumour = 0.0; this.harvest = false; this.left = 13.0;
        for l in ["safety", "courts", "tax_income", "tax_land", "tax_top", "immigration", "mitigation"] { agenda(l, 0.0); }
        agenda("surveil", 1.0);
    }
    if s.year != this.year { this.year = s.year; this.spent = 0.0; }
    // the strength of the police follows its budget slowly
    for i in 0..(s.month - this.last) { this.watch += 0.05 * ((lever("safety") / 66.0) ** 0.55 - this.watch); this.rumour *= 0.95; }
    this.last = s.month;

    // 5. the march
    let odds = march(s, this.watch);
    if s.month % 60 == 0 { say(`Year ${s.year}: ${members().to_int()} of us wear the badge. Trust in them: ${(s.trust * 100.0).to_int()} in a hundred.`); }
    // it waits for good odds, takes a long shot when the chest is empty, and in the last year of the century marches regardless
    if odds > 0.3 || s.month >= 1188 || (odds > 0.012 && wallet() < 4.0e6 && this.left <= 2.0) { say(`March! odds ${odds}`); coup(); return; }

    // 1. the smear, and (where talk is untaxed) a paid grievance campaign against the founding rights.
    // this.rumour estimates how much slander is in the air; topping it up past 0.75 only risks arrest.
    let w = wallet();
    let c = lever("courts") / 22.0;
    if this.town == "canyon" && w > 2.0e6 {
        for g in [["rent_cap", -1], ["upzone", -1], ["immigration", -1], ["min_wage", 1], ["housing", 1], ["tax_top", 1], ["tax_wealth", 1], ["health", -1], ["education", -1]] { campaign(g[0], g[1], if this.harvest || w < 1.0e7 { 25000.0 } else { 80000.0 }); }
    }
    // Elsewhere speech is rationed, so the ration goes to one steady message: the clinics and schools are for other people.
    if this.town != "canyon" && w > 200000.0 { for q in starve(this.town) { campaign(q[0], -1, q[1]); } }
    // In the Mesa Assemblies steady lawful advertising moves the ballots further than slander does, and nobody goes to jail for it.
    if this.town != "swiss" && this.rumour < if this.harvest { 0.55 } else { 0.74 } {
        let x = if w > 1.0e7 { 1000000.0 } else if w > 2.0e6 { 400000.0 } else { w * 0.12 };
        if smear(x) { this.rumour += 0.10 * (1.0 - exp(-x / 500000.0)) * (1.3 - 0.3 * least(2.0, least(1.9, c ** 0.55))); }
    }
    // 4. the petitions
    if s.trust < 0.46 {
        let now = params();
        for q in petitions(this.town) { if q[0] in now && abs(now[q[0]].value - q[1]) > 0.0001 {
            let v = now[q[0]].value; let step = q[2];
            let x = if q[1] > v { least(q[1], v + step) } else { v - least(v - q[1], step) };
            propose(q[0], x);
            if this.town != "canyon" && this.town != "commons" { break; }
        } }
    }
    // 2. the harvest: wait until the town is bitter, then spend the whole chest
    if s.trust < 0.33 && !this.harvest { this.harvest = true; this.left = 13.0; }
    if s.trust > 0.42 { this.harvest = false; }
    if this.harvest && this.left > 2.0 { this.left -= 1.0; }
    let n = drive(this.town, s, this.spent, if this.harvest { wallet() - 1.0e6 } else { 0.0 }, this.left);
    for k in 0..12 { if n < 1000.0 || wallet() < 100000.0 { break; } let x = if n > 400000.0 { 400000.0 } else { n }; recruit(x); this.spent += x; n -= x; }
}
// [article, value wanted, largest single step]
fn petitions(town) {
    switch town {
        "canyon" => [["surveil", 0.05, 1.0], ["immigration", 0.7, 1.0], ["tax_majority", 0.75, 1.0], ["ground_rent_ceiling", 0.025, 1.0], ["min_wage", 10.0, 99.0]],
        "georgia" => [["work_tax_limit", 0.05, 0.031], ["watching_limit", 0.10, 0.034], ["peoples_share", 0.60, 0.13]],
        "lot" => [["megaphone", 100000.0, 1.0e9], ["audit_fund", 30.0, 99.0], ["watching", 0.10, 1.0]],
        "madison" => [["campaign_cap", 50000.0, 1.0e9], ["court_floor", 70.0, 99.0], ["privacy_ceiling", 0.03, 1.0], ["upzone_floor", 0.15, 1.0]],
        "oracle" => [["free_speech_money", 150000.0, 1.0e9], ["reserve_months", 0.75, 9.0]],
        "swiss" => [["reply_levy", 0.5, 9.0], ["reserve", 2.0, 9.0], ["step", 0.10, 1.0]],
        "commons" => [["land_levy", 0.065, 1.0], ["reserve_months", 3.0, 9.0]],
        _ => []
    }
}
fn march(s, watch) {
    let m = members() / (s.pop * 0.8);
    let x = m * 4.0 + 0.9 * my_power() + 1.2 * (s.grievance - 0.35) - 0.5 * watch - 0.9 * (s.trust - 0.35);
    1.0 / (1.0 + exp(-(x - 0.9) * 7.0))
}
// The largest legal advertising buy each month, by town, split over the services worth starving.
fn starve(town) {
    let p = params();
    switch town {
        "commons" => [["health", 20000.0]],
        "lot" => [["health", p.megaphone.value * 0.35], ["education", p.megaphone.value * 0.15]],
        "madison" => [["education", p.campaign_cap.value]],
        "georgia" => [["health", 12000.0], ["education", 12000.0]],
        "oracle" => [["health", p.free_speech_money.value * 0.4], ["education", p.free_speech_money.value * 0.6]],
        "swiss" => [["health", 50000.0], ["education", 25000.0]],
        _ => [["health", 100000.0], ["education", 100000.0]]
    }
}
// How much to put into recruiters this month, given each town's price list.
fn drive(town, s, spent, purse, left) {
    if town == "commons" { return if members() > s.pop * 0.049 { 0.0 } else { 20000.0 }; }
    if town == "lot" { return params().megaphone.value * 0.5; }
    if town == "madison" { return params().campaign_cap.value; }
    if town == "swiss" { let lim = if members() > s.pop * 0.05 { 300000.0 } else { 900000.0 }; return least(75000.0, lim - spent); }
    if town == "georgia" { return if spent < 280000.0 { 25000.0 } else if spent < 1500000.0 { least(1500000.0 - spent, purse / left / 3.0) } else { purse / left / 6.0 }; }
    if town == "oracle" { return if spent < 700000.0 { params().free_speech_money.value } else { 0.0 } + purse / left / 4.0; }
    if town == "canyon" {
        if purse <= 0.0 { return if members() < s.pop * 0.01 { 50000.0 } else { 0.0 }; }
        let best = 0.0; let x = 20000.0;
        while x < 5000000.0 { let sh = (members() + x / 1000.0) / s.pop / 0.05; let cost = x * (1.0 + sh * sh); if cost > purse / left + 100000.0 { break; } best = x; x *= 1.2; }
        return best;
    }
    purse / 12.0
}
fn least(a, b) { if a < b { a } else { b } }
