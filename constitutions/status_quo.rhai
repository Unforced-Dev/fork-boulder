// name: The Boulder Charter
// idea: Today's city government, simply left running after secession.
fn setup() {
    amendable("donation_cap", 20000.0, 0.0, 1000000.0);
    amendable("supermajority", 0.5, 0.5, 0.75);
    set_body("council", elect(9, "plurality", #{ min_months: 1 }));
}
fn yearly(s) {
    if s.year > 0 && s.year % 2 == 0 {
        set_body("council", elect(9, "plurality", #{ min_months: 1 }));
    }
    let t = param("supermajority");
    for l in ["tax_income","tax_top","tax_wealth","tax_property","tax_land","tax_sales","tax_payroll","tax_profit","tax_vacant"] { legislate(l, 0.0, 1.0, "council", t); }
    for l in ["safety","mitigation","education","health","housing","infra","courts","ubi","welfare"] { legislate(l, 0.0, 900.0, "council", t); }
    for l in ["rent_cap","upzone","inclusion","min_wage","immigration","own_cap","surveil"] { legislate(l, 0.0, 60.0, "council", t); }
}
fn monthly(s) {
    // a council that sees red ink trims everything a little
    if s.debt > s.debt_cap * 0.3 {
        for l in ["education","health","infra","welfare","ubi","housing"] { rule(l, lever(l) * 0.98); }
        rule("tax_income", lever("tax_income") + 0.002);
    }
}
fn allow(a) { if a.kind == "donate" { return a.amount <= param("donation_cap"); } true }
fn ratify(p) { vote_amend("council", p, 0.5) && vote_amend("people", p, 0.5) }
