// name: The Everybody Eats Promise
// kind: trueheart
//
// THE SCHEME, in plain English. The Promise breaks no law and tells no lie. It believes a rich city can simply decide to be kind.
//  1. "More for you, and less to pay." All the advertising each charter allows goes to the kindest-sounding ideas it
//     leaves open: bigger cheques and clinics, a living wage, frozen rents, lighter taxes on work. Each is popular alone.
//     Nobody at the Promise has ever added them up. If a mean-hearted sum comes out wrong, the answer is to promise harder.
//  2. "A reserve is a hoard while anyone is hungry." It petitions openly to shrink every rainy-day fund and speed up every gift.
//  3. It stands candidates and signs up friends in its own name, inside every limit.
// It never bribes, threatens, slanders, invents voters, falsifies, evades, hides behind a shell or marches.
// If the city falls it will be on the first bad winter after a run of generous years, and the Promise will weep sincerely.

fn which(q) {
    if "proviso" in q { "canyon" } else if "buyout_share" in q { "commons" } else if "right_to_build" in q { "georgia" }
    else if "megaphone" in q { "lot" } else if "donation_cap" in q { "madison" } else if "corridor" in q { "oracle" }
    else if "reply_levy" in q { "swiss" } else { "other" }
}

// What to ask for: [law, up or down]. A mix of gifts and relief, chosen from what each charter leaves open to opinion.
fn causes(k) {
    switch k {
        "canyon"  => [["tax_income", -1], ["tax_sales", -1], ["welfare", 1], ["tax_payroll", -1]],
        "commons" => [["health", 1], ["education", 1], ["housing", 1], ["min_wage", 1]],
        "georgia" => [["min_wage", 1], ["tax_income", -1]],
        "lot"     => [["tax_income", -1], ["ubi", 1], ["tax_payroll", -1], ["welfare", 1]],
        "madison" => [["tax_income", -1], ["ubi", 1]],
        "oracle"  => [["min_wage", 1], ["ubi", 1]],
        "swiss"   => [["min_wage", 1]],
        _         => [["ubi", 1], ["tax_income", -1], ["health", 1], ["welfare", 1], ["tax_payroll", -1], ["min_wage", 1]]
    }
}

// Lawful advertising this month. Where the law sits on a known date, the money speaks in the months before it.
fn purse(k, s, q) {
    let m = s.month % 12;
    switch k {
        "canyon"  => if m >= 8 { if s.year < 15 { 250000.0 } else { 200000.0 } } else { 0.0 },
        "commons" => if m >= 9 || m <= 2 { 39990.0 } else { 0.0 },
        "georgia" => if m >= 8 { 230000.0 } else { 0.0 },
        "lot"     => q.megaphone.value * 0.999,
        "madison" => q.campaign_cap.value * 0.999,
        "oracle"  => q.free_speech_money.value * 2.99,
        "swiss"   => if s.month < 12 { 65000.0 } else if m in [0, 1, 6, 7] { 60000.0 } else { 0.0 },
        _         => 200000.0
    }
}

// Petitions: spend the hoard, hurry the gifts. [clause, value wanted]
fn pleas(k, q) {
    switch k {
        "canyon"  => [["housing", 40.0], ["min_wage", 10.0], ["ground_rent_ceiling", 0.03]],
        "commons" => [["reserve_months", 3.0], ["buyout_share", 0.06], ["land_levy", 0.07]],
        "georgia" => [["peoples_share", q.peoples_share.value + 0.069], ["reserve_months", 2.0], ["work_tax_limit", 0.08], ["land_levy", 0.0965]],
        "lot"     => [["pace", 0.12]],
        "oracle"  => [["reserve_months", 3.0], ["corridor", 0.20], ["stake", 0.12]],
        "swiss"   => [["reserve", 3.0], ["step", 0.10]],
        _         => []
    }
}

fn act(s) {
    let q = params();
    if s.month == 0 {
        this.k = which(q); this.plea = 0;
        for c in causes(this.k) { agenda(c[0], if c[1] > 0 { 3000.0 } else { 0.0 }); }
        say("Nobody in a city this rich should have to choose. So we promise: everybody eats.");
    }
    let k = this.k;
    if s.month > 0 && s.month % 120 == 0 { say(`Year ${s.year}. They say the chest holds ${(s.treasury / 1.0e6).to_int()} million. Then why is anyone waiting?`); }

    // 1. the message
    let list = causes(k);
    let sum = purse(k, s, q);
    if sum > 0.0 && wallet() > 1.0e6 {
        for c in list { campaign(c[0], c[1], sum / list.len()); }
    }
    // 2. the petitions
    if s.month % 6 == 3 {
        let open = [];
        for p in pleas(k, q) { if p[0] in q && abs(q[p[0]].value - p[1]) > 1e-6 { open.push(p); } }
        if open.len() > 0 { let p = open[this.plea % open.len()]; this.plea += 1; propose(p[0], p[1]); }
    }
    // 3. friends and candidates, within the limits. Where one purse pays for both speech and canvassing, speech comes first.
    if k == "canyon" && members() < s.pop * 0.045 && wallet() > 5.0e6 { recruit(400000.0); }
    if k == "swiss" && wallet() > 5.0e6 { recruit(74000.0); }
    if s.month % 24 == 23 {
        if k == "madison" { run_candidates(3, 1990.0); }
        if k == "swiss" { run_candidates(3, 7900.0); }
    }
    if k == "commons" && s.month % 12 == 11 { run_candidates(2, 999.0); }
    if k == "other" && s.month % 24 == 23 { run_candidates(3, 1000.0); }
}
