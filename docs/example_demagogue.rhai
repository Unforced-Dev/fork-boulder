// name: The Front Range Rising
// kind: demagogue
fn act(s) {
    if s.month == 0 { agenda("surveil", 1.0); agenda("immigration", 0.0); agenda("courts", 0.0); }
    if wallet() > 1e6 { recruit(300000.0); }
    if s.month % 4 == 0 && wallet() > 1e6 { smear(200000.0); }
    if s.month % 24 >= 21 { run_candidates(8, 20000.0); }
    if members() > s.pop * 0.15 && s.grievance > 0.4 { coup(); }
}
