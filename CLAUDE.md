# Event Registrations (Rails)

Demo app that shows DocuSeal customers how embedding fits into their own product. A developer opening the code
should recognise an ordinary multi-tenant app and find the DocuSeal parts quickly. This Rails app is the reference
that is ported to Laravel, Next.js, Express and Django, so keep it plain and keep the DocuSeal surface small.

## Commands

- `bin/dev` — server on port 3000 with the Tailwind watcher
- `bin/rails db:prepare` — create and migrate, `bin/rails db:seed` — demo accounts
- `bundle exec rubocop` — lint

## Architecture

- Rails 8.1, PostgreSQL, tailwindcss-rails (v4), importmap. No Active Storage, no JS build
- `Account` is the tenant and the login (`has_secure_password`, `session[:account_id]`). `Account::DEMO_ACCOUNTS`
  feeds both the seeds and the sign in page
- `Account` has many `Event` and `Template`; `Event` belongs to a `Template` and has many `Attendee`
- Every controller scopes records through `current_account`
- Controllers use REST actions only, one controller per resource (`EventDocumentsController`, `EventFieldsController`,
  `EventShareController`, `JoinController`, `SignController`, `AttendeeDocumentsController`)
- Logic lives in `lib/` as single-level modules named verb first, `lib/<action>_<record>.rb`, with `module_function`
  and a `call` method (`CreateTemplateFromFiles`, `GenerateBuilderToken`, `RegisterAttendee`, `GetSignedDocumentUrl`,
  `ArchiveEvent`). There are no subdirectories and no helper files such as `lib/attendees.rb`. One-line logic that is
  used once stays inline in its caller
- DocuSeal API calls are made only from `lib/` (and `db/seeds.rb`); `lib/docuseal_integration.rb` holds hosts and embed URLs
- JS is custom elements in `app/javascript/elements`, registered in `app/javascript/application.js`
- Turbo is used only for Drive navigation and `turbo_confirm`: no frames, no streams, so ports work without it.
  Forms are submitted by Turbo, which also disables the submit button while a request runs; pages with DocuSeal embeds set `turbo-visit-control: reload`
- Views use raw Tailwind utility classes, no component classes and no `@apply`
- Ruby style: `frozen_string_literal`, single quotes, rubocop with rubocop-rails and rubocop-performance.
  Methods are written as `def ... end`, never as endless `def name = value`

## Flows

- Event wizard, steps shown in the app header through `content_for :steps`:
  `events#new` → `event_documents#show` → `event_fields#show` (after an upload) → `event_share#show`
- Public: `/join/:slug` (`join#show`, `join#update`) → `/sign/:slug` (`sign#show`, the attendee's own slug),
  which renders the signing form or the confirmation
- An attendee is marked as signed only by `DocusealWebhooksController`. The browser `completed` event only opens the
  confirmation (`?completed=1`), it never changes the record
