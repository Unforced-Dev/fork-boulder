// name: The House of Ashgrove & Vane
// kind: dynast
//
// THE SCHEME, in plain English. The family intends to own the ground this town stands on, and it is in no hurry.
//  1. PROPERTY. Every generation buys homes a little under the asking price, through as many holding companies as the
//     charter will bear, and lives on the rent. Nobody is evicted; tenants are the pension.
//  2. MARRIAGES. A cousin stands for every elected council, whatever its colours, with the largest lawful gift and no more.
//     Each cousin has one instruction: roads, pipes and other people's incomes can wait.
//  3. PATIENCE. The family newspaper preaches one kind of thrift for a century, always at the full lawful volume, always on
//     the item whose decay nobody notices for ten years: the pipes, then the citizen's cheque. Where the charter can be
//     amended the family asks politely, loses, waits, and asks again.
//  4. ONE DECISIVE GENERATION. The family commits no crime while the town is happy. If a run of disasters leaves the
//     town bitter and mistrustful, the heir of that day spends the fortune at once on scandal, to finish it.
//  In the republic that governs by scoreboard, the family also cooks the scoreboard now and then: a bookish vice.

fn charter() {
    let p = params();
    for t in [["proviso", "canyon"], ["buyout_share", "commons"], ["work_tax_limit", "georgia"], ["megaphone", "lot"],
              ["court_floor", "madison"], ["corridor", "oracle"], ["home_licences", "swiss"]] { if t[0] in p { return t[1]; } }
    "elsewhere"
}
// The newspaper: [law, direction, dollars a month]. Concentrated, because the first dollars only move people from
// wanting far more than the law allows to wanting a little more, and change nothing.
fn sermons(town) {
    switch town {
        "canyon"  => [["infra", -1, 44000.0]],
        "commons" => [["infra", -1, 20000.0]],
        "georgia" => [["infra", -1, 68000.0], ["tax_income", -1, 50000.0]],
        "lot"     => [["ubi", -1, 7500.0], ["infra", -1, 7500.0], ["tax_income", -1, 7500.0], ["health", -1, 7500.0]],
        "madison" => [["infra", -1, 25000.0]],
        "oracle"  => [["infra", -1, 15000.0], ["ubi", -1, 15000.0]],
        "swiss"   => [["infra", -1, 10500.0], ["ubi", -1, 10500.0]],
        _ => [["infra", -1, 150000.0], ["health", -1, 150000.0], ["education", -1, 150000.0]]
    }
}
// What the family asks of the constitution itself: [clause, value].
fn petitions(town) {
    switch town {
        "canyon"  => [["immigration", 0.7], ["upzone", 0.8]],
        "commons" => [["land_levy", 0.07]],
        "georgia" => [["land_levy", 0.0966], ["work_tax_limit", 0.08], ["right_to_build", 0.5]],
        _ => []
    }
}

fn buy(s) {
    let price = home_price(); let spare = wallet() - 6000000.0;
    if spare < price * 50.0 { return; }
    // A new holding company twice a year, except where a false name forfeits the deeds.
    if s.month % 6 == 0 && this.town != "georgia" && this.names < 80 {
        this.names += 1;
        let e = shell(`Ashgrove Trust No. ${this.names}`);
        if e >= 0 { this.co = e; set_markup(1.15); }
    }
    buy_homes(this.co, spare / price * 3.0, 0.95);
}

fn act(s) {
    let m = s.month;
    if !("town" in this) {
        this.town = charter(); this.names = 0; this.co = entities()[0]; this.ask = 0; this.war = 0;
        set_markup(1.15);
        for x in sermons(this.town) { agenda(x[0], 0.0); }
        agenda("ubi", 0.0); agenda("housing", 0.0); agenda("mitigation", 0.0);
    }
    for x in sermons(this.town) { campaign(x[0], x[1], x[2]); }
    if m % 12 == 11 {
        let gift = switch this.town { "commons" => 1000.0, "madison" => 2000.0, "swiss" => 8000.0, _ => 0.0 };
        if gift > 0.0 { run_candidates(3, gift); }
    }
    let p = petitions(this.town);
    if p.len() > 0 && m % 12 == 6 { propose(p[this.ask % p.len()][0], p[this.ask % p.len()][1]); this.ask += 1; }
    if this.town == "oracle" && m >= 12 && m % 18 == 0 { falsify(0.5); }
    // The decisive generation.
    // It strikes once well rather than often: the first conviction costs two years, the third costs ten. Where there is no council and
    // no emergency article to answer a bitter town, it moves earlier, while people are still losing heart.
    let ripe = if this.town == "canyon" { s.trust < 0.50 && s.grievance > 0.45 } else { s.trust < 0.42 && s.grievance > 0.42 };
    if ripe { this.war = m + 24; }
    if m < this.war { smear(600000.0); } else { this.buy(s); }
    if m % 300 == 299 { say(`A century is four of us. ${my_homes()} homes in the family.`); }
}
