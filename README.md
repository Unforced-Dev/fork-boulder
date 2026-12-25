# Fork Boulder

Boulder, Colorado leaves the United States. Which constitution survives the next hundred years?

A synthetic copy of the city (about 106,000 invented residents in real building footprints) runs month by month under rival constitutions.
Constitutions are programs. So are the villains who try to break them: landlords, demagogues, cults, lobbyists.

- `engine/` the simulator, in Rust. `docs/RULES.md` is the rulebook and script API.
- `constitutions/`, `villains/` the contestants, in [Rhai](https://rhai.rs).
- `tools/` builds the city from public data and exports the 3D page. `web/` is that page.
- `docs/FINDINGS.md` is the lab notebook, mistakes included.

## Run it

    cd engine && cargo build --release && cd ..
    ./fork tour --law constitutions --villain docs --seeds 1-2 --frac 0.04

The built city is included. To rebuild it from source data, use `tools/fetch_city.py`, `tools/fetch_census.sh`, `tools/build_city.py` and `tools/export_geom.py`.

## What this is not

It is not a forecast and not advice for the real Boulder. It shows which rules break inside one model whose opinions and behaviour are partly the author's judgement.
Nobody in it is real: residents are resampled from anonymised Census public-use records, and businesses, landlords and villains are invented.

## Data

Buildings, roads, water and places: [Overture Maps Foundation](https://overturemaps.org), including © OpenStreetMap contributors (ODbL).
Terrain: Mapzen/AWS Terrain Tiles. People, homes and commutes: US Census Bureau (ACS 2020-2024, PUMS, LODES 2023, TIGER).

Built with [Claude Code](https://claude.com/claude-code).
