# StoneWorx — client approval preview

Two public screens (Home and Book Now) and a separate owner dashboard. Mobile-first, dependency-free HTML/CSS/JavaScript; no install or build required. No real contact information or client photos are in this public branch.

## Open the demo
1. Download `index.html` from GitHub (open the file, use Download raw file).
2. Open it in a desktop/mobile browser or serve the stoneworx directory via a static host.
3. To test locally with Python: from this directory run `python -m http.server 8080`, then open `http://localhost:8080`.
4. To publish a shareable HTTPS preview without touching the existing main site, create a NEW Cloudflare Pages project, connect ServiceTemplate, choose branch stoneworx-preview, leave build command empty and set output directory to stoneworx. Alternatively upload this directory through Pages Direct Upload. No hosting project has been created by this commit.

## Click-through review
- Home: services, gallery, service-specific estimate links and sticky Book Now.
- Booking: click Use sample details, submit, then visit Admin preview in the footer.
- Dashboard: confirm or decline the request; email and calendar buttons show sample drafts only.
- Photo gallery: choose a test JPG/PNG/WebP under 2 MB, add a caption, return to Home to see it, then edit/remove it.
- Settings: reset the sample data. Demo changes are per browser/device, saved in localStorage, not synchronized between visitors. Demo admin is intentionally open; never collect real personal details in preview. Photos uploaded in demo are local only. If using a local file, localStorage support varies by browser; prefer localhost or an HTTPS static host.

## Supabase connection after approval
Both available projects were inactive when checked; no existing project was altered and no new billable service was created.
1. Create a dedicated StoneWorx Supabase project (confirm organization/free-tier capacity).
2. Review and execute schema.sql using SQL Editor. Create a dedicated owner user via Auth; disable public signup if not needed and set stoneworx_admin in server-controlled app_metadata using the commented SQL. Sign in again after setting the claim.
3. Set the Supabase URL and **publishable key** in CONFIG in index.html. Never expose a service-role key. Set the owner contact info and verified Google profile URL. Leave live:false until the prelaunch steps below pass.
4. For controlled test use only, enable live:true after connecting the schema. Test public gallery read and booking insert, anonymous and unrelated-user booking read/update denial, owner login/read/update, storage upload/delete, duplicate time conflict and expired session behavior. No SQL or connected-backend tests have run yet. Use a separate test project, not real customer records.
5. Before production, implement a server-side CAPTCHA/rate-limited booking endpoint, remove public booking-table INSERT grants and adjust the frontend to call the endpoint. Add privacy notice, retention and deletion process, monitoring, backups, and test actual browser/mobile layouts. Replace image placeholders and obtain owner approval for business details.
6. Configure owner email notifications and customer confirmations using a server-side provider (e.g. Resend with a verified sender domain). Add Google Calendar OAuth or a dedicated shared calendar using a backend integration; check availability and handle idempotency and failures before auto-creating appointments. Store API secrets only on the server. Currently live email and calendar buttons merely open manual drafts; there is no automatic sending, calendar sync, or external availability check.
7. Publish approved site on the owner's domain and generate a QR pointing to /#book (or add a real /book route and redirect). Transfer the database and hosting to owner-controlled accounts. Remove the preview banner only once approved.

## Limitations
This is a functional browser-local prototype, not a deployed production site. No payment collection, external email sends, external calendar writes, analytics, or confirmed third-party accounts. The owner login is enabled only in live mode. The code is self-contained to make the $300 project easy to maintain; the two public screens use hash navigation. Static placeholders are original graphics, not actual project photos.
