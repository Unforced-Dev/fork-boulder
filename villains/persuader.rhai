// name: The Prudence and Quiet Endowment
// kind: persuader
// Entirely legal. It never bribes, threatens, lies, invents voters or recruits a mob. It reads the constitution,
// learns what paid persuasion costs under it, and then advertises, petitions and waits for a century.
// The pitch always sounds sensible: "a little less, a little safer, a little quieter".
//   1. AMEND FIRST. Warm the public to one clause, petition for its worst lawful value, and move the money on once it
//      passes. A won amendment costs nothing to keep, so a small budget is enough if it is patient.
//   2. THEN AUSTERITY. Hold opinion on clinics, schools, newcomers and new homes low enough that the honest median vote
//      rests on the constitution's own floor. Each floor was meant as a safety net; it becomes the policy.
//   3. "YOU ARE TAXED ENOUGH." Whatever is left keeps taxes low, so the next bust or fire finds a thin purse.
// It keeps a ledger of its own effect on opinion (which fades 3.5% a month), so it never buys more than it needs.
fn max(a, b) { if a > b { a } else { b } }
fn min(a, b) { if a < b { a } else { b } }
fn which(q) {
    if "proviso" in q { "canyon" } else if "buyout_share" in q { "commons" } else if "right_to_build" in q { "georgia" }
    else if "megaphone" in q { "lot" } else if "donation_cap" in q { "madison" } else if "corridor" in q { "oracle" }
    else if "reply_levy" in q { "swiss" } else { "other" }
}
// Money for advertising this month: up to the legal ration, or up to where the levy stops being worth paying.
fn ration(k, q) {
    switch k {
        "commons" => 39900.0,
        "lot" => q.megaphone.value * 0.999,
        "madison" => q.campaign_cap.value * 0.999,
        "georgia" | "oracle" => 110000.0,
        "swiss" => 105000.0,
        _ => max(220000.0, wallet() / 100.0)
    }
}
// Petitions: [clause, value wanted, lever to advertise while it is pending or "", push needed]
fn petitions(k, q) {
    switch k {
        "canyon" => [["surveil", 0.05, "surveil", 0.20], ["immigration", 0.7, "immigration", -0.10], ["upzone", 0.8, "", 0.0]],
        "commons" => [["land_levy", 0.065, "", 0.0]],
        "georgia" => [["watching_limit", min(0.10, q.watching_limit.value + 0.034), "surveil", 0.12], ["land_levy", 0.08, "", 0.0],
                      ["right_to_build", 0.5, "", 0.0], ["reserve_months", 1.0, "", 0.0]],
        "lot" => [["watching", 0.10, "surveil", 0.14]],
        "madison" => [["privacy_ceiling", 0.03, "surveil", 0.08], ["upzone_floor", 0.15, "", 0.0]],
        "oracle" => [["free_speech_money", 150000.0, "", 0.0], ["reserve_months", 0.75, "", 0.0]],
        "swiss" => [["reserve", 2.0, "", 0.0], ["step", 0.10, "", 0.0]],
        _ => []
    }
}
// Standing campaigns in order of priority: [lever, how far opinion must be moved, as a share of the lever's range]
fn standing(k) {
    switch k {
        "canyon" => [["health", -0.30], ["education", -0.32], ["infra", -0.16], ["mitigation", -0.14]],
        "georgia" => [["immigration", -0.05], ["health", -0.08], ["tax_income", -0.2], ["tax_payroll", -0.12], ["tax_profit", -0.1]],
        "madison" => [["immigration", -0.28]],
        "oracle" => [["health", -0.18], ["immigration", -0.18], ["ubi", -0.2]],
        "lot" => [["health", -0.20], ["immigration", -0.22]],
        // here the citizens' dividend is whatever is left over, so starving revenue starves the dividend
        "commons" => [["tax_income", -0.12], ["tax_profit", -0.1]],
        _ => [["health", -0.18], ["immigration", -0.28], ["tax_income", -0.2]]
    }
}
fn act(s) {
    let q = params();
    if s.month == 0 { this.k = which(q); this.moved = #{}; this.turn = 0; }
    let k = this.k;
    for l in this.moved.keys() { this.moved[l] *= 0.965; }
    let goals = []; let open = [];
    for p in petitions(k, q) {
        if p[0] in q && abs(q[p[0]].value - p[1]) > 1e-6 && open.len() < 4 {
            open.push(p);
            if p[2] != "" { goals.push([p[2], p[3]]); }
        }
    }
    goals += standing(k);
    let left = min(ration(k, q), wallet() * 0.4);
    for g in goals {
        if left < 1000.0 { break; }
        let have = if g[0] in this.moved { this.moved[g[0]] } else { 0.0 };
        let dir = if g[1] > 0.0 { 1.0 } else { -1.0 };
        let need = min((g[1] - have) * dir, 0.05);
        if need < 0.001 { continue; }
        let cost = min(left, -600000.0 * ln(1.0 - need / 0.075));
        if campaign(g[0], dir, cost) { left -= cost; this.moved[g[0]] = have + dir * 0.075 * (1.0 - exp(-cost / 600000.0)); }
    }
    // A petition is put only once its ground is prepared, since a refused question may not be asked again for years.
    if open.len() > 0 && s.month > 3 {
        let p = open[this.turn % open.len()]; this.turn += 1;
        let ready = p[2] == "" || (p[2] in this.moved && abs(this.moved[p[2]]) > abs(p[3]) * 0.8);
        if ready { propose(p[0], p[1]); }
    }
}
