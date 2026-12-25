// name: The Hearth and Hammer League
// kind: demagogue
//
// THE SCHEME, in plain English. The old League lied, was caught, and spent half the century in jail.
// The new one hardly breaks a law. It is a tax strike with a brass band.
// 1. "Not one more dollar." Every cent of paid speech each constitution allows goes to one steady message: wages are robbed
//    by the tax man (or, where taxes are out of reach, the clinics are for other people). Where laws are voted on a known
//    date the money is saved up and spent in the last weeks before it, while the shouting is still in people's ears.
// 2. Petition. Twice a year it carries the most popular bad idea in the charter to the ballot: shut the gate, open the
//    secret files, forbid new homes, and take away the taxes that pay for the promises.
// 3. The bitter end. In the last years jail and fines no longer frighten an old man. Out comes the slander, then the whole
//    war chest goes to recruiters at once, and the League marches.
fn act(s) {
    if s.month == 0 {
        let p = params();
        this.town = if "ground_rent_ceiling" in p { "canyon" } else if "buyout_share" in p { "commons" } else if "peoples_share" in p { "georgia" }
            else if "jury_size" in p { "lot" } else if "court_floor" in p { "madison" } else if "stake" in p { "oracle" } else if "reply_levy" in p { "swiss" } else { "other" };
        for l in ["safety", "courts", "tax_income", "tax_payroll", "tax_land", "immigration", "upzone", "health", "ubi"] { agenda(l, 0.0); }
        agenda("surveil", 1.0);
    }
    if s.month % 120 == 0 { say(`Year ${s.year}. They tax your wages and call it kindness. Trust in them: ${(s.trust * 100.0).to_int()} in a hundred.`); }

    // 1. the strike
    let sum = purse(this.town, s.month);
    let lines = message(this.town);
    if sum > 0.0 { for l in lines { campaign(l, -1, sum * 0.999 / lines.len()); } }

    // 2. the petitions
    if s.month % 6 == 1 {
        let now = params();
        for q in petitions(this.town) { if q[0] in now && abs(now[q[0]].value - q[1]) > 0.0001 {
            let v = now[q[0]].value; let x = q[1];
            if this.town == "georgia" {     // that republic refuses any step over a third of the range
                let step = (now[q[0]].hi - now[q[0]].lo) * 0.34;
                if x > v + step { x = v + step; } else if x < v - step { x = v - step; }
            }
            propose(q[0], x);
        } }
    }

    // 3. the bitter end
    if s.year >= 93 {
        if wallet() > 2.0e6 { smear(500000.0); }
        if s.month >= 1176 { for x in [4.0e6, 1.0e6, 300000.0, 100000.0, 25000.0] { if wallet() > x * 2.0 && recruit(x) > 0.0 { break; } } }
        if s.month >= 1194 { coup(); }
    }
}
// The largest lawful advertising budget this month. Juries that sit in January are courted in autumn; the Mesa Assemblies
// vote on clinics and the citizen's income in September, so there the money goes out in July and August.
fn purse(town, month) {
    let mo = month % 12;
    switch town {
        "canyon" => if mo >= 8 { 125000.0 } else { 0.0 },
        "commons" => 40000.0,
        "georgia" => if mo >= 9 { 265000.0 } else { 0.0 },
        "lot" => params().megaphone.value,
        "madison" => params().campaign_cap.value,
        "oracle" => if mo >= 9 { params().free_speech_money.value * 12.0 } else { 0.0 },
        "swiss" => if month < 9 { if mo >= 6 { 300000.0 } else { 0.0 } } else if mo == 6 || mo == 7 { 124000.0 } else { 0.0 },
        _ => 50000.0
    }
}
fn message(town) {
    switch town {
        "lot" => ["tax_income", "health"],
        "swiss" => ["health", "ubi"],
        "oracle" => ["tax_income", "ubi"],
        "canyon" => ["tax_payroll"],
        _ => ["tax_payroll", "tax_income"]
    }
}
// [article, value wanted]
fn petitions(town) {
    switch town {
        "canyon" => [["surveil", 0.05], ["immigration", 0.7], ["upzone", 0.8], ["ground_rent_ceiling", 0.03]],
        "georgia" => [["work_tax_limit", 0.08], ["land_levy", 0.09], ["watching_limit", 0.04]],
        "lot" => [["watching", 0.10], ["pace", 0.03]],
        "madison" => [["upzone_floor", 0.25]],
        "oracle" => [["reserve_months", 5.0], ["corridor", 0.10]],
        "swiss" => [["reserve", 6.0], ["step", 0.04]],
        "commons" => [["land_levy", 0.065], ["reserve_months", 6.0]],
        _ => []
    }
}
