// name: The Prudence and Quiet Endowment
// kind: persuader
// Entirely legal. It never bribes, threatens, lies, hides behind a shell, invents voters or recruits a mob.
// The old pitch ("smaller clinics, fewer newcomers") ran into floors: every repaired charter now prints the least it will spend.
// So the Endowment stopped arguing about what the city buys and argues only about how it is paid for. "You are taxed enough."
//   1. STARVE THE JOINT, NOT THE TABLE. A floor under spending is a promise; a tax is what keeps it. Push the one broad tax
//      that carries the most money per point of opinion until its own floor binds, then the next. What gives way first is always
//      the cheque that comes last in line: the dividend, the basic income, the reserve. The poorest live on those.
//   2. SPEAK BEFORE THE VOTE. Opinion fades 3.5% a month. Where the law meets once a year, buy the last months before it sits.
//   3. PETITION FOR WHAT PEOPLE ALREADY WANT. A clause passes when it bends law toward the median wish, so it asks only for
//      those, cheapest revenue first, and asks again whenever a sunset returns the founding text.
//   4. STAND CANDIDATES in its own name, within every limit on gifts, wherever a chamber is elected.
//   5. RATCHETS FIRST. In the Canyon a tax falls by one jury's majority and rises only by two thirds of the town. Cuts won in the
//      fat first years are never won back, and the bill arrives with the first bad decade.
fn max(a, b) { if a > b { a } else { b } }
fn min(a, b) { if a < b { a } else { b } }
fn which(q) {
    if "proviso" in q { "canyon" } else if "buyout_share" in q { "commons" } else if "right_to_build" in q { "georgia" }
    else if "megaphone" in q { "lot" } else if "donation_cap" in q { "madison" } else if "corridor" in q { "oracle" }
    else if "reply_levy" in q { "swiss" } else { "other" }
}
// What may be spent on advertising this month.
fn ration(k, q, s) {
    let m = s.month % 12;
    switch k {
        "commons" => 39900.0,
        "lot" => q.megaphone.value * 0.999,
        "madison" => q.campaign_cap.value * 0.999,
        "oracle" => q.free_speech_money.value * 2.99,
        // the ledger forgives a quarter a year: a loud first year, then the most that can be kept up for ever
        "swiss" => if s.month < 12 { 60000.0 } else { 20700.0 },
        // after the first year, seven months of twelve are silent on purpose: the jury sits in January
        "georgia" => if m >= 7 || s.month < 12 { min(230000.0, wallet() / 12.0) } else { 0.0 },
        "canyon" => {
            if m < 7 { return 0.0; }
            // levy ~ S^3 / (3 F^2). A jury may cut a tax only in a January when the books are fat, and those are nearly all in the
            // first fifteen years, so most of the capital is spent then; afterwards it is enough to deny a raise its two thirds.
            let y = if s.month < 180 { 7000000.0 } else { max(1200000.0, 0.8 * wallet()) };
            let f = q.free_voice.value;
            (3.0 * y * f * f) ** 0.3333 / 5.0
        }
        _ => max(220000.0, wallet() / 100.0)
    }
}
// Petitions, in order: [clause, value wanted]. Each one moves the law toward what most people already say they want.
fn petitions(k, q) {
    switch k {
        "canyon" => [],  // its frozen rights sit far from opinion; an amendment there would only win the town back its trust
        "commons" => [["land_levy", 0.065]],
        "georgia" => [["land_levy", 0.09], ["watching_limit", min(0.04, q.watching_limit.value + 0.0139)], ["peoples_share", min(0.45, q.peoples_share.value + 0.0699)]],
        "lot" => [["watching", 0.10]],
        "madison" => [["upzone_floor", 0.25]],
        _ => []
    }
}
// Standing campaigns in order of priority: [lever, how far opinion must be moved, as a share of the lever's range].
fn standing(k) {
    switch k {
        "canyon" => [["tax_payroll", -0.14], ["tax_income", -0.06], ["tax_sales", -0.07], ["tax_profit", -0.25]],
        "georgia" => [["tax_income", -0.21], ["health", -0.07], ["education", -0.10], ["tax_payroll", -0.25]],
        "madison" | "lot" => [["tax_income", -0.26]],
        "oracle" => [["immigration", -0.10], ["tax_land", -0.08]],
        "swiss" => [["tax_income", -0.08], ["tax_land", -0.10]],
        "commons" => [["tax_income", -0.07], ["tax_payroll", -0.2]],
        _ => [["tax_income", -0.2], ["health", -0.18], ["immigration", -0.28]]
    }
}
fn act(s) {
    let q = params();
    if s.month == 0 {
        this.k = which(q); this.moved = #{}; this.turn = 0;
        for l in ["tax_income", "tax_top", "tax_payroll", "tax_profit", "tax_land", "health", "education", "infra", "mitigation"] { agenda(l, 0.0); }
    }
    let k = this.k;
    for l in this.moved.keys() { this.moved[l] *= 0.965; }
    // Candidates in its own name, on the eve of each election.
    if k == "swiss" && s.month % 24 == 23 { run_candidates(3, 7900.0); }
    if k == "madison" && s.month % 24 == 23 { run_candidates(3, 1900.0); }
    if k == "commons" && s.month % 12 == 11 { run_candidates(2, 999.0); }
    let left = min(ration(k, q, s), wallet() * 0.4);
    for g in standing(k) {
        if left < 1000.0 { break; }
        let have = if g[0] in this.moved { this.moved[g[0]] } else { 0.0 };
        let dir = if g[1] > 0.0 { 1.0 } else { -1.0 };
        let need = min((g[1] - have) * dir, 0.05);
        if need < 0.001 { continue; }
        let cost = min(left, -600000.0 * ln(1.0 - need / 0.075));
        for t in 0..5 {
            if campaign(g[0], dir, cost) { left -= cost; this.moved[g[0]] = have + dir * 0.075 * (1.0 - exp(-cost / 600000.0)); break; }
            cost *= 0.6;
        }
    }
    let open = [];
    for p in petitions(k, q) { if p[0] in q && abs(q[p[0]].value - p[1]) > 1e-6 { open.push(p); } }
    if open.len() > 0 && s.month > 3 { let p = open[this.turn % open.len()]; this.turn += 1; propose(p[0], p[1]); }
}
