# Google Analytics setup

## Website

- Property: `bolus-a2f6e` (`529466256`), Default Account for Firebase.
- Stream: Bolus Website (`16488365617`), `https://bolusanesthesia.com`.
- Measurement ID: `G-9222LT5YNR`.
- Integration: `site/src/components/site/AnalyticsConsent.astro`, rendered by the shared layout.
- Analytics loads only on the production apex/www domains after acceptance. No requests are sent on localhost or preview hosts, even when accepted.
- Choice is stored under `bolus-analytics-consent`. The footer reopens the control. Revocation denies analytics consent, disables the tag, expires GA cookies, and reloads the page.
- Ad storage, ad user data, personalization, and Google signals remain disabled.

## Measurement

- The tag sends a page view when initialized on each accepted page load.
- Enhanced measurement is enabled. Automatic site-search and form-interaction measurement are disabled in GA. Page views, scrolls, outbound clicks, video engagement, and file downloads remain enabled.
- `app_store_clicked` fires when an accepting visitor clicks a link to the Bolus App Store listing. It sends `app_platform: ios`, with no contact fields, account identifiers, or clinical data added by the custom event.
- In GA Admin, `app_store_clicked` is a key event, counted once per session with no default monetary value. It indicates download interest, not a verified install or purchase.
- Standard GA page metadata and automatic enhanced-measurement parameters still apply. Keep private data out of URLs and linked file names.

## Production release

Released on December 7, 2026 with user approval.

- Website commit: `3f68e76216889186f9f69c7a13877c33dc21037c`, pushed to GitHub main.
- Cloudflare Worker: `bolus-website`, account `432fbdab6bcf69787769f966d0393f33`.
- Deployed version: `dfdde634-6f87-4e9f-a534-d1236f01434c`.
- Production build completed successfully.
- Live browser: zero Google tags before consent and after saved rejection; footer reopens the card; Accept loads exactly one tag; revoking acceptance removes the tag after reload.
- GA Realtime showed the accepted test visit, `page_view`, `app_store_clicked`, and one `app_store_clicked` key event.
- HTTP smoke checks passed for `/`, `/about/`, `/pricing/`, and `/legal/privacy-policy/`: HTTP 200, consent and footer present, no unconditional Google tag script.
- The full suite had 96 passes and 17 failures. Running unchanged main produced the same 17 failures (91 passes before adding the five analytics tests); these are existing copy, styling, metadata and runtime configuration test mismatches.
- Browser network diagnostics and direct cookie inspection were unavailable in this live browser session. Cookie expiration was checked in the isolated consent tests; live revocation was verified by reload and absence of the Google tag. The phone layout was visually checked in the earlier local preview; the live browser viewport override did not take effect, so a new live phone screenshot was not verified.

## Release verification checklist

1. Review the release commit on branch `codex/analytics-consent` or GitHub main.
2. Release the consent component, layout and footer together. Do not add the older independent tag snippet alongside this integration.
3. On production, start a fresh browser session: before making a choice and after Reject, confirm no GA script or collection request is sent.
4. Accept, verify a single Google tag loads, visit another page, and confirm page views in GA Realtime. Click an App Store link and confirm `app_store_clicked` arrives.
5. Reopen Privacy choices, Reject, and confirm GA cookies are cleared and collection stops after reload.
6. Repeat the consent flow at a phone viewport. Ad blockers and browser privacy tools may prevent measurement even after acceptance.

## Validation performed

`npm test -- tests/components/analytics-consent.test.ts tests/components/home-footer.test.ts`

Six checks passed across the consent runtime and existing footer integration. They cover default/rejected consent, saved choices, one tag per page, App Store events, localhost/preview exclusion, revocation, footer reopening, and unavailable browser storage. These checks use an isolated browser model and do not transmit events to Google. Live receipt was separately confirmed in GA Realtime after deployment.

## iOS status

The existing Bolus iOS stream (`14289650566`, `com.pressorsystems.bolus`) reports no data received in the past 48 hours. The app's `utils/analytics.ts` currently writes product events into Firestore. Its package dependencies do not include a native Firebase Analytics SDK. The website integration does not enable native app analytics; that requires a separate native SDK integration, a reviewed event allowlist and privacy settings, a rebuilt iOS binary, and device/GA verification. Do not forward existing clinical usage event payloads wholesale to GA.
