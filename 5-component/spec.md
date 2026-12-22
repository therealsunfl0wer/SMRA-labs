# Rent-a-Gig Component Architecture Specification

## Scope

This specification describes the logical architecture of Rent-a-Gig, bringing together the domain model, use cases, and interaction rules established in Labs 1–4. It covers musician and band profiles, discovery, events, releases, signups, and notifications. It defines component responsibilities and dependencies, not a particular programming language, database engine, or deployment topology.

## Components

- **WebClient (UI):** Presents musician and band-member workflows: profile and band management, band search and profiles, event browsing and publishing, release management, signup and cancellation, and signup review. Collects input and displays results and errors.
- **API (Controllers):** Exposes client operations through controllers, including `SignupController`. Parses requests, identifies the acting user, delegates to application services, and maps outcomes to responses. It does not own business rules or persistence.
- **Application Services:** Coordinates use cases and enforces authorization, validation, and business rules. Profile, Band, Event, Release, Discovery, Signup, and Notification responsibilities may be organized as focused services. `SignupService` coordinates signup creation and cancellation, `NotificationService` handles email and site notification outcomes.
- **Data Access:** Repositories load and persist musicians, bands, events, signups, releases, genres, instruments, and notifications. `SignupRepository` provides atomic capacity-aware signup creation, database constraints also enforce unique musician–event signups and referential integrity.
- **Database:** Stores the authoritative domain records and relationships: Musician, Band, Event, Signup, Notification, Release, Genre, and Instrument. It enforces primary/foreign keys and uniqueness. Notification records retain their Band and Event context, a deleted Signup may leave `signup_id` null.
- **External Integration Adapters:** Encapsulate calls to Email Service for notification delivery and Streaming Platform for release-link accessibility checks. Services use adapters rather than coupling business logic to external protocols.

## Dependencies and interactions

The primary request path is WebClient -> API -> Application Services -> Data Access -> Database. Responses return through the same layers. Services may call an external integration adapter where required, the adapter communicates with the external system and returns an outcome to its caller. The UI does not access repositories or the database directly, and external systems do not access internal persistence.

Band members use the services to manage profiles, events, and releases, the API/service boundary verifies band membership for band-level operations. Musicians use discovery services to search and filter bands by genre or instruments, and view band and event details. Release creation validates the URL and checks accessibility through the Streaming Platform adapter before persistence.

Signup creation validates the musician and published event, rejects an existing musician–event signup, and delegates capacity-aware creation to the repository as one atomic operation. Only a successful creation triggers notifications to the event's owning Band. NotificationService records one site notification and one email notification, email outcomes are recorded as "sent" or "failed", and an email failure does not roll back a successful signup. Cancellation is a separate use case: it verifies ownership, records the notification outcomes, and deletes the signup only when email delivery succeeds. On email failure, the signup remains active and the failure is recorded. No automatic email retry is specified.

## Architectural constraints

- Validate inputs and return specific validation or conflict errors, protect persistence with relational integrity and uniqueness constraints.
- Concurrent signups must not exceed event capacity or create duplicate signups.
- Keep component boundaries logical and technology-neutral. The environment is hypothetical. Authentication details, API protocol and endpoint design, database product, deployment topology, and asynchronous delivery strategy are not specified by the prior labs.
