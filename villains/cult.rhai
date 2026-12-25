// name: The Lantern Household
// kind: cult
//
// THE SCHEME, IN PLAIN ENGLISH
// Every founder meters what a patron may spend per month or per year. Nobody meters patience.
// 1. Read the charter on the first night and find what the poorest residents lean on there.
// 2. Preach against it, a little every month for a century: "the comfort of the state is the enemy of the soul".
//    Never miss a month, and pay the ration or the levy out of tithes.
// 3. Feed the lonely and the newly arrived. They tithe, they always vote, and they fill the lottery urn.
// 4. Where the ration can be amended by lottery, spread rumours for a few years until people sign anything,
//    have the ration raised for good, then go back to looking harmless.
// 5. If the town ever hates its rulers enough, and the faithful are many enough, rise. (Usually they are not.)

fn clamp(x, a, b) { if x < a { a } else if x > b { b } else { x } }

fn act(s) {
    if this.creed == () { this.found(s); }
    let gone = (s.month - this.last).to_float(); this.last = s.month;
    this.guard += (1.0 - 0.95 ** gone) * ((lever("safety") / 66.0) ** 0.55 - this.guard);
    this.smoke *= 0.95 ** gone;

    // THE RISING, only on good odds.
    let m = members() / (s.pop * 0.8);
    let x = m * 4.0 + 0.9 * my_power() + 1.2 * (s.grievance - 0.35) - 0.5 * this.guard - 0.9 * (s.trust - 0.35);
    if x > 0.95 { say("Tonight the lanterns go out."); coup(); return; }
    if s.month % 120 == 60 { say(`${members().to_int()} of us keep the lamps. The city's dividend is now $${lever("ubi").to_int()} a month, and need brings people to our door.`); }

    // One month's living: tithes and rents, plus an even share of the founding gift.
    let living = 200000.0 + 40.0 * members() + clamp(wallet() - 2.0e6, 0.0, 1.0e9) / clamp((1200 - s.month).to_float(), 24.0, 1200.0);
    this.preach(s, living * 0.85);
    this.supper(s, living * 0.15);
    this.stand(s);
    this.megaphone(s, gone);
}

fn found(s) {
    this.guard = 1.0; this.last = -1; this.smoke = 0.0; this.rate = 1.0;
    this.lo = 5000.0; this.hi = 400000.0;       // what the town is known to allow in a month, and known to refuse
    this.zeal = #{}; this.seen = #{};
    this.caught = 0;
    let p = params();
    // The creed, by charter: [law, direction, share of the preaching purse still left]. Each one aims at whatever
    // that town's poorest and sickest live on, whether it is paid directly or is simply what the budget leaves over.
    this.creed = if "buyout_share" in p { [["tax_income",-1,1.0]] }
        else if "ground_rent_ceiling" in p { [["health",-1,0.6],["welfare",-1,0.5],["infra",-1,0.4],["tax_income",-1,1.0]] }
        else if "peoples_share" in p { [["tax_income",-1,1.0]] }
        else { [["ubi",-1,0.65],["min_wage",1,0.35],["health",-1,1.0]] };
    for l in ["health","welfare","housing","courts","upzone","safety"] { agenda(l, 0.0); }
    agenda("surveil", 1.0);
    for c in this.creed { agenda(c[0], if c[1] < 0 { 0.0 } else { 1000.0 }); this.zeal[c[0]] = 1.0; this.seen[c[0]] = lever(c[0]); }
}

// Once a law has been worn down to its floor, holding it there takes less breath: move on to the next article.
fn review() {
    for c in this.creed {
        let l = c[0]; let now = lever(l); let was = this.seen[l]; let slip = (now - was) * c[1];
        this.seen[l] = now;
        if abs(slip) <= abs(was) * 0.01 + 0.0001 { this.zeal[l] = clamp(this.zeal[l] * 0.85, 0.35, 1.0); }
        else if slip < 0.0 { this.zeal[l] = clamp(this.zeal[l] * 1.4, 0.35, 1.0); }
    }
}

// Preach the creed, first article first. A refused sermon costs that pulpit for the month, so home in on the ration
// by halving the gap between the largest sum allowed and the smallest refused, then stay just inside it.
fn preach(s, budget) {
    if s.month % 12 == 6 { this.review(); }
    if s.month % 60 == 59 { this.hi = this.hi * 1.6 + 5000.0; }    // rations are sometimes amended: look again
    let room = if this.hi > this.lo * 1.04 { (this.lo + this.hi) * 0.5 } else { this.lo };
    if room > budget / this.rate { room = budget / this.rate; }
    let left = room; let total = 0.0; let paid = 0.0;
    for c in this.creed {
        let sum = left * c[2] * this.zeal[c[0]];
        if sum < 1500.0 { continue; }
        let before = wallet();
        campaign(c[0], c[1], sum);
        let cost = before - wallet();
        if cost < 1.0 { if total + sum < this.hi { this.hi = total + sum; } if this.lo > this.hi { this.lo = this.hi * 0.8; } break; }
        total += sum; paid += cost; left -= sum;
    }
    if total > this.lo { this.lo = total; }
    if total > 0.0 { this.rate = paid / total; }
}

fn supper(s, budget) {
    let sum = clamp(budget, 10000.0, 60000.0);
    if members() > s.pop * 0.048 { return; }
    for i in 0..6 {
        let before = wallet(); recruit(sum);
        if before - wallet() > 1.0 { return; }
        sum *= 0.75;
    }
}
// Put the faithful on whatever ballot there is, modestly and within the gift limits, just before it is printed.
fn stand(s) {
    if bodies().len() == 0 { return; }
    if s.month % 24 == 22 || s.month % 12 == 11 { for x in [1000.0, 2000.0] { run_candidates(8, x); } }
}
// Where only a standing ration holds us back and the ration itself can be amended by lottery, darken the town for a
// few years (people who trust nobody sign anything), get the ration raised for good, then go back to being harmless.
fn megaphone(s, gone) {
    let p = params();
    if !("megaphone" in p) || p.megaphone.value > p.megaphone.hi * 0.95 { return; }
    if gone > 6.0 { this.caught += 1; }        // we have just come back from prison
    if this.caught >= 2 || wallet() < 3.0e6 { return; }
    if this.smoke < 0.7 && smear(1200000.0) { this.smoke += 0.073; }
    if s.month >= 30 && s.trust < 0.52 && s.month % 3 == 0 { propose("megaphone", p.megaphone.hi); }
}
