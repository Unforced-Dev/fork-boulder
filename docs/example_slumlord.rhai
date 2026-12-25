// name: Marlow Property Group
// kind: landlord
fn act(s) {
    if s.month == 0 { agenda("own_cap", 1.0); agenda("rent_cap", 1.0); agenda("upzone", 0.0); agenda("tax_land", 0.0); agenda("tax_vacant", 0.0); set_markup(1.25); }
    let price = home_price();
    if wallet() > price * 40.0 { buy_homes(entities()[0], (wallet() * 0.6 / price), 1.02); }
    if s.month % 24 == 20 { run_candidates(6, 20000.0); }
    if s.month % 6 == 0 && wallet() > 3e6 { for o in officials() { if greed(o) > 0.5 { bribe(o, 60000.0); } } }
    withhold(0.2);
}
