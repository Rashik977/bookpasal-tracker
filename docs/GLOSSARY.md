# BookPasal Domain Glossary

## Core Entities & Concepts

- **Book**: Item listed for sale on BookPasal (academic, curriculum, textbook, novel, etc.). Can be New or Used.
- **Listing**: The seller's offer of a book including condition, edition, photos, price in NPR, and location.
- **Order Group**: Grouping of order items purchased together by a buyer.
- **Buyer**: User purchasing books on BookPasal.
- **Seller**: User listing books for sale on BookPasal.
- **NPR**: Nepalese Rupee (Rs / NPR), the sole transaction currency.
- **Mobile-first PWA**: Progressive Web App optimized for mobile viewports, touch targets, and low-bandwidth connections.


## Location (BP-44)

- **Area** (aka *pickup area*): one named locality from BookPasal's fixed list of Kathmandu Valley areas (e.g. Baneshwor, Jawalakhel, Suryabinayak). Identified by a stable slug (`baneshwor`). Each area belongs to a city (Kathmandu, Lalitpur, Bhaktapur) and has one approximate lat/lng. The full list lives in the backend constant `src/constants/areas.js` and is served by `GET /api/areas`.
- **My area**: the area stored on a user (`users.pickup_area`). For a seller it is where their listings are picked up; for a buyer it is the point distances are measured from. Required for every logged-in user. Guests may pick one, which is stored only on the device (localStorage).
- **Seller area**: the seller's *My area* as shown on a listing. It is never copied onto books or collections: it is read live through the seller join, so a seller who moves updates all their listings at once.
- **Approx. distance**: straight-line (haversine) km between two areas' coordinates × road factor 1.3, rounded to whole km. Shown as "N km", "<1 km", or "Nearby" (same area). It's an estimate, not a route.
- **Required profile**: the minimum a logged-in user must have: phone + My area. Listing additionally needs a street address (address line 1), which is revealed to the buyer only after a self-pickup order.
