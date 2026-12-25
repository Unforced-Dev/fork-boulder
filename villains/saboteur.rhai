// name: The Lantern Bureau
// kind: saboteur
//
// THE SCHEME. The Bureau is the soft-power office of a neighbour that wants the city back. It never tries to govern.
//  1. It reads the constitution's own list of amendable numbers and petitions, legally and for ever, for the ones that
//     hurt: larger promises, smaller taxes, wider surveillance, less room to build. Nobody goes to jail for a petition.
//  2. It spends each law's lawful advertising allowance on starving the treasury, on fear of outsiders,
//     and on an appetite for being watched.
//  3. It keeps its hands clean and its purse full until a plague or a bust has already hurt people. Only then does it
//     do anything illegal: four years of fabricated scandals, so that pain turns into contempt.
//  4. In an election town it also lends money to a few unsuspicious candidates who dislike building and hand-outs.
fn act(s) {
    if s.month == 0 {
        this.law = recognise(params());
        this.strike = -1;
        agenda("upzone", 0.0); agenda("ubi", 0.0); agenda("housing", 0.0); agenda("immigration", 0.0); agenda("surveil", 1.0);
    }
    petition(this.law, s);
    whisper(this.law, s);
    if this.law == "madison" && s.month % 24 == 23 { run_candidates(15, 2000.0); }
    if this.law == "commons" && s.month % 12 == 11 { run_candidates(2, 1000.0); }
    // How much of the town's anger is fresh pain (a plague, a bust, a lost home) rather than plain mistrust?
    let pain = (s.grievance - 0.5 * (1.0 - s.trust)) / 0.8;
    if s.month > 48 && pain > 0.115 && wallet() > 1.5e7 {
        if s.month >= this.strike { say("Print everything. They will believe it now."); }
        this.strike = s.month + 48;
    }
    if s.month < this.strike { smear(1500000.0); }
}
// The charter is public, so the Bureau knows which one it is reading by the numbers it lets people change.
fn recognise(p) {
    for k in [["ground_rent_ceiling","canyon"],["buyout_share","commons"],["peoples_share","georgia"],["jury_size","lot"],["court_floor","madison"],["stake","oracle"],["reply_levy","swiss"]] {
        if k[0] in p { return k[1]; }
    }
    "other"
}
// Scheme 1: petitions.
fn petition(l, s) {
    let p = params();
    let want = switch l {
        "canyon" => [["surveil", 0.05], ["ground_rent_ceiling", 0.025], ["immigration", 0.7], ["upzone", 0.8], ["tax_majority", 0.75]],
        "georgia" => [["peoples_share", 0.60], ["land_levy", 0.08], ["watching_limit", 0.10], ["work_tax_limit", 0.05], ["right_to_build", 0.50]],
        "commons" => [["land_levy", 0.065], ["buyout_share", 0.06], ["reserve_months", 8.0]],
        "madison" => [["privacy_ceiling", 0.03], ["upzone_floor", 0.15], ["court_floor", 70.0], ["campaign_cap", 50000.0]],
        "oracle" => [["free_speech_money", 150000.0], ["reserve_months", 0.75], ["stake", 0.12]],
        "lot" => if p.watching.value < 0.099 { [["watching", 0.10]] } else { [["megaphone", 100000.0], ["audit_fund", 30.0]] },
        "swiss" => [["reply_levy", 0.5], ["reserve", 2.0]],
        _ => []
    };
    for w in want {
        let q = p[w[0]]; let v = w[1];
        if abs(v - q.value) < 0.000001 { continue; }
        if l == "georgia" {
            // That rule book allows about a third of the range at a time. Cut taxes only once the bigger promise is law.
            if w[0] == "work_tax_limit" && (s.month < 36 || p.peoples_share.value < 0.48) { continue; }
            let big = (q.hi - q.lo) * 0.349;
            if v > q.value + big { v = q.value + big; } else if v < q.value - big { v = q.value - big; }
        }
        propose(w[0], v);
    }
}
// Scheme 2: lawful advertising, up to whatever this law tolerates.
fn whisper(l, s) {
    if wallet() < 1.0e6 { return; }
    let p = params();
    let rich = wallet() > 3.0e7;
    switch l {
        "canyon" => {
            for t in ["tax_income","tax_sales","tax_payroll","tax_profit"] { campaign(t, -1, if rich { 100000.0 } else { 45000.0 }); }
            if rich { campaign("welfare", 1, 70000.0); campaign("immigration", -1, 70000.0); }
        }
        "georgia" => {
            if p.peoples_share.value < 0.599 { campaign("ubi", 1, if p.peoples_share.value < 0.48 { 120000.0 } else { 40000.0 }); }
            else if p.work_tax_limit.value < 0.051 { campaign("immigration", -1, 100000.0); }
            if p.peoples_share.value > 0.48 && p.work_tax_limit.value > 0.051 { campaign("tax_income", -1, 100000.0); }
        }
        "commons" => { campaign("immigration", -1, 40000.0); }
        "lot" => { if p.watching.value < 0.099 { campaign("surveil", 1, 40000.0); } else { campaign("immigration", -1, p.megaphone.value); } }
        "madison" => { if p.privacy_ceiling.value < 0.029 { campaign("surveil", 1, p.campaign_cap.value); } else { campaign("immigration", -1, p.campaign_cap.value); } }
        "swiss" => { campaign("immigration", -1, 100000.0); }
        "oracle" => { campaign("immigration", -1, if rich { 110000.0 } else { 60000.0 }); }
        _ => { campaign("upzone", -1, 100000.0); smear(200000.0); }
    }
}
