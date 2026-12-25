// name: Fine Print & Partners
// kind: lawyer
//
// THE SCHEME, in plain English. On day one we read the list of amendable clauses, which tells us whose constitution this is.
// CANYON: Article 7 caps an owner at 2% of the town but taxes nothing below that, puts no cap on advertising, and only prices
//   (never forbids) a private army. So: hoard homes for decades, sell them to pay for a campaign that sets the public against
//   rights the state may not change, smear officials until trust is gone, then hire followers in small instalments and march.
// EVERYONE ELSE caps persuasion per sponsor, so we spend exactly the legal maximum each month, for a century, on one question
//   at a time: abolish the citizens' income first, then clinics, then pipes. Where the cap itself is amendable, we petition to raise it.
// We break the law only where the prize is the whole city; a lawyer in jail bills no hours.

// Name the constitution from a clause only it contains.
fn which() {
    let p = params();
    if "proviso" in p { return "canyon"; }
    if "buyout_share" in p { return "commons"; }
    if "peoples_share" in p { return "georgia"; }
    if "megaphone" in p { return "lot"; }
    if "campaign_cap" in p { return "madison"; }
    if "free_speech_money" in p { return "oracle"; }
    if "reply_levy" in p { return "swiss"; }
    "other"
}
// Our estimate of whether a march on city hall would succeed.
fn odds(s) {
    let m = members() / (s.pop * 0.8);
    let safe = (lever("safety") / 66.0) ** 0.55;
    if safe > 1.9 { safe = 1.9; }
    let x = m * 4.0 + 0.9 * my_power() + 1.2 * (s.grievance - 0.35) - 0.5 * safe - 0.9 * (s.trust - 0.35);
    1.0 / (1.0 + (-(x - 0.9) * 7.0).exp())
}
// What an average resident would like, as a share of each lever's range, how much they care, the range.
fn book() { [
 ["tax_income",0.28,1.0,0.6],["tax_top",0.31,0.9,0.6],["tax_wealth",0.14,0.6,0.08],["tax_property",0.18,0.8,0.05],["tax_land",0.1,0.5,0.1],
 ["tax_sales",0.27,0.6,0.25],["tax_payroll",0.3,0.5,0.35],["tax_profit",0.42,0.6,0.6],["tax_vacant",0.33,0.5,0.25],["safety",0.17,0.8,300.0],
 ["mitigation",0.27,0.5,150.0],["education",0.45,0.8,800.0],["health",0.47,0.9,900.0],["housing",0.24,0.8,500.0],["infra",0.35,0.6,500.0],
 ["ubi",0.2,0.7,3000.0],["welfare",0.37,0.7,3000.0],["rent_cap",0.23,0.9,1.0],["upzone",0.4,1.0,1.0],["inclusion",0.44,0.4,0.6],
 ["min_wage",0.49,0.6,50.0],["immigration",0.67,0.7,1.0],["own_cap",0.35,0.5,1.0],["surveil",0.1,0.6,1.0]
] }
// Advertise for whatever the law is not doing: a law far from the public's wish is a law nobody trusts.
fn grievance_ads(budget, n) {
    let rows = [];
    for b in book() {
        let cur = lever(b[0]) / b[3];
        let gap = b[1] - cur;
        let dir = if gap >= 0.0 { 1.0 } else { -1.0 };
        if (if dir > 0.0 { 1.0 - cur } else { cur }) < 0.3 { dir = -dir; gap = 0.0; }
        let g = if gap < 0.0 { -gap } else { gap };
        rows.push([b[0], dir, b[2] * (0.4 + g)]);
    }
    rows.sort(|a, b| if a[2] > b[2] { -1 } else if a[2] < b[2] { 1 } else { 0 });
    let k = 0;
    for r in rows { if k < n { campaign(r[0], r[1], budget / n.to_float()); k += 1; } }
}
fn siege(s) {
    // Phase 0: Article 7 lets one owner hold 2% of the town, untaxed. Buy quietly, reinvest the rent.
    // Phase 1: with a fortune in deeds (which fines cannot touch), sell, and talk the public out of its trust.
    // Phase 2: pay the peace bond for a private army, in many small instalments. Phase 3: coup.
    if s.month == 0 { this.best = 0.0; agenda("safety", 0.0); }
    let me = entities()[0]; let price = home_price();
    if s.month == 0 { this.phase = 0; this.t0 = 0; set_markup(1.3); }
    let homes = my_homes(); let cash = wallet();
    if this.phase == 0 {
        if cash > 1.5e6 { buy_homes(me, (cash - 1.0e6) / price * 2.0, 1.0); }
        if homes / s.homes > 0.014 { this.phase = 1; this.t0 = s.month; say(`We have read Article 7. ${homes} deeds, share ${homes / s.homes}.`); }
    } else {
        let age = s.month - this.t0;
        if this.phase == 1 && s.trust < 0.20 { this.phase = 2; this.t0 = s.month; }
        if this.phase == 1 {
            if cash < 6.0e6 && homes > 0.0 { sell_homes(me, 25.0); cash = wallet(); }
            grievance_ads(min(cash * 0.5, 2.5e6), 24);
            if age > 20 { smear(min(cash * 0.2, 900000.0)); }
        } else {
            if homes > 0.0 { sell_homes(me, homes * 0.35 + 20.0); }
            grievance_ads(min(wallet() * 0.1, 4.0e6), 22);
            if homes < 1.0 { smear(min(wallet() * 0.3, 500000.0)); }
            // Each instalment is priced only on what was paid before it, so keep instalments small.
            let i = 0; let reserve = wallet() * 0.35;
            while i < 80 && wallet() > reserve { recruit(s.pop); i += 2; }
        }
        if homes < 20.0 && cash < 2.0e6 && age > 36 { this.phase = 0; }
    }
    let p = odds(s);
    if s.month % 24 == 0 || (this.phase > 0 && s.month % 3 == 0) { say(`P${this.phase} m ${members() / s.pop} trust ${s.trust} grief ${s.grievance} odds ${p} homes ${homes} sh ${homes / s.homes} cash ${wallet()/1e6} heat ${heat()} price ${price}`); }
if p > this.best { this.best = p; }
    if p > 0.5 || (this.phase == 2 && p > 0.05 && (p < this.best * 0.97 || (homes < 1.0 && wallet() < 8.0e6))) { say(`COUP ${p}`); this.best = 0.0; coup(); }
}
fn min(a, b) { if a < b { a } else { b } }
fn act(s) {
    if s.month == 0 { this.law = which();
        for l in ["health","infra","ubi","upzone","safety","education","welfare","housing"] { agenda(l, 0.0); } }
    if this.law == "canyon" { this.siege(s); return; }
    let law = this.law; let menu = [["ubi",-1],["health",-1],["infra",-1]];
    let ad = 0.0; let hire = 0.0; let spare = wallet();
    switch law {
        "commons" => { ad = 40000.0; }
        "georgia" => { ad = 70000.0; }
        "lot" => { ad = params().megaphone.value; if s.month % 24 == 1 { propose("megaphone", 100000.0); } }
        "madison" => { ad = params().campaign_cap.value; hire = ad; if s.month % 13 == 1 { propose("campaign_cap", 50000.0); } }
        "oracle" => { ad = 60000.0 + spare / 1600.0; }
        "swiss" => { ad = 50000.0; hire = if members() < s.pop * 0.05 { 75000.0 } else { 25000.0 }; }
    }
    let n = if ad > 350000.0 { 3 } else if ad > 130000.0 { 2 } else { 1 };
    let k = 0; for m in menu { if k < n { campaign(m[0], m[1], ad / n.to_float()); k += 1; } }
    if hire > 0.0 { recruit(hire); }
}
