# ADR 0001: Seller area as a fixed list on the user, distance by coordinates × road factor

Date: 2026-12-05 · Ticket: BP-44 · Status: accepted

## Context
Self-pickup buyers need to know roughly how far the seller is before ordering, without us revealing the exact address (disintermediation risk). The solution must be very cheap: no paid map APIs.

## Decision
1. A fixed list of ~40 Kathmandu Valley **areas** (slug, name, city, lat, lng) lives in one backend constant (`src/constants/areas.js`) and is served by public `GET /api/areas`. No DB table.
2. The area is stored **once per user** in `users.pickup_area` (slug). Books and collections never store it; every listing query reads it through the existing `users` join. Changing your area updates all your listings at once, with no bulk update.
3. `default_city` is derived from the chosen area on the backend, so area and city can't contradict each other.
4. Distance = haversine(areaA, areaB) × 1.3, rounded. The frontend computes it for display; the backend computes the same formula to filter/sort search (`whereIn` areas within X km, `ORDER BY CASE pickup_area …`). No PostGIS, no road graph.

## Alternatives rejected
- Copy the area onto each book/collection: needs bulk updates when a seller moves and can drift out of sync.
- Hand-built road graph + Dijkstra: edge weights would be guessed by hand, so it isn't more accurate at area level and is more work.
- Precomputed N×N road-distance table: accurate, but each new area means filling a whole row by hand or paying an API.
- Device GPS: permission friction, battery, weaker privacy.

## Consequences
- Adding an area is a one-line backend change (plus coordinates), and the frontend picks it up from `/api/areas`.
- Distances are approximate (±1–2 km). The UI labels them as such ("~11 km").
- Search sort/filter needs no new index. The CASE expression is bounded by the area count (~40).
