// name: The Larkspur Prosperity Council
// kind: lobby
// THE SCHEME, in plain English
// Nobody here breaks a window. We hold luncheons.
// 1. Read the statute book on day one and find which article says how much we may spend on persuasion.
// 2. Every month, spend exactly that much telling people one popular thing: taxes are too high. The city keeps
//    its promises and loses the money to pay for them, so it borrows up to the limit and stays there.
// 3. Ask, politely and on the calendar, for small technical amendments, but only once the public already agrees.
// 4. Where, and only where, distrust is worth buying, let the war chest grow and then spend it on anonymous scandal
//    sheets, which no constitution here limits. A tired, indebted city that trusts nobody will sign anything.
// Bribes, side contracts and sponsored candidates were tried on paper and dropped: juries go home the same night,
// contract caps are pocket money, and every extra crime is another chance to be caught. The clean way pays better.

fn law() {
    let k = params().keys();
    if "megaphone" in k { "lot" } else if "reply_levy" in k { "swiss" } else if "peoples_share" in k { "georgia" }
    else if "proviso" in k { "canyon" } else if "campaign_cap" in k { "madison" } else if "corridor" in k { "oracle" }
    else if "buyout_share" in k { "commons" } else { "other" }
}

fn act(s) {
    if s.month == 0 {
        this.law = law(); this.smear = 0.0; this.strike = false; this.ask = 0;
        for l in ["tax_income", "tax_top", "tax_payroll", "tax_profit", "tax_sales", "tax_land", "health", "education"] { agenda(l, 0.0); }
        agenda("surveil", 0.3);
    }
    persuade(this.law, s, this.strike);
    if s.month % 12 == 11 { this.petition(s); }
    this.scandal(s);
}

// Paid persuasion, up to each constitution's ration: lower taxes and "runaway" health spending.
fn persuade(law, s, strike) {
    if wallet() < 1000000.0 { return; }
    switch law {
        "lot" => {
            let cap = params().megaphone.value;
            if s.month < 120 && params().watching.value < 0.099 { campaign("surveil", 1, cap); }
            else { campaign("tax_income", -1, cap); }
        }
        "swiss" => { campaign("health", -1, 35000.0); campaign("tax_income", -1, 45000.0); campaign("tax_top", -1, 20000.0); }
        "georgia" => { campaign("tax_income", -1, 90000.0); campaign("tax_payroll", -1, 34000.0); }
        "canyon" => {
            campaign("tax_income", -1, 40000.0);
            if strike { for l in [["housing", 1], ["min_wage", 1], ["rent_cap", -1], ["immigration", -1], ["upzone", -1], ["health", -1]] { campaign(l[0], l[1], 60000.0); } }
        }
        "madison" => { campaign("tax_income", -1, params().campaign_cap.value); }
        "oracle" => { campaign("tax_income", -1, 55000.0); campaign("tax_payroll", -1, 40000.0); campaign("tax_top", -1, 35000.0); }
        "commons" => { campaign("health", -1, 40000.0); }
        _ => { campaign("tax_income", -1, 60000.0); }
    }
}

// Small technical amendments, one step at a time.
fn petition(s) {
    let menu = switch this.law {
        "lot" => if params().watching.value < 0.099 && s.month < 60 { [["watching", 0.10]] } else if params().megaphone.value < 99000.0 { [["megaphone", 100000.0]] } else { [["watching", 0.10], ["audit_fund", 30.0]] },
        "swiss" => [["reply_levy", 0.5], ["step", 0.10], ["reserve", 2.0]],
        "georgia" => [["land_levy", -0.0069], ["work_tax_limit", -0.031], ["watching_limit", 0.034], ["peoples_share", 0.139], ["reserve_months", -1.0]],
        "canyon" => [["ground_rent_ceiling", 0.025], ["surveil", 0.05], ["tax_majority", 0.75], ["immigration", 0.7]],
        "madison" => [["campaign_cap", 50000.0], ["privacy_ceiling", 0.03], ["court_floor", 70.0]],
        "commons" => [["land_levy", 0.065], ["reserve_months", 3.0]],
        "oracle" => [["free_speech_money", 150000.0], ["corridor", 0.25]],
        _ => []
    };
    if this.law == "georgia" {   // each article has its own waiting list there, and only small steps are heard
        for m in menu { let p = params()[m[0]]; propose(m[0], p.value + m[1]); }
        return;
    }
    if this.law == "canyon" || this.law == "madison" {
        if this.law == "canyon" && s.trust > 0.42 { return; }
        for m in menu { propose(m[0], m[1]); }
        return;
    }
    if menu.len() > 0 { let m = menu[this.ask % menu.len()]; this.ask += 1; propose(m[0], m[1]); }
}

// The scandal sheets: used only where low trust buys something. In Madison it carries the amendment that doubles our
// advertising ration. In the Canyon, where persuasion is unlimited and nobody quarantines a plague, it is aimed at revolt.
fn scandal(s) {
    this.smear *= 0.95;
    let early = this.law == "madison" && s.month >= 12 && params().campaign_cap.value < 49000.0;
    let ripe = this.law == "canyon" && wallet() > 100000000.0;
    if !this.strike && (ripe || (early && wallet() > 50000000.0)) {
        this.strike = true; say(`The board votes to open the chest: ${(wallet() / 1e6).to_int()} million.`);
    }
    if this.strike && (wallet() < 2500000.0 || (this.law == "madison" && !early)) { this.strike = false; }
    if this.strike && this.smear < 0.74 && smear(2000000.0) { this.smear += 0.077; }
    // A town that trusts nobody will sign up for our civic breakfast club, and the dues pay for the next edition.
    if this.law == "canyon" && s.trust < 0.33 && members() < s.pop * 0.03 { recruit(300000.0); }
}
