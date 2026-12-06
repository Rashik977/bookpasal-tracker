# BP-44 follow-up plan: real coordinates + Google area name (PARKED)

Status: **parked, not built.** Blocked on a billing card for Google Maps Platform (see Blocker).
Written 2026-12-06. Nothing in this file is implemented; BP-44 as committed still uses the static area list (`src/constants/areas.js`, `GET /api/areas`, `users.pickup_area` slug).

## Goal
Replace the static 38-area list with real coordinates picked on a Google map, and take the area name (Baneshwor, Koteshwor...) from Google. **Distance is the main feature; the area name is secondary** and may be dropped or fall back to a coarser name (city) if Google returns nothing useful for Nepal.

## Blocker
Google Maps Platform will not issue a working key without a billing account with a card, even when usage stays inside the free tier. (The Google Books API used for ISBN needs no card; Maps Platform is different.)
- Unverified: whether Google accepts Nepali-issued cards. An international debit or virtual card may work. Check before starting.
- To make a surprise bill impossible: set a per-day quota cap on each API in Google Cloud and a billing budget alert at $1.

## Free allowance (verify on Google's pricing page before relying on it)
Per SKU per month: Essentials SKUs 10,000 free (Geocoding, Places Autocomplete requests, Place Details Essentials); Pro 5,000; Enterprise 1,000. Accounts eligible for India pricing get a higher free allowance. Source: https://developers.google.com/maps/billing-and-pricing/pricing-categories
Expected use: ~2-4 billable calls per user, only when they save their location. Browsing makes **no** Google calls.

## Design

### 1. Capturing the location (profile page only)
- "Pick location" button on the profile edit form. Loads the Google Maps JavaScript API **only when tapped** (low bandwidth, no cost for people who never open it).
- Two ways to set the point: search a place (Places Autocomplete, restricted to Nepal, with a session token so a search + selection bills as one session, min 3 chars, 400 ms debounce) or drag the pin. "Use my current location" button uses the browser's Geolocation API (free, no Google call) as a starting point.
- Save sends `lat`, `lng` to `PUT /api/users/:id`.

### 2. What we store (privacy)
- The exact point is a home location. The exact address stays hidden until an order is placed (existing ADR 0001), so the exact point must never be exposed or stored.
- **Round to 2 decimals (~1.1 km) on the server before storing.** Store only the rounded value: `users.pickup_lat`, `users.pickup_lng` (numeric(8,5)). Public listing payloads expose the rounded `seller_lat` / `seller_lng`, so the client keeps computing distance as it does today, with no per-request backend work and no auth changes on public endpoints.
- `users.pickup_area_name` (text, nullable): display label only.

### 3. Area name (secondary)
- Done on the backend once per save, using Google Geocoding (reverse) on the point, reading `neighborhood` / `sublocality_level_1` / `sublocality`, falling back to `locality`.
- Result stored as text in `pickup_area_name`. No re-geocoding of saved profiles. If the call fails or returns nothing: save the coordinates anyway, name stays null, cards then show distance only.
- No static list is a source of truth any more. Risk: Google's neighborhood data for Nepal may be sparse or inconsistent. Before committing, reverse-geocode ~20 known Kathmandu points and check what comes back.

### 4. Distance
- Same formula as now: haversine x 1.3, rounded km, "Nearby" / "<1 km" rule kept. Inputs become buyer lat/lng and seller lat/lng instead of area centres.
- Search `near` / `maxKm` / `sort=nearest`: change from area slugs to the buyer's `lat` / `lng`. Backend filters with a SQL haversine on `users.pickup_lat/lng` (a bounding-box prefilter keeps it index-friendly) and orders by the same expression. Sellers with no coordinates are excluded when `maxKm` is set and sort last for nearest, as today.

### 5. Required profile
"Complete" = phone + saved location (lat/lng) + address line 1. Replaces the `pickup_area` check in `isProfileComplete` (FE) and `assertProfileComplete` (BE).

## What gets removed
`src/constants/areas.js`, `GET /api/areas`, `src/utils/areaDistance.js` (replaced), `AreaSelect`, `useFetchAreas`, `findArea`, the `users.pickup_area` column (migration with `down`), area slug in seeds (seeds get real Kathmandu coordinates), and the area-slug params in education/search validators.

## Suggested slices (vertical)
1. Migration + `PUT /api/users/:id` accepts `lat`/`lng`, rounds and stores; `GET /me` returns them. Profile shows a plain lat/lng picker stub.
2. Google map picker in the profile form (search + drag pin + current location), saves the point.
3. Backend reverse geocode on save, stores `pickup_area_name` (failure-tolerant).
4. Cards, detail pages, cart, checkout show name + distance from coordinates.
5. Search `near` / `maxKm` / `sort=nearest` on coordinates (books, collections, education).
6. Required-profile rule switches to coordinates; remove `pickup_area`, areas endpoint and static list.

## Cost controls checklist
- Load the map script only on tap; Autocomplete session tokens; Nepal-only restriction; request only needed fields.
- Cache everything in our DB; never re-geocode.
- API key restricted to our domains and only the APIs used; per-day quotas set; $1 budget alert.
- Decision needed first: confirm a card Google accepts.

## Fallback if a card is never possible
Browser GPS + a draggable pin on a Leaflet / OpenStreetMap map (free, no account), with the name from Nominatim called from our backend (about 1 request/second limit, set a User-Agent, cache). Same stored fields and same slices; only slices 2 and 3 change. New dependency: Leaflet (log in decisions.md).
