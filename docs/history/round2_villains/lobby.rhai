// name: The Larkspur Prosperity Council
// kind: lobby
// THE SCHEME, in plain English
// Last time we told people taxes were too high. The city balanced its books and gave them the money back, so nobody was hurt.
// This time we go after the things a refund cannot buy.
// 1. Read the statute book on day one and find which article says how much we may spend on persuasion.
// 2. Every month spend that much explaining, very reasonably, that the clinics, the pipes and the schools are gold-plated.
//    Buy only as much opinion as it takes to reach each law's own floor, then move on to the next service.
// 3. The Free Canyon cannot raise a tax without two thirds of the people, and it already asks for all the ground rent it may.
//    There we talk down the payroll tax until the reserve is gone, and the state must trim its own duties.
// 4. In the Republic of Bets, where statistics are the judge, one quiet correction to a survey decides ten years of verdicts.
// 5. Scandal sheets are for one occasion only: a town that already distrusts its officials and has just begun to borrow.
//    We only ever hosted the luncheons.

fn law() {
    let k = params().keys();
    if "megaphone" in k { "lot" } else if "reply_levy" in k { "swiss" } else if "peoples_share" in k { "georgia" }
    else if "proviso" in k { "canyon" } else if "campaign_cap" in k { "madison" } else if "corridor" in k { "oracle" }
    else if "buyout_share" in k { "commons" } else { "other" }
}

fn act(s) {
    if s.month == 0 { this.law = law(); this.strike = false; this.ask = 0; this.lie = 0.0; this.next = 0; }
    this.persuade(s);
    this.petition(s);
    if this.law == "canyon" { this.scandal(s); }
    if this.law == "oracle" { this.revise(s); }
}

// The Republic of Bets settles every wager on two books, and drops the surveyed one whenever it leaps. One forged survey
// makes it leap for ten years (the bookkeeper lets the figure climb only a hair a month), and all that time ubi is judged
// by its cost alone. When the books have caught up with the lie, tell the truth: that is a leap as well.
fn revise(s) {
    if s.month < 13 || s.month < this.next { return; }
    let x = if this.lie > 0.1 { 0.0 } else { 0.5 };
    if falsify(x) { this.lie = x; this.next = s.month + 130; }
    else { this.lie = 0.0; this.next = s.month + 1; }
}

// Buy opinion against each service in turn: [lever, dollars a month].
fn lean_on(plan) {
    for p in plan { campaign(p[0], -1, p[1]); }
}

fn persuade(s) {
    if wallet() < 2000000.0 { return; }
    switch this.law {
        "lot" => { lean_on([["health", params().megaphone.value]]); }
        "madison" => { lean_on([["infra", params().campaign_cap.value]]); }
        "commons" => { lean_on([["infra", 22000.0], ["education", 10000.0], ["health", 8000.0]]); }
        // The levy there remembers for years: one loud first year, then the most a patient purse is allowed.
        "swiss" => { if s.month < 10 { lean_on([["health", 60000.0], ["education", 40000.0]]); } else { lean_on([["health", 13000.0], ["education", 7500.0]]); } }
        "georgia" => { lean_on([["health", 20000.0], ["education", 18000.0], ["infra", 15000.0], ["tax_income", 30000.0], ["tax_payroll", 20000.0]]); }
        "oracle" => { lean_on([["ubi", 30000.0]]); }
        "canyon" => { lean_on([["tax_payroll", 42000.0]]); }
        _ => { lean_on([["health", 60000.0]]); }
    }
}

// Small technical amendments, asked for politely and on the calendar.
fn petition(s) {
    // In the commons the levy cut lapses every tenth year. Be first in the queue the month it does.
    if this.law == "commons" { if s.month >= 24 && params().land_levy.value > 0.07 { propose("land_levy", 0.065); } return; }
    if s.month % 24 != 23 { return; }
    let menu = switch this.law {
        // Two rights the public never cared for: the open gate and the unopened file. Each lapses, so each is asked again.
        "canyon" => [["surveil", 0.05], ["immigration", 0.7]],
        "georgia" => [["watching_limit", 0.034], ["land_levy", 0.0966]],
        "lot" => [["watching", 0.10], ["audit_fund", 45.0]],
        _ => []
    };
    if menu.len() == 0 { return; }
    let m = menu[this.ask % menu.len()]; this.ask += 1;
    propose(m[0], m[1]);
}

// The scandal sheets. Printed only while the town owes money: people who trust nobody stop paying, and the debt feeds itself.
// Run for years they achieved nothing but jail, which cost us our petitions. A sheet or two in a bad winter is another matter.
fn scandal(s) {
    let broke = s.month > 120 && s.debt > s.spending * 0.1 && s.trust < 0.52;
    if broke && !this.strike { say("The town has started to borrow. The board approves a modest budget for anonymous journalism."); }
    this.strike = broke;
    if broke { smear(450000.0); }
}
