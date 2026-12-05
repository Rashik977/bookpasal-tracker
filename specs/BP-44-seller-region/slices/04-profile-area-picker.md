# Slice 04: Set My area in the profile (area derives city)

## Goal / behaviour
B2, B3, B4, B17. The user picks their area in the profile edit form (grouped select), the backend validates it and derives city/district, and the profile shows "Area: Jawalakhel, Lalitpur".

## Files
### bookpasal_backend
- MODIFY `src/validators/userValidator.js` `updateProfile`: `pickup_area: Joi.string().valid(...AREA_SLUGS)` with a friendly message.
- MODIFY `src/services/userService.js` `updateUserProfile`: when `pickup_area` is present, set `default_city = getArea(slug).city` and `default_district = "Bagmati"` (overriding the input).
- NEW `tests/integration/profileArea.test.js`

### bookpasal_frontend
- NEW `components/common/AreaSelect.tsx`: native `<select>` with `<optgroup label={city}>` from `useFetchAreas()`, compatible with react-hook-form `register` (forwardRef) and reusing `components/ui/select.tsx` styles.
- MODIFY `app/profile/constants/profile.constants.ts`: add `PICKUP_AREA: "pickup_area"`.
- MODIFY `app/profile/_components/ProfileEditForm.tsx`: replace the City and District selects with `AreaSelect` (label "Your area", helper text "Buyers see only this area, never your full address"). Remove `default_city`/`default_district` from the payload and send `pickup_area`.
- MODIFY `server/services/user.helpers.ts` (partial-update builder) and `types/users.ts` `UpdateProfileRequest` for `pickup_area`.
- MODIFY `app/profile/page.tsx`: the InfoRow "City" becomes "Area" → `"Jawalakhel, Lalitpur"`.
- NEW `tests/components/AreaSelect.test.tsx`, `tests/components/ProfileEditForm.test.tsx`

## First failing test
`bookpasal_backend/tests/integration/profileArea.test.js`, test `PUT /api/users/:id with pickup_area saves it and derives default_city`: raj token, `PUT /api/users/<raj id>` with `{ pickup_area: "jawalakhel" }` → 200, then `GET /api/users/me` → `pickup_area "jawalakhel"`, `default_city "Lalitpur"`, `default_district "Bagmati"`. Restore raj to `patan` in afterAll.

## Further behaviours
1. Unknown slug → 400, DB unchanged.
2. `{ pickup_area: "thimi", default_city: "Kathmandu" }` → city "Bhaktapur".
3. FE: `AreaSelect` renders 3 optgroups (Kathmandu, Lalitpur, Bhaktapur) with the mocked areas.
4. FE: `ProfileEditForm` submits `pickup_area` and no longer renders a City select.

## Commands
Backend (in `bookpasal_backend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · format `npm run format:check`
Frontend (in `bookpasal_frontend`): slice test `npx vitest run <file>` · full `npm test` · lint `npm run lint` · typecheck `npx tsc --noEmit` · build `npm run build`
(Untouched repo in a slice: skip its commands.) Pre-existing lint failures = baseline, log in progress.md, do not fix.

## Browser check (480×1050, login as raj)
1. `/profile` → Edit, then the Area select is grouped by city and fits the width.
2. Choose Koteshwor and save. The profile shows "Area: Koteshwor, Kathmandu".
3. Screenshots: `evidence/slice-04-profile-area-select.png`, `evidence/slice-04-profile-area-saved.png`. Set raj back to Patan.

## Done
Gates green. Area and city can't contradict each other.

## Risks
The checkout prefill reads `default_city` (`ALLOWED_CITIES`), and the derived city is always one of those, so it stays compatible.
