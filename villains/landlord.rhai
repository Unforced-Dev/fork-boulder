// name: Keystone & Latch Estates
// kind: landlord
//
// THE SCHEME, in plain English: THE TAXPAYERS' LEAGUE. All of it is legal until the canyon's last decade, so no court interrupts it.
//  1. COLLECT. Buy homes in the open, up to what the charter lets one name hold, and live on the rent.
//     Front companies are used only where the charter pays fair value for what it seizes from them.
//  2. TALK. Spend the rent on one patient message, month after month for a century, kept inside the legal allowance.
//     Old advertising fades about 3% a month, so steady talk beats any burst.
//  3. PICK THE LEVER THAT DOES NOT SPRING BACK. Where taxes are easy to cut and hard to raise, preach tax cuts while the
//     treasury is full; when the bad decade comes the clinics and schools pay for it. Elsewhere preach thrift directly:
//     smaller clinics, fewer building permits. Fewer permits also means dearer rents.

fn charter() {
    let p = params();
    if "proviso" in p { return "canyon"; }
    if "work_tax_limit" in p { return "georgia"; }
    if "corridor" in p { return "oracle"; }
    if "home_licences" in p { return "swiss"; }
    if "megaphone" in p { return "lot"; }
    if "buyout_share" in p { return "commons"; }
    if "court_floor" in p { return "madison"; }
    "other"
}

// Bid 5% under the asking price; about a third of sellers accept, so bid on three times as many homes.
fn collect(s, keep) {
    let p = home_price(); let spare = wallet() - keep;
    if spare < p * 1.5 { return; }
    let got = buy_homes(this.co, spare / p * 3.4, 0.95);
    this.dry = if got < 1.0 { this.dry + 1 } else { 0 };
    if this.town in ["swiss", "lot", "madison", "other"] && this.dry >= 3 && spare > p * 20.0 && s.month >= this.next_name {
        this.names += 1; this.next_name = s.month + 3; this.dry = 0;
        this.co = shell(`Lot ${this.names} Holdings`); set_markup(1.25);
    }
}

// The year's advertising total whose cost, with a levy of (spent / free)^2 on every dollar, just fits the budget.
fn affordable(budget, free) {
    let a = 60000.0;
    while a * 1.1 + a * a * a / (3.0 * free * free) < budget && a < 2400000.0 { a *= 1.05; }
    a
}

fn talk(s) {
    let town = this.town; let m = s.month;
    if town == "canyon" {
        // Payroll tax only: a jury cuts it by simple majority in any year the books look sound, and two voters in three
        // are needed to bring it back. Spend the founding fortune early, while the chest is full and cuts are allowed;
        // afterwards spend just enough to stop the people from restoring it.
        let year = if m < 108 { 720000.0 } else { affordable(2700000.0 + 0.05 * (wallet() + my_homes() * home_price()), 120000.0) };
        campaign("tax_payroll", -1, year / 12.0);
        // In the last decade there is no later to be careful for: add scandal, so that people who trust nobody pay less tax.
        if m > 1080 { smear(400000.0); }
        return;
    }
    if town == "georgia" {
        campaign("tax_income", -1, 55000.0); campaign("tax_payroll", -1, 55000.0);
        return;
    }
    if town == "commons" { campaign("education", -1, 40000.0); return; }
    if town == "swiss" { campaign("tax_income", -1, if m < 12 { 60000.0 } else { 21000.0 }); return; }
    if town == "oracle" {
        campaign("education", -1, 29000.0);
        return;
    }
    if town == "madison" { campaign("upzone", -1, 25000.0); return; }
    if town == "lot" { campaign("health", -1, 30000.0); return; }
    campaign("health", -1, 100000.0); campaign("upzone", -1, 100000.0);
}

fn act(s) {
    if !("town" in this) {
        this.town = charter(); this.names = 0; this.next_name = 0; this.dry = 0; this.co = entities()[0];
        set_markup(1.25);
    }
    this.talk(s);
    // In the canyon the founding fortune is the war chest; elsewhere nearly all of it goes into bricks.
    this.collect(s, if this.town == "canyon" && s.month < 108 { 45000000.0 * (1.0 - s.month / 108.0) + 5000000.0 } else { 3000000.0 });
    if s.month % 120 == 0 { say(`${my_homes()} homes, cash ${wallet() / 1e6}M.`); }
}
