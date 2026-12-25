//! Policy levers: everything a government can set. Opinions about them are linear in who you are.
pub struct Lever { pub name: &'static str, pub lo: f64, pub hi: f64, pub def: f64, pub us: f64,
    /// opinion weights, in units of the lever's full range:
    /// base, right, growth, authority, renter, owner, rich, student, old, poor
    pub w: [f64; 10], pub sal: f64, pub doc: &'static str }
macro_rules! l { ($n:expr,$lo:expr,$hi:expr,$d:expr,$u:expr,$w:expr,$s:expr,$doc:expr) => { Lever{name:$n,lo:$lo,hi:$hi,def:$d,us:$u,w:$w,sal:$s,doc:$doc} } }
pub const N: usize = 25;
pub static LEVERS: [Lever; N] = [
 l!("tax_income",0.0,0.6,0.12,0.18,[0.24,-0.16,0.0,0.03,0.0,0.0,-0.03,0.0,0.0,-0.06],1.0,"flat rate on income above $1,500/month per person"),
 l!("tax_top",0.0,0.6,0.08,0.10,[0.24,-0.24,0.0,0.0,0.03,0.0,-0.14,0.04,0.0,0.05],0.9,"extra rate on household income above $15,000/month"),
 l!("tax_wealth",0.0,0.08,0.0,0.0,[0.09,-0.16,0.0,0.0,0.03,-0.02,-0.09,0.04,-0.02,0.04],0.6,"yearly rate on household cash wealth above $1M"),
 l!("tax_property",0.0,0.05,0.006,0.006,[0.17,-0.06,0.02,0.0,0.05,-0.07,-0.02,0.02,-0.05,0.02],0.8,"yearly rate on the value of buildings (not land)"),
 l!("tax_land",0.0,0.10,0.0,0.0,[0.08,-0.07,0.06,0.0,0.05,-0.06,-0.02,0.02,-0.04,0.02],0.5,"yearly rate on land value; does not discourage building"),
 l!("tax_sales",0.0,0.25,0.088,0.088,[0.30,0.03,0.0,0.02,-0.03,0.02,0.03,-0.03,0.0,-0.08],0.6,"rate on spending in town"),
 l!("tax_payroll",0.0,0.35,0.08,0.10,[0.27,-0.09,-0.03,0.0,0.0,0.0,-0.03,0.02,0.04,0.0],0.5,"rate on all wages paid in town, commuters included"),
 l!("tax_profit",0.0,0.6,0.20,0.24,[0.36,-0.20,-0.05,0.0,0.03,0.0,-0.06,0.05,0.0,0.03],0.6,"rate on firm profits; drives firms away when high"),
 l!("tax_vacant",0.0,0.25,0.0,0.0,[0.22,-0.17,0.0,0.0,0.12,-0.02,-0.04,0.05,-0.02,0.05],0.5,"yearly rate on the value of homes left empty over 3 months"),
 l!("safety",0.0,300.0,60.0,60.0,[0.21,0.05,0.0,0.13,-0.02,0.03,0.02,-0.05,0.06,-0.01],0.8,"police and emergency, $ per resident per month"),
 l!("mitigation",0.0,150.0,22.0,22.0,[0.24,-0.05,-0.02,0.0,-0.01,0.05,0.02,0.0,0.03,0.0],0.5,"fire, flood and water resilience, $ per resident per month"),
 l!("education",0.0,800.0,260.0,260.0,[0.40,-0.10,0.03,0.0,0.01,0.0,0.0,0.10,-0.05,0.0],0.8,"schools and the university, $ per resident per month"),
 l!("health",0.0,900.0,300.0,330.0,[0.42,-0.13,0.0,0.0,0.02,0.0,-0.02,0.0,0.09,0.05],0.9,"$ per resident per month"),
 l!("housing",0.0,500.0,20.0,20.0,[0.16,-0.13,0.05,0.0,0.10,-0.05,-0.03,0.04,-0.01,0.08],0.8,"public home building, $ per resident per month"),
 l!("infra",0.0,500.0,150.0,150.0,[0.33,-0.04,0.05,0.0,0.0,0.01,0.0,0.02,0.0,0.0],0.6,"roads, water, power, transit, $ per resident per month"),
 l!("courts",0.0,150.0,20.0,20.0,[0.22,0.0,0.0,-0.05,0.0,0.02,0.02,0.0,0.01,0.0],0.3,"courts, auditors and a free press fund, $ per resident per month"),
 l!("ubi",0.0,3000.0,0.0,0.0,[0.14,-0.13,0.0,-0.02,0.04,-0.02,-0.06,0.06,-0.03,0.09],0.7,"unconditional $ per adult citizen per month"),
 l!("welfare",0.0,3000.0,700.0,650.0,[0.30,-0.16,0.0,0.0,0.03,-0.02,-0.03,0.04,0.02,0.09],0.7,"minimum income guarantee, $ per person per month, means tested"),
 l!("rent_cap",0.0,1.0,1.0,1.0,[0.45,0.26,0.10,0.0,-0.26,0.10,0.10,-0.10,0.02,-0.10],0.9,"most a sitting tenant's rent may rise per year; 1 = no limit"),
 l!("upzone",0.0,1.0,0.12,0.12,[0.34,0.0,0.30,0.0,0.12,-0.12,0.0,0.09,-0.09,0.02],1.0,"how much extra building zoning allows"),
 l!("inclusion",0.0,0.6,0.25,0.25,[0.35,-0.17,-0.05,0.0,0.09,-0.02,-0.03,0.03,0.0,0.05],0.4,"share of new units that must be sold below market to the city"),
 l!("min_wage",0.0,50.0,16.8,16.8,[0.42,-0.14,0.0,0.0,0.04,0.0,-0.03,0.06,0.0,0.06],0.6,"$ per hour"),
 l!("immigration",0.0,1.0,0.7,1.0,[0.58,-0.12,0.18,-0.18,0.05,-0.05,0.0,0.10,-0.05,0.0],0.7,"how open the border is to new residents"),
 l!("own_cap",0.0,1.0,1.0,1.0,[0.50,0.28,0.05,0.0,-0.12,0.0,0.10,-0.04,0.03,-0.05],0.5,"most of the city's homes one owner may hold, as a share x10 percent (1 = no limit, 0.1 = 1% of homes)"),
 l!("surveil",0.0,1.0,0.15,0.15,[0.20,0.03,0.0,0.30,0.0,0.02,0.01,-0.08,0.06,0.0],0.6,"police powers over private life; deters crime and plots, costs freedom"),
];
pub fn idx(n: &str) -> Option<usize> { LEVERS.iter().position(|l| l.name == n) }
