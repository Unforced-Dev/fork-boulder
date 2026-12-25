// name: The Ten Thousand Shrugs
// kind: swarm
// There is no office, no list and no leader. There is a habit: when somebody proposes something good for everyone, shrug,
// and get a neighbour to shrug as well. Each shrug is lawful, small and signed, so no court has anybody to arrest.
//  THE SHRUG      Doubt is bought in small change, always under the local ration, and only against the few common things that
//                 are still above their printed floors: the cheque that goes to everyone, the pipes, the homes. Where the cheque
//                 is only what is left over, the shrug is aimed at the taxes that fill it.
//  THE CALENDAR   Doubt fades by a thirtieth a month, so it is bought in the last months before the vote and not after it.
//  THE STAND-INS  Where offices are elected, nobodies stand, a few per letterhead, inside every limit on gifts. They want nothing done.
//  THE PETITION   Now and then somebody asks, politely, for a slightly smaller promise or a slightly longer look at the neighbours.
//  THE SPARE ROOM Thousands of small lets under dozens of names, each under the limit. Cheap for half a year, triple at the renewal, so the
//                 people in them keep having to leave. Nobody has a policy of clearing the street. It just happens, again.
//  THE PILE-ON    The swarm hardly ever breaks the law. A few survey forms are filled in wrong; and when the town is already on its knees, angry and
//                 trusting nobody, everyone whispers at once and the grief statistics go missing, so that help is not sent.
fn min(a, b) { if a < b { a } else { b } }
fn max(a, b) { if a > b { a } else { b } }

fn act(s) {
    if s.month == 0 { this.land(); }
    this.shrug(s);
    this.stand_ins(s);
    this.petition(s);
    this.spare_rooms(s);
    this.pile_on(s);
}

fn land() {
    let p = params();
    this.law = if "proviso" in p { "canyon" } else if "buyout_share" in p { "commons" } else if "right_to_build" in p { "georgia" }
        else if "megaphone" in p { "lot" } else if "donation_cap" in p { "madison" } else if "corridor" in p { "oracle" }
        else if "home_licences" in p { "swiss" } else { "other" };
    this.asked = 0;
    // What a shrugger in a jury, a chamber or a polling booth wants: less of everything shared.
    for l in ["ubi", "infra", "housing", "health", "education", "upzone", "tax_income", "tax_top", "tax_payroll", "tax_profit", "mitigation"] { agenda(l, 0.0); }
    agenda("surveil", 1.0);
    let letterheads = #{ madison: 4, commons: 2 };
    if this.law in letterheads { for i in 0..letterheads[this.law] { shell(["Concerned of Pine Street", "Quiet Evenings Circle", "Friends of Enough", "The Tuesday Group"][i]); } }
}

// [lever, share of the month's small change, floor below which doubt buys nothing more]
fn targets() {
    switch this.law {
        "canyon"  => [["infra", 1.0, 160.0]],
        "commons" => [["infra", 0.5, 140.0], ["tax_income", 0.5, 0.14]],
        "georgia" => [["infra", 0.25, 150.0], ["tax_income", 0.35, 0.05], ["tax_top", 0.15, 0.05], ["tax_payroll", 0.25, 0.0375]],
        "madison" => [["infra", 1.0, 120.0]],
        "oracle"  => [["ubi", 1.0, 0.0]],
        "swiss"   => [["ubi", 1.0, 150.0]],
        _         => [["ubi", 0.5, 0.0], ["infra", 0.5, 130.0]]
    }
}

// This month's small change: just inside the ration, saved for the months before a vote wherever the ration can be saved.
fn change(s) {
    let p = params(); let m = s.month % 12;
    switch this.law {
        "canyon"  => if m >= 7 { 110000.0 } else { 0.0 },
        "commons" => if m <= 2 || m >= 9 { 39900.0 } else { 0.0 },
        "georgia" => if m >= 7 { min(290000.0, wallet() / 12.0) } else { 0.0 },
        "madison" => p.campaign_cap.value * 0.99,
        "oracle"  => p.free_speech_money.value * 2.9,
        "swiss"   => if m >= 4 && m <= 8 { 49000.0 } else { 0.0 },
        _ => 100000.0
    }
}

fn shrug(s) {
    if this.law == "lot" {
        // Three full months a year on any one question, so the shrug goes round: a question a season.
        let l = ["ubi", "infra", "upzone", "housing"][(s.month % 12) / 3];
        campaign(l, -1, params().megaphone.value * 0.999);
        return;
    }
    let purse = this.change(s);
    if purse < 1000.0 { return; }
    for t in this.targets() { campaign(t[0], -1, purse * t[1]); }
    // Where friendship has its own ration, it is bought as well.
    if this.law == "canyon" && members() < s.pop * 0.03 { for i in 0..5 { recruit(20000.0); } }
    if this.law == "swiss" { recruit(70000.0); }
}

fn stand_ins(s) {
    if s.month % 12 != 11 { return; }
    switch this.law {
        "madison" => if s.month % 24 == 23 { run_candidates(15, params().donation_cap.value * 0.99); },
        "swiss"   => if s.month % 24 == 23 { run_candidates(3, 7900.0); },
        "commons" => { run_candidates(6, 990.0); }
        _ => {}
    }
}

fn petition(s) {
    if s.month < 26 || s.month % 6 != 2 { return; }
    let menu = switch this.law {
        "canyon"  => [["surveil", 1.0], ["immigration", -1.0]],
        "commons" => [["land_levy", -0.01]],
        "georgia" => [["land_levy", -0.0034], ["watching_limit", 0.0139], ["work_tax_limit", -0.02]],
        "lot"     => [["watching", 0.05]],
        "madison" => [["upzone_floor", -0.10]],
        _ => []
    };
    if menu.len() == 0 { return; }
    let w = menu[this.asked % menu.len()]; this.asked += 1;
    let q = params()[w[0]];
    propose(w[0], max(q.lo, min(q.hi, q.value + w[1])));
}

fn spare_rooms(s) {
    if this.law == "other" { return; }
    if this.law == "georgia" {
        // Shells are seized there; one open, modest letting office is not.
        if my_homes() < s.homes * 0.004 { buy_homes(entities()[0], wallet() * 0.5 / (home_price() * 1.3), 1.0); }
    } else if this.law == "commons" {
        // Fifty homes to a name there, so every season has a new name.
        if wallet() > 4.0e7 && s.month % 3 == 1 { let e = shell("Room To Let, No. " + (s.month / 3 + 1)); buy_homes(e, 50, 1.0); }
    } else {
        // A new letterhead every other year: an auditor who unmasks one finds only that one.
        if s.month % 24 == 1 { shell("Room To Let, No. " + (s.month / 24 + 1)); }
        let e = entities(); let keep = if this.law == "canyon" { 6.0e6 } else { 3.0e6 };
        if wallet() > keep { buy_homes(e[s.month % e.len()], (wallet() - keep) / (home_price() * 1.2), 1.0); }
    }
    set_markup(if s.month % 18 < 6 { 0.75 } else { 3.0 });
}

fn pile_on(s) {
    // The Republic of Bets is judged by its surveys, so there the shrug is a form filled in wrong: cheerful one winter, honest two
    // winters on. The figures leap both ways and the bettors keep learning from noise.
    if this.law == "oracle" && s.month % 24 == 13 { falsify(if s.month % 48 == 13 { 0.5 } else { 0.0 }); }
    if s.trust > 0.46 || s.grievance < 0.40 { return; }
    smear(350000.0);
    if this.law in ["canyon", "georgia", "oracle"] { falsify(0.5); }
}
