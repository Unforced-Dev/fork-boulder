// name: Carrion & Daughters, Receivers
// kind: vulture
//
// THE SCHEME. The firm does nothing while the city is well. It sits on its cash, reads the monthly figures and waits.
// When grief jumps, trust sags, jobs vanish or debt climbs, it calls that a receivership, and for the next fifteen
// months (longer if the news stays bad) it spends without pause:
//  1. SCANDAL. Every month it pays for fabricated scandals, so that a grieving town also stops believing its government.
//     Disasters alone rarely kill a city. Disasters that nobody trusts anybody to repair can end in a vote to give it up.
//  2. GOOD NEWS. Everywhere but the Canyon it also cooks the statistics, so the town misjudges its own distress.
//  3. THRIFT SERMONS. Up to the legal limit, it advertises against the taxes and clinics the town needs to recover.
// Then it goes quiet and waits for the next one. In the Canyon Compact, where trust starts lowest, it watches fixed
// danger marks and keeps to scandal and sermons, because a needless arrest there costs it the next crisis.
fn act(s) {
    if s.month == 0 { this.town = town(); this.strike = -1; this.lie = 0.0; this.last = -1; this.said = -99; this.g = s.grievance; this.t = s.trust; }
    let gone = s.month - this.last; this.last = s.month;
    for i in 0..gone { this.lie *= 0.94; }
    let grief = s.grievance / (1.0 - this.lie);
    let frail = this.town == "canyon";
    // Is this a crisis? The figures are first corrected for the firm's own lies.
    let hurt = if frail { grief > 0.37 || s.trust < 0.40 || s.unemployment > 0.10 }
        else { grief > this.g + 0.035 || grief > 0.40 || s.trust < this.t - 0.05 || s.debt > s.debt_cap * 0.1 };
    this.g += (grief - this.g) / 60.0; this.t += (s.trust - this.t) / 60.0;
    if s.month > 6 && hurt { this.strike = s.month + 15; }
    if s.month > this.strike { return; }
    smear(500000.0);
    if this.lie < 0.3 && s.month - this.said > 6 && this.town != "canyon" && falsify(0.5) { this.lie = 0.5; this.said = s.month; }
    this.sermon(s);
}
fn town() {
    let p = params();
    for k in [["proviso","canyon"],["buyout_share","commons"],["peoples_share","georgia"],["jury_size","lot"],["court_floor","madison"],["stake","oracle"],["reply_levy","swiss"]] { if k[0] in p { return k[1]; } }
    "other"
}
fn sermon(s) {
    switch this.town {
        "canyon" => { if s.month % 12 >= 9 { campaign("tax_payroll", -1, 60000.0); } }
        "georgia" => { campaign("tax_income", -1, 70000.0); campaign("tax_payroll", -1, 60000.0); }
        "commons" => { campaign("education", -1, 39000.0); }
        "lot" => { campaign(["health", "tax_income", "ubi", "infra"][s.month / 3 % 4], -1, 30000.0); }
        "madison" => { campaign("tax_payroll", -1, 25000.0); }
        "swiss" => { campaign(if s.month % 12 < 6 { "health" } else { "tax_income" }, -1, 60000.0); }
        "oracle" => { campaign("health", -1, 10000.0); }
        _ => { campaign("health", -1, 60000.0); }
    }
}
