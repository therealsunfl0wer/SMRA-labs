# Lab 5 Component Diagram Audit

## Scope and source priority

The current Lab 5 specification, [spec.md](spec.md), is the authority for this architecture view. The diagram models the logical Rent-a-Gig system only; it does not select a language, API protocol, database product, deployment topology, or asynchronous delivery strategy. Labs 1–4 are used as traceability evidence without modifying their files.

The source diagram is [component-diagram.puml](component-diagram.puml), and its PlantUML render is [render/component-diagram.png](render/component-diagram.png). The diagram uses one notation only: PlantUML component syntax.

## Component traceability

| Component | Responsibility in the diagram | Traceability |
| --- | --- | --- |
| WebClient (UI) | Presents musician and band-member workflows and displays results/errors. | Lab 5 [spec](spec.md); Lab 3 [sequence specification](../3-sequence/spec.md) names WebClient in all active interactions; Lab 4 [activity specification](../4-activity-state/spec.md) assigns request forwarding and result presentation to WebClient. |
| API (Controllers) | Receives client operations, identifies the acting user, delegates, and maps outcomes. | Lab 5 [spec](spec.md); Lab 3 [sequence specification](../3-sequence/spec.md) and [signup diagrams](../3-sequence/diagrams/) name SignupController; Lab 2 [use cases](../2-use-case/use-cases.md) requires band membership verification for band-level operations. |
| Application Services | Coordinates Profile, Band, Event, Release, Discovery, Signup, and Notification responsibilities; owns validation, authorization, and business rules. | The responsibilities and boundary are stated in Lab 5 [spec](spec.md). Lab 2 [use cases](../2-use-case/use-cases.md) defines those user/system operations; Lab 3 [signup specification](../3-sequence/spec.md) and Lab 4 [activity model](../4-activity-state/activity-sign-up-for-event.puml) trace Signup and Notification behavior. |
| Data Access | Loads/persists the domain records through repositories. | Lab 5 [spec](spec.md) explicitly lists the repositories and records. Lab 3 [sequence specification](../3-sequence/spec.md) and [sequence diagrams](../3-sequence/diagrams/) show the repository interactions for signup, duplicate/capacity outcomes, and notifications. |
| Database | Holds authoritative domain records and enforces relational integrity and the specified uniqueness rules. | Lab 5 [spec](spec.md); Lab 1 [ER specification](../1-entity-relationship/spec.md) and [ER diagram](../1-entity-relationship/erDiagram.mmd); Lab 2 [requirements](../2-use-case/requirements.md) defines key and relationship constraints; Lab 3 [ER iteration](../3-sequence/iterations/erDiagram.mmd) adds the Signup uniqueness and Notification-context rules used by its flows. |
| Email Integration Adapter | Isolates Application Services from the external email delivery interface. | The adapter boundary is explicit in Lab 5 [spec](spec.md). Email Service is an external system in Lab 2 [use cases](../2-use-case/use-cases.md); Lab 3 [sequence diagrams](../3-sequence/diagrams/) and Lab 4 [email-failure iteration](../4-activity-state/iterations/scenario-01-signup-email-failure.mmd) show `sendEmail(...)` and delivery outcomes. |
| Streaming Platform Adapter | Isolates release-link accessibility checks from the external platform. | The adapter boundary is explicit in Lab 5 [spec](spec.md). Lab 2 [UC-SYS-002](../2-use-case/use-cases.md) defines URL accessibility checking via Streaming Platform; Lab 2 [UC-BM-008](../2-use-case/use-cases.md) supplies the release workflow. |
| Email Service (external) | Delivers the email channel. | Lab 2 [external systems and UC-SYS-003](../2-use-case/use-cases.md), Lab 3 [signup sequence specification](../3-sequence/spec.md), and Lab 4 [email-failure requirements delta](../4-activity-state/iterations/requirements-update.md). |
| Streaming Platform (external) | Checks release-link accessibility. | Lab 2 [external systems and UC-SYS-002](../2-use-case/use-cases.md); Lab 5 [spec](spec.md). |

No separate authentication provider, queue, retry worker, or additional external system is modeled: these are not specified by Labs 1–5.

## Provided and required interface review

Interface names below are logical contracts used to make the specified component dependencies explicit. The interfaces are not claims about concrete API protocols or external vendor operations.

| Interface | Provided by | Required by | Traceability |
| --- | --- | --- | --- |
| `IClientAPI` | API | WebClient | Client/API interaction and controller responsibilities in Lab 5 [spec](spec.md); WebClient-to-SignupController request in Lab 3 [sequence specification](../3-sequence/spec.md). |
| `IApplicationUseCases` | Application Services | API | Controller delegation in Lab 5 [spec](spec.md); SignupController-to-SignupService interaction in Lab 3 [sequence specification](../3-sequence/spec.md). |
| `IRepositoryAccess` | Data Access | Application Services | Service/repository split in Lab 5 [spec](spec.md); repository requests from SignupService and NotificationService in Lab 3 [sequence diagrams](../3-sequence/diagrams/). |
| `IDomainPersistence` | Database | Data Access | Database and repository responsibilities in Lab 5 [spec](spec.md); persisted entities/relationships in Lab 1 [ER specification](../1-entity-relationship/spec.md) and Lab 3 [ER iteration](../3-sequence/iterations/erDiagram.mmd). |
| `IEmailDelivery` | Email Integration Adapter | Application Services | Service-to-adapter separation in Lab 5 [spec](spec.md); `sendEmail(...)` and notification recording in Lab 3 [sequence specification](../3-sequence/spec.md) and Lab 4 [activity specification](../4-activity-state/spec.md). |
| `IEmailProvider` | Email Service | Email Integration Adapter | Email Service delivery behavior in Lab 2 [UC-SYS-003](../2-use-case/use-cases.md), Lab 3 [sequence specification](../3-sequence/spec.md), and Lab 4 [failure-policy iteration](../4-activity-state/iterations/requirements-update.md). |
| `IReleaseLinkCheck` | Streaming Platform Adapter | Application Services | Release validation responsibility in Lab 5 [spec](spec.md) and Lab 2 [UC-SYS-002](../2-use-case/use-cases.md). |
| `IStreamingPlatform` | Streaming Platform | Streaming Platform Adapter | Lab 2 [UC-SYS-002](../2-use-case/use-cases.md) explicitly checks accessibility via Streaming Platform; the adapter separation is required by Lab 5 [spec](spec.md). |

Each provided interface has a corresponding required interface. The UI requires only the client API; it has no direct dependency on repositories, persistence, or external systems.

## Dependency direction and traceability

Each arrow points from the requiring component to the providing component and is labeled with the interface used. The component boxes list their provided and required interfaces explicitly. Accordingly, the request and integration paths are:

| Dependency | Direction | Traceability |
| --- | --- | --- |
| WebClient → `IClientAPI` → API | UI requires; API provides | Lab 5 [primary request path](spec.md); Lab 3 [sequence specification](../3-sequence/spec.md). |
| API → `IApplicationUseCases` → Application Services | API requires; services provide | Lab 5 [primary request path](spec.md); Lab 3 [SignupController/SignupService interactions](../3-sequence/spec.md). |
| Application Services → `IRepositoryAccess` → Data Access | Services require; Data Access provides | Lab 5 [primary request path](spec.md); Lab 3 [repository interactions](../3-sequence/diagrams/). |
| Data Access → `IDomainPersistence` → Database | Data Access requires; Database provides | Lab 5 [primary request path](spec.md); Lab 1 [ER model](../1-entity-relationship/erDiagram.mmd), Lab 2 [integrity requirements](../2-use-case/requirements.md), and Lab 3 [ER iteration](../3-sequence/iterations/erDiagram.mmd). |
| Application Services → `IEmailDelivery` → Email Integration Adapter | Services require; adapter provides | Lab 5 [adapter constraint](spec.md); Lab 3 [notification interactions](../3-sequence/spec.md); Lab 4 [email outcomes](../4-activity-state/spec.md). |
| Email Integration Adapter → `IEmailProvider` → Email Service | Adapter requires; external service provides | Lab 2 [UC-SYS-003](../2-use-case/use-cases.md); Lab 3 [Email Service interaction](../3-sequence/spec.md); Lab 4 [failure handling](../4-activity-state/iterations/requirements-update.md). |
| Application Services → `IReleaseLinkCheck` → Streaming Platform Adapter | Services require; adapter provides | Lab 5 [adapter constraint](spec.md); Lab 2 [UC-SYS-002 and UC-BM-008](../2-use-case/use-cases.md). |
| Streaming Platform Adapter → `IStreamingPlatform` → Streaming Platform | Adapter requires; external platform provides | Lab 2 [UC-SYS-002](../2-use-case/use-cases.md); Lab 5 [adapter constraint](spec.md). |

## System-boundary review

- The single enclosing `Rent-a-Gig System` boundary contains WebClient, API, Application Services, Data Access, Database, and both integration adapters.
- Email Service and Streaming Platform are outside the boundary, matching their classification as external systems in Lab 2 and Lab 5.
- The boundary is explicitly logical, not a deployment or network boundary.
- External systems do not access Data Access or Database. WebClient does not bypass API, services, or repositories.
- No extra components or protocols are inferred from the diagram.

## Consistency with Labs 1–4

- **Lab 1 — domain/data model:** Data Access and Database persist the specified domain records. Lab 5 introduces no additional domain entities. The Lab 3 focused Notification iteration is used for the signup/cancellation notification context; the original Lab 1 files remain unchanged.
- **Lab 2 — use cases and requirements:** Application Services cover the profile, band, event, release, discovery, signup, notification, input validation, and membership responsibilities. Email and Streaming Platform are included only because Lab 2 names them. Signup creation, duplicate prevention, capacity, and recorded notifications remain within the stated behavior.
- **Lab 3 — interaction:** WebClient, SignupController, SignupService, repositories, NotificationService, and Email Service interactions map to the diagram's components and interfaces. Atomic capacity-aware signup creation and Notification persistence remain service/repository responsibilities; the component diagram does not restate their sequence logic.
- **Lab 4 — process:** The service, UI/API layers, and Email Service preserve the activity model's component responsibilities. The diagram adds no scheduler, retry worker, queue, timeout technology, or separate delivery component. Lab 4's no-retry behavior remains explicitly marked as an assumption in its source iteration; Lab 5 does not decide a delivery technology.

## Assumptions for review

1. **ASSUMPTION — logical interface names:** The interface names in the diagram are abstract component contracts added to satisfy the Lab 5 requirement to show provided and required interfaces. The source artifacts define interactions and responsibilities, but not formal interface declarations, protocols, endpoints, or signatures.
2. **ASSUMPTION — service grouping:** Profile, Band, Event, Release, Discovery, Signup, and Notification responsibilities are grouped in one Application Services component to avoid imposing a service decomposition. Lab 5 permits focused services but does not require separate deployable or independently bounded services.
3. **ASSUMPTION — generic persistence contract:** `IDomainPersistence` represents the technology-neutral Data Access-to-Database dependency. It does not imply a database engine, query language, transaction/isolation level, or deployment arrangement.

## Top three actual cross-lab discrepancies

1. **Signup email delivery is unconditional in the original use case but may fail in Lab 4.** Lab 2 UC-MUS-001 states the Band has received email and site Notifications as a postcondition ([use-cases.md](../2-use-case/use-cases.md)). Lab 4's focused iteration instead records an email `failed` outcome, retains the Signup, and does not guarantee receipt ([use-cases-update.md](../4-activity-state/iterations/use-cases-update.md), [requirements-update.md](../4-activity-state/iterations/requirements-update.md)). The later iteration scopes the changed outcome to email failure; the Lab 2 source remains intact.
2. **The Notification model is expanded for cancellation history.** Lab 1 defines Notification with a non-null `signup_id` and only `channel`/`status` besides its identifier ([spec.md](../1-entity-relationship/spec.md), [erDiagram.mmd](../1-entity-relationship/erDiagram.mmd)). Lab 3's iteration makes `signup_id` nullable and adds required `band_id` and `event_id` so notification history can survive Signup deletion ([er-spec-update.md](../3-sequence/iterations/er-spec-update.md), [erDiagram.mmd](../3-sequence/iterations/erDiagram.mmd)). The change is explicitly a focused iteration; Lab 1 is not rewritten.
3. **Published Event status is used but absent from the original ER specification.** Lab 2 requires newly created Events to have status `published` ([requirements.md](../2-use-case/requirements.md)); Lab 3 preconditions and lookups use a published Event ([spec.md](../3-sequence/spec.md)), and its iterated ER diagram adds `Event.status` ([erDiagram.mmd](../3-sequence/iterations/erDiagram.mmd)). The original Lab 1 Event definition has no `status` attribute ([spec.md](../1-entity-relationship/spec.md)), while the Lab 3 prose ER update documents Notification changes only ([er-spec-update.md](../3-sequence/iterations/er-spec-update.md)). This is a source-model gap, not an architectural decision made by Lab 5.

These are documented discrepancies between source artifacts; the component diagram does not resolve or expand them. No further discrepancy is asserted.

## Validation

- PlantUML 1.2026.10 rendered [component-diagram.puml](component-diagram.puml) successfully to [render/component-diagram.png](render/component-diagram.png).
- The `.puml` source was checked with PlantUML's syntax-check option.
- The rendered diagram was checked against the component, interface, dependency, and system-boundary tables above.
- No Lab 1–4 source file and no Lab 5 specification file was modified.