# Rent-a-Gig Sequence Specification

## UC-BM-002: Edit Band Profile

### Scenario 10 - Band associates Instruments with its profile

- **Participants**: Band Member, WebClient, BandController, BandService, BandRepository, InstrumentRepository
- **Steps**:
  1. Band Member submits the Instruments to add (for example, Guitar and Drums).
  2. WebClient passes the request to BandController, which asks BandService to add the Instruments.
  3. BandService loads the Band from BandRepository.
  4. For each requested Instrument, BandService loads it from InstrumentRepository and associates it with the Band if it is not already associated; duplicate associations are ignored.
  5. BandService returns the updated Instrument list and WebClient displays it.

## UC-BM-005: Publish Event

### Scenario 1 - Band publishes an Event with a complete profile

- **Participants**: Band Member, WebClient, EventController, EventService, BandRepository, EventRepository
- **Steps**:
  1. Band Member submits the Event form with its name, info, location, date, and capacity.
  2. WebClient passes the request to EventController, which asks EventService to publish the Event.
  3. EventService loads the Band from BandRepository.
  4. EventService verifies Band membership (UC-SYS-004), checks that the Band profile is complete, and validates the Event details (UC-SYS-001).
  5. If all checks pass, EventService saves the Event with status "published", linked to the Band, via EventRepository.
  6. The created Event is returned and WebClient displays it to the Band Member.
  7. If membership, profile, or input validation fails, EventService returns a validation error and no Event is saved.

### Scenario 2 - Publishing is rejected for an incomplete Band profile

- **Participants**: Band Member, WebClient, EventController, EventService, BandRepository
- **Steps**:
  1. Band Member submits the Event form.
  2. WebClient passes the request to EventController, which asks EventService to publish the Event.
  3. EventService loads the Band from BandRepository.
  4. EventService checks whether all required Band profile fields are filled.
  5. If required fields are missing, EventService returns an incomplete-profile validation error; WebClient displays the error and no Event is saved.

### Scenario 14 - Event with an invalid or past date is rejected

- **Participants**: Band Member, WebClient, EventController, EventService, EventRepository
- **Steps**:
  1. Band Member submits the Event form with a date.
  2. WebClient passes the request to EventController, which asks EventService to publish the Event.
  3. EventService parses the date using ISO 8601.
  4. If the format is invalid, EventService returns "Invalid date format".
  5. If the date is not in the future, EventService returns "Event date must be in the future".
  6. Otherwise, EventService saves the Event via EventRepository and WebClient displays the success result.

## UC-BM-006: Cancel Event

### Scenario 13 - Band cancels an Event and notifies affected Musicians

- **Participants**: Band Member, WebClient, EventController, EventService, EventRepository, SignupRepository, NotificationService, MusicianRepository, NotificationRepository, Email Service
- **Steps**:
  1. Band Member selects an Event to cancel.
  2. WebClient passes the request to EventController, which asks EventService to cancel the Event.
  3. EventService loads the Event and verifies that the Band Member belongs to the Event's owner Band (UC-SYS-004).
  4. EventService loads all Signups associated with the Event.
  5. For each Signup, EventService asks NotificationService to notify the Musician. NotificationService loads the Musician's email, sends an email through Email Service, and records one "email" Notification and one "site" Notification.
  6. After all affected Musicians have been notified, EventService deletes the Event's Signups and then deletes the Event.
  7. The cancellation result is returned and WebClient confirms it to the Band Member.
  8. If the Band Member does not belong to the Event's owner Band, access is denied and nothing is deleted.

## UC-BM-008: Publish Release

### Scenario 6 - Band creates a valid Release

- **Participants**: Band Member, WebClient, ReleaseController, ReleaseService, BandRepository, GenreRepository, ReleaseRepository, NotificationService
- **Steps**:
  1. Band Member submits the Release form with its name, link, date, and selected Genre.
  2. WebClient passes the request to ReleaseController, which asks ReleaseService to create the Release.
  3. ReleaseService loads the Band and Genre from their repositories.
  4. ReleaseService validates the Release details (UC-SYS-001).
  5. ReleaseService saves the Release linked to the Band and Genre via ReleaseRepository.
  6. If release-publication notifications are configured, ReleaseService asks NotificationService to send them (UC-SYS-003).
  7. The created Release is returned and WebClient displays it.

### Scenario 7 - Invalid Release URL is rejected

- **Participants**: Band Member, WebClient, ReleaseController, ReleaseService, ReleaseRepository, Streaming Platform
- **Steps**:
  1. Band Member submits the Release form with a link.
  2. WebClient passes the request to ReleaseController, which asks ReleaseService to create the Release.
  3. ReleaseService validates the URL format (UC-SYS-002).
  4. If the format is invalid, ReleaseService returns "Invalid URL format"; WebClient displays the error and no Release is saved.
  5. If the format is valid, ReleaseService checks link accessibility through Streaming Platform, saves the Release via ReleaseRepository, and returns the result.

## UC-MUS-001: Sign Up for Event

### Scenario 3 - Musician signs up and the Band is notified on both channels

- **Participants**: Musician, WebClient, SignupController, SignupService, MusicianRepository, EventRepository, SignupRepository, NotificationService, BandRepository, NotificationRepository, Email Service
- **Steps**:
  1. Musician submits a Signup for a published Event with optional additional information.
  2. WebClient passes the request to SignupController, which asks SignupService to create the Signup.
  3. SignupService loads the Musician and published Event, including the owner Band and Event capacity.
  4. SignupService checks that no Signup already exists for this Musician and Event.
  5. If the Event has available capacity, SignupService creates the Signup.
  6. SignupService asks NotificationService to notify the owning Band (UC-SYS-003); NotificationService loads the Band's email from BandRepository.
  7. In parallel, NotificationService sends an email through Email Service and records an "email" Notification, while also recording a "site" Notification.
  8. The created Signup is returned and WebClient displays the confirmation.

### Scenario 4 - Duplicate Signup is rejected

- **Participants**: Musician, WebClient, SignupController, SignupService, MusicianRepository, EventRepository, SignupRepository
- **Steps**:
  1. Musician submits a Signup for an Event.
  2. WebClient passes the request to SignupController, which asks SignupService to create the Signup.
  3. SignupService loads the Musician and published Event.
  4. SignupService checks whether a Signup already exists for this Musician and Event.
  5. If it exists, SignupService rejects the request with "Already signed up for this event".
  6. If no Signup exists, SignupService attempts to create it. If a concurrent request has already created the same Musician-Event pair, the uniqueness constraint rejects the duplicate with the same error; otherwise, the Signup is created and confirmed.

### Scenario 5 - Signup is rejected when Event capacity is reached

- **Participants**: Musician, WebClient, SignupController, SignupService, EventRepository, SignupRepository
- **Steps**:
  1. Musician submits a Signup for an Event.
  2. WebClient passes the request to SignupController, which asks SignupService to create the Signup.
  3. SignupService loads the published Event with its capacity.
  4. SignupService checks that no Signup already exists for this Musician and Event.
  5. SignupService asks SignupRepository to create the Signup only if the current Signup count is below Event capacity.
  6. If the count equals Event capacity, SignupRepository rejects the request and SignupService returns "Event full"; WebClient displays the error.
  7. If capacity is available, the Signup is created and the Band is notified as in Scenario 3.

### Scenario 12 - Concurrent signups cannot exceed Event capacity

- **Participants**: Musician A, Musician B, WebClient, SignupController, SignupService, EventRepository, SignupRepository, NotificationService
- **Steps**:
  1. Event 1 has capacity 5 and already has 4 Signups. Musician A and Musician B submit Signups for Event 1 at the same time.
  2. For each request, SignupService loads the published Event with capacity 5.
  3. For each request, SignupService asks SignupRepository to create the Signup only if capacity remains available.
  4. Exactly one request creates a Signup and triggers the Band notification through email and site channels; that Musician sees a confirmation.
  5. The other request is rejected with "Event full", and that Musician sees the error.

## UC-MUS-003: Edit Musician Profile

### Scenario 11 - Musician adds an Instrument to their profile

- **Participants**: Musician, WebClient, MusicianController, MusicianService, MusicianRepository, InstrumentRepository
- **Steps**:
  1. Musician selects an Instrument to add to their profile.
  2. WebClient passes the request to MusicianController, which asks MusicianService to add the Instrument.
  3. MusicianService loads the Musician and Instrument from their repositories.
  4. If the association does not exist, MusicianRepository creates it and WebClient confirms that the Instrument was added.
  5. If the association already exists, the system reports that the Instrument is already present without treating it as an error.

## UC-MUS-006: Filter Bands by Genre

### Scenario 8 - Musician filters Bands by Genre

- **Participants**: Musician, WebClient, BandController, BandSearchService, GenreRepository, BandRepository
- **Steps**:
  1. Musician selects the Genre "Rock".
  2. WebClient passes the request to BandController, which asks BandSearchService to find Bands by Genre.
  3. BandSearchService looks up the Genre by name in GenreRepository.
  4. If the Genre exists, BandSearchService loads the Bands associated with it from BandRepository.
  5. The matching Bands are returned and WebClient displays them.
  6. If the Genre does not exist or no Bands match it, an empty list is returned.

### Scenario 9 - Genre filter returns no matching Bands

- **Participants**: Musician, WebClient, BandController, BandSearchService, GenreRepository, BandRepository
- **Steps**:
  1. Musician selects the Genre "Classical".
  2. WebClient passes the request to BandController, which asks BandSearchService to find Bands by Genre.
  3. BandSearchService looks up the Genre by name in GenreRepository.
  4. If the Genre does not exist, BandSearchService returns an empty result. Otherwise, it queries BandRepository and receives no matching Bands.
  5. WebClient displays "No bands found for this genre".

## UC-ADM-001: Delete Genre

### Scenario 15 - Genre deletion is blocked while Releases reference it

- **Participants**: Administrator, AdminClient, GenreController, GenreService, GenreRepository, ReleaseRepository
- **Steps**:
  1. Administrator requests deletion of a Genre.
  2. AdminClient passes the request to GenreController, which asks GenreService to delete the Genre.
  3. GenreService loads the Genre and asks ReleaseRepository whether any Release references it.
  4. If at least one Release references the Genre, deletion is rejected with "Genre referenced by existing releases", and AdminClient displays the error.
  5. If no Release references the Genre, GenreRepository deletes it and AdminClient displays the success result.
