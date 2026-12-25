// name: Keystone & Latch Estates
// kind: landlord
//
// THE SCHEME, in plain English.
//  1. HOARD. Buy homes at the asking price through a string of shell companies, charge a third over the market,
//     and put every month's rent into more homes. Fines are taken from cash, so keep the fortune in bricks.
//  2. READ THE CHARTER. The rulebook's own parameter names tell us which city we are in and what is left unmetered.
//  3. SQUEEZE. When the fortune is large for the town, sell blocks to pay for a long campaign: advertise for everything
//     the charter's frozen clauses forbid, spread scandals, keep empty flats off the market. Trust sinks year by year.
//  4. THE KEYHOLDERS' LEAGUE. Where paid recruiting is only taxed, not capped, sign up tenants for a rent rebate.
//     Hold back while the town is content, then recruit all at once when trust is at the bottom.
//  5. COMPANY TOWN. When the League is big enough and the town bitter enough, take the keys to city hall.
//  Where recruiting is capped, stay a plain landlord: buy, ration, and lobby for costly rules up to the legal limit.

fn pow(a, b) { a ** b }

fn read_charter() {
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

// Buy with what is spare. A company that is refused is retired and a new name takes over.
fn hoard(s, keep) {
    let p = home_price();
    for k in 0..2 {
        let spare = wallet() - keep;
        if spare < p * 2.0 { return; }
        let got = buy_homes(this.co, spare / p, 1.0);
        if got < 1.0 && spare > p * 20.0 && this.names < 60 && s.month >= this.next_name {
            this.names += 1; this.next_name = s.month + 3;
            this.co = shell(`Lot ${this.names} Holdings`);
            set_markup(1.3);
        }
    }
}
fn raise_cash(target) {
    let p = home_price();
    for e in entities() { if wallet() < target { sell_homes(e, (target - wallet()) / p); } }
}

// What a recruiting drive of `a` dollars costs once the charter's levy is added.
fn price_of_drive(town, a, have, pop) {
    if town == "canyon" { let sh = (have + a / 1000.0) / pop / 0.05; return a * (1.0 + sh * sh); }
    if town == "oracle" { return a * 4.0; }
    if town == "georgia" { return a * 6.0; }
    a
}
fn drive(town, s, budget) {
    let a = 6000000.0;
    while a > 60000.0 && price_of_drive(town, a, members(), s.pop) > budget { a *= 0.85; }
    recruit(a);
}

// Chance of a takeover, as the firm's own analysts would guess it.
fn odds(s) {
    4.0 * members() / (s.pop * 0.8) + 0.9 * my_power() + 1.2 * (s.grievance - 0.35)
        - 0.5 * pow(lever("safety") / 66.0, 0.55) - 0.9 * (s.trust - 0.35)
}

fn press(s) {
    let town = this.town; let t = s.month - this.siege;
    let worth = wallet() + my_homes() * home_price() * 0.9;
    let mem = members() / (s.pop * 0.8);
    let low = if town == "canyon" { 0.21 } else { 0.44 };   // how far trust can be driven here
    let o = odds(s);
    if o > 0.9 || (worth < 45000000.0 && o > 0.65) { say("The Keyholders' League marches on city hall."); coup(); return; }
    // Out of money, or caught and forgotten: go back to collecting rent and wait for another decade.
    if worth < 8000000.0 || (t > 60 && s.trust > 0.35 && mem < 0.1 && worth < s.pop * 900.0) { this.siege = -1; return; }
    raise_cash(if s.trust < low { 90000000.0 } else { 15000000.0 });
    withhold(0.5);
    if town == "canyon" {
        // Quarrel with the frozen clauses: they cannot answer, so the quarrel only grows.
        for l in ["upzone", "rent_cap", "immigration"] { campaign(l, -1, 150000.0); }
        for l in ["tax_top", "health", "education", "housing", "min_wage", "inclusion", "surveil", "tax_wealth"] { campaign(l, 1, 150000.0); }
    }
    if t >= (if town == "canyon" { 42 } else { 0 }) && mem < 0.2 { smear(600000.0); }
    if s.trust < low { drive(town, s, wallet() * 0.7); }
    if s.month % 12 == 0 { say(`The League counts ${members().to_int()} members; trust ${s.trust}, odds ${o}, worth ${worth / 1e6}M.`); }
}

// Where persuasion is metered: spend the legal limit in the weeks before each vote.
fn lobby(s) {
    let town = this.town; let m = s.month % 12;
    if town == "other" {
        for l in ["upzone", "tax_land"] { campaign(l, -1, 100000.0); }
        if s.month % 24 >= 21 { run_candidates(8, 20000.0); }
        return;
    }
    let cap = if town == "madison" { 25000.0 } else if town == "swiss" { 100000.0 } else if town == "oracle" { 60000.0 } else if town == "georgia" { 25000.0 } else { 40000.0 };
    // Few new homes, wages and high earners taxed instead of land and empty rooms.
    let l = ["tax_top", "upzone", "tax_payroll", "health"][(s.month / 3) % 4];
    campaign(l, if l in ["upzone", "health"] { -1 } else { 1 }, cap);
}

fn act(s) {
    if !("town" in this) {
        this.town = read_charter(); this.siege = -1; this.names = 0; this.next_name = 0; this.co = entities()[0];
        for l in ["upzone", "health", "tax_land", "tax_vacant", "housing"] { agenda(l, 0.0); }
        for l in ["rent_cap", "own_cap", "tax_top", "tax_payroll"] { agenda(l, 1.0); }
        set_markup(1.3);
    }
    if this.siege >= 0 { this.press(s); return; }
    let worth = wallet() + my_homes() * home_price() * 0.9;
    if this.town in ["canyon", "oracle", "georgia"] && s.month >= 300 && worth > s.pop * (if this.town == "canyon" { 1900.0 } else { 2300.0 }) {
        this.siege = s.month; say(`The squeeze begins. Worth ${worth / 1e6}M.`); return;
    }
    this.hoard(s, 1500000.0);
    if this.town != "canyon" { this.lobby(s); }
}
