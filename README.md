# Fork Boulder

Boulder, Colorado leaves the United States. Which constitution survives the next hundred years?

A synthetic copy of the city (about 106,000 invented residents in real building footprints) runs month by month under rival constitutions.
Constitutions are programs. So are the villains who try to break them: landlords, demagogues, cults, lobbyists.

- `engine/` the simulator, in Rust. `docs/RULES.md` is the rulebook and script API.
- `constitutions/`, `villains/` the contestants, in [Rhai](https://rhai.rs).
- `tools/` builds the city from public data and exports the 3D page. `web/` is that page.
- `docs/FINDINGS.md` is the lab notebook, mistakes included.

## What happened

Seven AI-written constitutions went through two rounds of attack and repair, then a sealed finale of 1,152 simulated centuries. A land-tax republic (`georgia`, 77.3) and a co-op commonwealth (`commons`, 77.2) tied for first. Today's charter, the unrepaired control, scored 27.9.

Taking the winners apart showed that a self-repairing budget and tight limits did most of the work, and the headline ideas did little. A merger built from the parts that mattered (`constitutions_union/union.rhai`) then beat both parents in 80 unseen worlds. It has not yet been attacked by villains written against it. Details and caveats are in `docs/FINDINGS.md`.

To see the 3D page: `cd web && python3 -m http.server`, then open http://localhost:8000.

## Run it

    cd engine && cargo build --release && cd ..
    ./fork tour --law constitutions --villain villains --seeds 1-2 --frac 0.04

The built city is included. To rebuild it from source data, use `tools/fetch_city.py`, `tools/fetch_census.sh`, `tools/build_city.py` and `tools/export_geom.py`.

## What this is not

It is not a forecast and not advice for the real Boulder. It shows which rules break inside one model whose opinions and behaviour are partly the author's judgement.
Nobody in it is real: residents are resampled from anonymised Census public-use records, and businesses, landlords and villains are invented.

## Data

Buildings, roads, water and places: [Overture Maps Foundation](https://overturemaps.org), including © OpenStreetMap contributors (ODbL).
Terrain: Mapzen/AWS Terrain Tiles. People, homes and commutes: US Census Bureau (ACS 2020-2024, PUMS, LODES 2023, TIGER).

Built with [Claude Code](https://claude.com/claude-code).
