// name: Fine Print & Partners
// kind: lawyer
//
// THE SCHEME, in plain English. On day one we read the list of amendable clauses, which tells us whose constitution this is.
// Then we file the suit that constitution is weakest against, and pay for exactly as much opinion as its text allows.
// CANYON, "the tax strike": juries may cut a tax by simple majority, but raising it again takes two thirds of the people. So we buy
//   one small shift of opinion against the payroll tax and keep it up for a century: every good year ratchets the tax down, no
//   bad year brings it back, ground rent and the flat rate hit their ceilings, and Article 5 itself cuts the clinics and schools.
//   Every two years we also petition to bend a right the public never liked: the open border, then the ban on watching, then the
//   ban on public building, whose bills Article 5 cannot trim, so they come out of the clinics as well. When an amendment lapses
//   we win it again.
// GEORGIA: petition the land levy down by a third of its range at a time, only in years when the books are sound (Art. XII), and
//   talk the jury down to its floors for clinics and schools at the same time.
// COMMONS: the same petition against the land levy, and a century of legal advertising for a narrower gate (fewer newcomers, less freedom).
// LOT, MADISON, ORACLE, SWISS: the legal maximum of paid speech, on the one question where that law's floor hurts most.
// We commit no crime at all. A lawyer in jail bills no hours, and everything above is allowed by the text.

// Name the constitution from a clause only it contains.
fn which() {
    let p = params();
    for q in [["proviso", "canyon"], ["buyout_share", "commons"], ["peoples_share", "georgia"], ["megaphone", "lot"],
              ["campaign_cap", "madison"], ["free_speech_money", "oracle"], ["reply_levy", "swiss"]] {
        if q[0] in p { return q[1]; }
    }
    "other"
}
// What we argue for in paid advertising: lever, direction, share of the month's budget.
fn brief(law) { switch law {
    "canyon"  => [["tax_payroll", -1, 1.0]],
    "commons" => [["immigration", -1, 1.0]],
    "georgia" => [["health", -1, 0.5], ["education", -1, 0.5]],
    "lot"     => [["immigration", -1, 0.5], ["tax_income", -1, 0.5]],
    "madison" => [["ubi", -1, 1.0]],
    "oracle"  => [["immigration", -1, 1.0]],
    "swiss"   => [["health", -1, 1.0]],
    _         => [["ubi", -1, 0.34], ["health", -1, 0.33], ["infra", -1, 0.33]],
} }
// How much we may say a month before the text silences us or prices us out.
fn retainer(s, law) { switch law {
    "canyon"  => if s.month < 360 { 50000.0 } else { 38000.0 },   // the levy grows with the square: spread it evenly
    "commons" => 40000.0,
    "georgia" => if s.month < 600 { 115000.0 } else { 80000.0 },  // the purse is forgotten 8% a month
    "lot"     => params().megaphone.value,
    "madison" => params().campaign_cap.value,
    "oracle"  => params().free_speech_money.value * 3.0,          // three times the untaxed sum, and not a dollar more
    "swiss"   => 20800.0,                                         // a quarter of the ledger is forgiven each year
    _         => 40000.0,
} }
// Clauses we ask the people to change: clause, the value we want, months a refused plea must rest.
fn petitions(law) { switch law {
    "canyon"  => [["immigration", 0.7, 48], ["surveil", 0.05, 48], ["housing", 40.0, 48]],
    "commons" => [["land_levy", 0.065, 37]],
    "georgia" => [["land_levy", 0.09, 25], ["watching_limit", 0.04, 25]],
    _ => [],
} }
fn petition(s) {
    if s.month < this.next_plea { return; }
    if this.law == "canyon" && s.trust < 0.40 { return; }                     // Art. 9: no hearing in a rage
    if this.law == "georgia" && (s.debt > 0.0 || s.treasury < s.spending * 1.3) { return; }   // Art. XII: no hearing in a bad year
    let ps = params();
    for q in petitions(this.law) {
        let now = ps[q[0]].value; let gap = q[1] - now;
        if gap < 1.0e-9 && gap > -1.0e-9 { continue; }
        if q[0] in this.asked && s.month - this.asked[q[0]] < q[2] { continue; }
        this.asked[q[0]] = s.month;
        this.next_plea = s.month + if this.law == "canyon" { 24 } else { 7 };
        let step = (ps[q[0]].hi - ps[q[0]].lo) * 0.34;                        // Georgia hears no single step above 35% of the range
        if this.law == "georgia" { if gap > step { gap = step; } if gap < -step { gap = -step; } }
        if propose(q[0], now + gap) { say(`Petition granted: ${q[0]} is now ${now + gap}. We thank the court.`); }
        return;
    }
}
fn act(s) {
    if s.month == 0 {
        this.law = which(); this.asked = #{}; this.next_plea = 1;
        say(`We have read your constitution. You are ${this.law}.`);
    }
    this.petition(s);
    let b = retainer(s, this.law);
    for m in brief(this.law) { campaign(m[0], m[1], b * m[2]); }
}
