# Leasora app skeleton plan

## Build order

1. Preserve the working customer registration, sign-in, token storage, and profile request.
2. Add app entry and role-aware navigation with simple placeholder screens.
3. Build customer and finance officer screen flows with basic usable forms and lists.
4. Connect flows to backend endpoints as those endpoints become available.
5. Verify the skeleton on the Android emulator before visual polish.
6. Apply the agreed premium glass-inspired visual system after the flows are stable.

## Customer navigation

- Home: shortcuts, saved items, recent requests, and application status summary.
- Vehicles: browse, search, filters, vehicle details, and save vehicle.
- Finance requests: create and manage private structured requests; view officer offers.
- Applications: application list, status, and document checklist.
- Inbox: conversations linked to an offer or application; text and voice messages planned with end-to-end encryption.
- Profile: customer details, profile photo, preferences, and sign out.

## Finance officer navigation

- Home: request and application summary, pending actions, and shortcuts.
- Requests: eligible customer finance requests and request details.
- Offers: create and manage offers with a clear repayment breakdown.
- Applications: review assigned applications and checklist status.
- Inbox: customer conversations with text and voice messaging planned with end-to-end encryption.
- Profile: photo, company, service areas, contact details, verification, reviews, and earned badges.

## Shared screens and services

- Splash screen with Leasora logo and session routing.
- Sign in and registration.
- Vehicle details, offer details, and offer comparison.
- Notifications and saved searches.
- Report/block and support entry points.
- English and Sinhala language preference; accessibility support.
- Reusable haptic feedback for meaningful confirmations and actions.

## Decisions to make during implementation

- Exact officer onboarding and verification requirements.
- Which finance request fields officers may see and how requests are matched.
- Review eligibility, moderation, and objective badge criteria.
- End-to-end encryption protocol, multi-device support, and recovery before chat launches.
- Backend API contracts for vehicles, finance requests, offers, applications, reviews, and messaging.

The current authentication implementation and local changes must be preserved while adding the skeleton.
