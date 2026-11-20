# Event Registrations (Rails)

A small multi-tenant app that shows how to embed [DocuSeal](https://www.docuseal.com) document signing into your
own product. Organizers sign in to their account, create events and attach waivers and agreements. Attendees open
a shared link, register and sign the documents without leaving the app.

If your product has customers with their own data and people who need to sign something, the same steps apply.

## Where DocuSeal is used

| In the app | In your product | Code | DocuSeal |
|---|---|---|---|
| An account uploads PDFs for an event | A customer adds a contract, waiver or form | `Templates::CreateFromFiles` | `POST /templates/pdf` |
| The account marks where to fill in and sign | The customer prepares the document | `app/views/event_fields/show.html.erb`, `Templates::GenerateBuilderToken` | `<docuseal-builder>` with a JWT |
| An attendee registers | An end user starts onboarding | `Attendees::Register` | `POST /submissions` with the name pre-filled |
| The attendee signs | The end user signs | `app/views/join_sign/show.html.erb` | `<docuseal-form>` |
| The attendee is marked as opened, then signed | Your record is updated | `DocusealWebhooksController`, `Attendees::RefreshSigned` | `form.viewed` and `form.completed` webhooks, `GET /submitters/{id}` |
| The organizer views a signed document in the app | A signed document is shown inside your product | `app/views/attendees/show.html.erb`, `Attendees::GeneratePreviewToken` | `<docuseal-form data-preview>` with a JWT |
| The organizer or the attendee downloads the signed PDF | A fresh download link is requested every time | `Attendees::GetSignedDocumentUrl` | `GET /submissions/{id}/documents` |
| The account deletes an event | Records removed in your product are archived in DocuSeal | `Events::Archive` | `DELETE /submissions/{id}` |

All DocuSeal API calls are in `lib/` (the actions in the table and `Templates::CheckFields`, which checks that a document has
fields before the registration link is offered); `db/seeds.rb` also calls the API to create sample documents. The app stores only three values from DocuSeal:
`templates.docuseal_template_id`, `attendees.docuseal_submitter_id` and `attendees.docuseal_submitter_slug`.

### Keeping customers apart

- Every query starts from the signed in account (`current_account.events`, `current_account.templates`).
- The builder token is signed on the server only for a template the account owns, with the account email as
  `integration_email` and a one hour expiration.
- Templates of each account are created in a separate DocuSeal folder named after the account.

### Confirming signatures

The browser `completed` event only reloads the page. The attendee is marked as signed by the `form.completed`
webhook, or by asking the DocuSeal API when the signing page is opened again, which keeps the demo working on
localhost where webhooks can't reach the app.

### Who is signing

Attendees here have no account, so a registration is tied to the browser session that created it and an email
can register for an event only once. In a product where signers are signed in, create the submission for the
current user and store the submitter on their record instead.

### Sign-in and CSRF

Signing in resets the session, which invalidates the CSRF token of a sign-in page left open in another tab.
`SessionsController#create` skips the token check so switching accounts keeps working; every other form keeps it.

### Matching your design

`app/assets/docuseal/builder.css` and `app/assets/docuseal/form.css` are passed to the embeds as `data-custom-css`.

## Installation

Requires Ruby 4.0 and PostgreSQL.

```sh
cp .env.example .env    # fill in the DocuSeal settings
bin/setup --skip-server # installs gems, creates and seeds the database
bin/dev                 # http://localhost:3000
```

Seeding creates three demo accounts (password `password`) with two, three and four events. When `DOCUSEAL_API_KEY`
is set, each account also gets its own sample document (`db/seeds/*.html`) and attendees, some already signed
through the API and some awaiting signature. The sample documents use `POST /templates/html`, which requires a
Pro plan or a sandbox API key.

## Configuration

| Variable | Description |
|---|---|
| `DOCUSEAL_API_KEY` | API key from the DocuSeal console. Used for API calls and to sign the builder token (JWT, HS256) on the server |
| `DOCUSEAL_USER_EMAIL` | Email of the DocuSeal user that owns the API key, sent as `user_email` in the builder token |
| `DOCUSEAL_HOST` | DocuSeal domain, see below. Default: `docuseal.com` |
| `DOCUSEAL_WEBHOOK_SECRET` | Value of the `X-Webhook-Secret` header sent with webhooks |
| `DATABASE_URL` | PostgreSQL connection URL (required in production) |

| Environment | `DOCUSEAL_HOST` | Console |
|---|---|---|
| Global | `docuseal.com` | https://console.docuseal.com |
| EU | `docuseal.eu` | https://console.docuseal.eu |
| On-Premises | `docuseal.yourdomain.com` | `https://docuseal.yourdomain.com/settings/api` |

The API URL, the embed script URLs and the `data-host` attribute are derived from `DOCUSEAL_HOST`.

### Webhook

In the DocuSeal console add a webhook for the `form.viewed` and `form.completed` events with the URL
`https://your-app.example.com/docuseal_webhooks` and a secret with the key `X-Webhook-Secret` and the value of
`DOCUSEAL_WEBHOOK_SECRET`.

Documentation: https://www.docuseal.com/docs

## License

MIT
