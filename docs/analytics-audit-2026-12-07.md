# Website analytics audit — December 7, 2026

## Scope and result

Reviewed the deployed consent/GA4 source, App Store links, homepage interactions, contact page, deployment verification, and live GA Admin settings. The implementation provides a working baseline for consented website visits and App Store click intent. It does not yet measure a complete campaign-to-install-to-paid funnel.

The request mentioned Xano. No Xano integration was found in the website source reviewed. This audit concerns the existing GA4/Firebase setup; a separate Xano backend was not audited. No production code or GA settings were changed during this audit.

## What is working

- GA4 web stream G-9222LT5YNR is deployed across the shared site layout.
- Prior live verification confirmed an accepted page view and app_store_clicked in GA Realtime. The latter appeared as a key event.
- Accept, Reject, saved rejection, footer reopening and tag removal on revocation were verified in the production browser. The production build and six focused checks passed.
- Localhost and preview hosts do not load GA. Ads-related consent and Google signals remain disabled.
- App Store click events are distinct from confirmed downloads and purchases.

The available Realtime data contains our release test traffic. It is too early and too small a sample to infer which marketing channel performs best.

## Prioritized findings

### 1. Campaign-to-install attribution is missing — high priority

The common App Store URL in site/src/config/site-manifest.ts is an ordinary listing link without Apple provider/campaign parameters. The download event counts a website click, but there is no install receipt or native GA SDK integration. The iOS product event implementation currently writes to Firestore.

Recommendation: generate an official campaign link in App Store Connect to obtain the provider token, then use a documented mapping from website campaigns to Apple campaign tokens. Measure installs and subscriptions in Apple's reports, with native app milestones as a separate implementation phase. Match aggregate campaign totals rather than assuming every website visitor can be joined to a particular download.

Apple documents campaign-linked downloads, sales and subscriptions, with reporting thresholds. Campaigns require first-time downloads from at least five individual users to appear; individual metrics also have a five-count threshold in the selected date range. Low-volume campaigns can therefore remain hidden. Source: https://developer.apple.com/help/app-store-connect-analytics/acquisition/campaign-links

### 2. No standard campaign labeling or paid-cost integration — high priority

GA can read normal referrers and UTMs, but no campaign taxonomy or campaign-link register is present in the implementation reviewed. Live GA Admin shows zero completed Google Ads links.

Recommendation: use utm_source, utm_medium, utm_campaign and utm_content consistently on external campaigns. Use a stable campaign ID where available. Keep lowercase naming consistent and distinguish paid social, organic social and email. Do not add UTMs to internal navigation links.

Example external ad destination:

https://bolusanesthesia.com/?utm_source=instagram&utm_medium=paid_social&utm_campaign=paperless_records&utm_content=ipad_demo_01

GA automatically supports campaign parameters; their absence in custom event payloads is not itself a bug. Test a campaign visit through acceptance, Pricing navigation and App Store click. Also test visitors who accept only after navigating to another page: the current code starts GA at acceptance and has no consent-aware mechanism to preserve the original landing campaign across earlier page loads.

Connect the actual Google Ads account when used, verify auto-tagging and choose conversion imports deliberately. Add spend from other ad channels through a supported connector or controlled import. Website analytics acceptance currently does not authorize remarketing: ad_storage, ad_user_data and ad_personalization remain denied.

Google campaign tagging reference: https://support.google.com/analytics/answer/10917952

### 3. Download clicks lack button context — high priority

site/src/components/site/AnalyticsConsent.astro sends app_store_clicked with only app_platform and transport configuration. GA supplies page context, but there is no explicit CTA placement or stable button ID. Header, mobile header and bottom download section use the same listing URL.

Recommendation: add controlled cta_location values such as desktop_header, mobile_header, home_download and comparison_page. Register this as an event-scoped custom dimension. Live GA Admin currently has no custom dimensions. Keep one app_store_clicked event per interaction and use it consistently; do not sum the automatic outbound click event and custom event as two conversions.

Keep the event count for total clicks, and use sessions containing the event divided by eligible website sessions for the download-interest rate. The existing key event is counted once per session, which helps avoid treating repeat taps as multiple converted sessions.

### 4. Important product interactions are not instrumented — medium priority

Homepage workflow clips use native HTML video elements. Workflow selections, FAQ expansion and record preview interactions do not emit dedicated analytics events in the source reviewed. The current generic scroll event is not a section-by-section funnel.

GA's automatic video measurement covers supported YouTube embeds, not these native clips. Automatic scroll measurement fires at approximately 90% page depth. Source: https://support.google.com/analytics/answer/9216061

Recommended events:

| Event | Controlled parameters | Decision supported |
| --- | --- | --- |
| app_store_clicked | cta_location, app_platform | Which download prompt works? |
| section_viewed | section_id | Which sections do visitors actually reach? |
| workflow_selected | phase_id, interaction_type | Which workflow draws interest? |
| demo_selected | clip_id, phase_id | Which demonstration prompts intentional interaction? |
| faq_opened | faq_id | Which objections need clearer answers? |
| record_previewed | preview_page | Do people inspect the example output? |
| contact_clicked | contact_method, cta_location | Which sources produce contact interest? |

Deduplicate section views per page visit and separate autoplay/scroll-driven media from intentional selections. Internal Pricing navigation can already be analyzed with page paths; a new event is needed only for a more specific CTA question. Register only parameters that need report breakdowns.

### 5. Contact conversion path needs repair — medium priority

The contact email in site/src/pages/contact.astro is a styled span rather than a mailto link. That page sets showFooter=false, so a visitor with a saved consent choice cannot reopen Privacy choices there without navigating to another page.

Recommendation: make the email actionable, measure only the contact action, and provide an accessible privacy-choice control on this page. An email-link click measures intent; it does not establish that an email was sent or a lead was qualified.

### 6. Reporting quality needs configuration — medium priority

Observed in live GA Admin:

- Internal Traffic filter: Exclude, but current state Testing. It does not yet actively exclude internal visits. Define and validate internal-traffic rules before activating the filter.
- Event data retention: 2 months. User data retention: 14 months. Review whether 14 months of event data is appropriate for longer campaign/funnel explorations. This setting does not control most standard aggregate reports.
- No custom dimensions.
- No Google Ads links.

The full code test suite also has 17 pre-existing failures, confirmed against unchanged main before release. These did not originate in the analytics change, but they reduce confidence in broad regression checks and should be maintained separately.

### 7. Consent coverage affects interpretation — medium priority

The tag loads only after acceptance, so GA does not count non-consenting visits or earlier actions. Ad blockers can also reduce coverage. All GA funnel and click-rate metrics should be labeled as measured/consented traffic; they are not a complete census of website visitors.

The code has no storage-event listener, so consent changes are not synchronized immediately across already-open tabs. Add cross-tab revocation handling and verify it before expanding tracking. Cookie expiration was checked in isolated tests; the live browser's network diagnostics and cookie inspection were unavailable during release verification.

Native iOS GA collection remains a separate task, requiring SDK integration, reviewed non-clinical event fields, privacy settings, an app rebuild and device verification. Do not forward existing Firestore event payloads to GA wholesale.

## Proposed reporting design

Start with GA acquisition reports and a funnel exploration. For a cleaner daily overview, use a private dashboard connected to GA4, with ad spend and Apple campaign metrics added as separately sourced datasets. Google's reporting connector supports GA4: https://docs.cloud.google.com/data-studio/connect-to-google-analytics

Recommended overview:

1. Measured visitors, sessions, engaged sessions, App Store click sessions and download-interest rate.
2. Campaign table: source/medium, campaign, creative, landing page, device, sessions, click sessions, click rate, spend and cost per click session.
3. Landing-page and CTA placement comparison.
4. Aggregate campaign outcomes from Apple: downloads, subscriptions and proceeds, with threshold/coverage notes.
5. Website funnel and separate app milestones. Do not display an unverified person-by-person web-to-install join.

Keep website click costs, attributed download costs and paid-customer acquisition costs distinct. A low cost per App Store click does not guarantee an effective acquisition campaign.

## Meaning of “who is viewing”

Useful website reporting includes pseudonymous new/returning visitors, broad geography, device/browser, traffic source and consented paths. It does not reveal the names, email addresses, clinical roles or employers of anonymous visitors. Use voluntarily supplied information in the appropriate CRM for known leads. Google prohibits sending personally identifiable information such as email addresses in GA event fields, URLs or campaign labels: https://support.google.com/analytics/answer/6366371

## Recommended implementation order

1. Add CTA placement, fix contact/privacy controls, and add a minimal set of intentional engagement events.
2. Establish campaign naming and run an end-to-end attribution test for each real advertising source, including delayed consent.
3. Create the acquisition dashboard and validate internal-traffic filtering.
4. Add official Apple campaign links and compare campaign cohorts with website click intent.
5. Integrate non-clinical iOS milestones and ad-platform conversion reporting where appropriate, then optimize spend against verified downstream outcomes.
