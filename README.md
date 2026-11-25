# Event Registrations (Rails)

A small multi-tenant app that shows how to embed [DocuSeal](https://www.docuseal.com) document signing into your
own product. Organizers sign in to their account, create events and attach waivers and agreements. Attendees open
a shared link, register and sign the documents without leaving the app.

If your product has customers with their own data and people who need to sign something, the same steps apply.

This is a reference implementation, not a production service. Use it as a starting point for your own integration.

| Form builder inside the app | Signing on the registration page |
|---|---|
| ![Embedded form builder](docs/screenshots/builder.png) | ![Embedded signing form](docs/screenshots/signing.png) |

## What it shows

- **Embedded form builder** ([`<docuseal-builder>`](https://www.docuseal.com/docs/embedded/builder)): organizers
  mark where attendees fill in and sign, inside the app.
- **Embedded signing form** ([`<docuseal-form>`](https://www.docuseal.com/docs/embedded/form)): attendees sign on
  the event's own registration page.
- **Preview of a signed document**: the same form in preview mode shows the completed document to the organizer.
- **Tokens signed on the server**: the builder and the preview are opened with a JWT, so the API key never
  reaches the browser.
- **DocuSeal API** through the [`docuseal`](https://github.com/docusealco/docuseal-ruby) gem: creating templates
  from PDF, creating submissions with pre-filled values, fresh download links, archiving.
- **Webhooks**: `form.viewed` and `form.completed` update the attendee status.
- **Multi-tenancy**: every account sees only its own events, documents and attendees.
- **Your own look**: custom CSS is passed to both embeds.

## How it works

1. Sign in with one of the demo accounts on the sign-in page, or create your own account.
2. Create an event and upload one or more PDFs, or reuse a document the account already has.
3. Mark the fields in the form builder. Changes are saved automatically.
4. Share the registration link.
5. An attendee opens the link, enters a name and an email, signs the document and downloads a signed copy.
6. The event page lists the attendees with their status: awaiting signature, opened or signed. For signed
   attendees the organizer can view the document in the app or download the PDF.

## Where DocuSeal is used

| In the app | In your product | Code | DocuSeal |
|---|---|---|---|
| An account uploads PDFs for an event | A customer adds a contract, waiver or form | `Templates::CreateFromFiles` | `POST /templates/pdf` |
| The account marks where to fill in and sign | The customer prepares the document | `app/views/event_fields/show.html.erb`, `Templates::GenerateBuilderToken` | `<docuseal-builder>` with a JWT |
| An attendee registers | An end user starts onboarding | `Attendees::Register` | `POST /submissions` with the name pre-filled |
| The attendee signs | The end user signs | `app/views/join_sign/show.html.erb` | `<docuseal-form>` |
| The attendee is marked as opened, then signed | Your record is updated | `DocusealWebhooksController`, `Attendees::RefreshSigned` | `form.viewed` and `form.completed` webhooks, `GET /submitters/{id}` |
| The organizer views a signed document in the app | A signed document is shown inside your product | `app/views/attendees/show.html.erb`, `Attendees::GeneratePreviewToken` | `<docuseal-form data-preview>` with a JWT |
| The organizer or the attendee downloads the signed PDF | A fresh download link is requested every time | `Attendees::GetSignedDocumentUrl`, `app/javascript/elements/download_button.js` | `GET /submissions/{id}/documents` |
| The account deletes an event | Records removed in your product are archived in DocuSeal | `Events::Archive` | `DELETE /submissions/{id}` |

All DocuSeal API calls are in `lib/`: the actions in the table. `db/seeds.rb` also calls the API to create sample
documents and attendees.

DocuSeal does not create a submission for a document without fields. The builder page listens to the `load` and
`change` events of `<docuseal-builder>` and keeps the Continue and Done buttons disabled until the document has a field
(`app/javascript/elements/fields_required.js`).

The app stores only four values from DocuSeal: `templates.docuseal_template_id`,
`attendees.docuseal_submission_id`, `attendees.docuseal_submitter_id` and `attendees.docuseal_submitter_slug`.

### Keeping customers apart

- Every query starts from the signed in account (`current_account.events`, `current_account.templates`).
- The builder token is signed on the server only for a template the account owns, with the account email as
  `integration_email` and a one hour expiration.
- The preview token is signed only for an attendee of the account's own event.
- Templates of each account are created in a separate DocuSeal folder named after the account.

### Sharing a document between events

An account can attach the same document to several events. They then share one DocuSeal template, so editing
fields from one event changes the document for the others; the builder page says which events are affected.
Attendees who already registered keep the document they registered with.

### Confirming signatures

The browser `completed` event only reloads the page. The attendee is marked as signed by the `form.completed`
webhook, or by asking the DocuSeal API when the signing page is opened again, which keeps the demo working on
localhost where webhooks can't reach the app. The opened status comes only from the `form.viewed` webhook.

### Who is signing

Attendees here have no account, so a registration is tied to the browser session that created it and an email
can register for an event only once. In a product where signers are signed in, create the submission for the
current user and store the submitter on their record instead.

### Downloading signed documents

Links to signed files expire, so the app never stores them. The download button asks the app for a fresh link,
fetches the file and saves it, showing a spinner while it works.

### Matching your design

`app/assets/docuseal/builder.css` and `app/assets/docuseal/form.css` are passed to the embeds as `data-custom-css`.

### Sign-in and CSRF

Signing in resets the session, which invalidates the CSRF token of a sign-in page left open in another tab.
Submitting that page asks to try again. A signed in account that opens the sign-in page is redirected to its events.

## Tech stack

- Ruby 4.0, Rails 8.1, PostgreSQL
- Tailwind CSS v4 with utility classes only
- Importmap, Turbo Drive and a few custom elements; no JavaScript build step
- [`docuseal`](https://github.com/docusealco/docuseal-ruby) gem for the API, `jwt` for the embed tokens

## Getting started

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
| `DOCUSEAL_API_KEY` | API key from the DocuSeal console. Used for API calls and to sign the embed tokens (JWT, HS256) on the server |
| `DOCUSEAL_USER_EMAIL` | Email of the DocuSeal user that owns the API key, sent as `user_email` in the builder token |
| `DOCUSEAL_HOST` | DocuSeal domain, see below. Default: `docuseal.com` |
| `DOCUSEAL_WEBHOOK_SECRET` | Value of the `X-Webhook-Secret` header sent with webhooks |
| `DATABASE_URL` | PostgreSQL connection URL (required in production) |

| Environment | `DOCUSEAL_HOST` | API key |
|---|---|---|
| Global | `docuseal.com` | https://console.docuseal.com/api |
| EU | `docuseal.eu` | https://console.docuseal.eu/api |
| On-Premises | `docuseal.yourdomain.com` | `https://docuseal.yourdomain.com/settings/api` |

The API URL, the embed script URLs and the `data-host` attribute are derived from `DOCUSEAL_HOST`
(`lib/docuseal_integration.rb`).

### Webhook

In the DocuSeal console add a webhook for the `form.viewed` and `form.completed` events with the URL
`https://your-app.example.com/docuseal_webhooks` and a secret with the key `X-Webhook-Secret` and the value of
`DOCUSEAL_WEBHOOK_SECRET`.

To receive webhooks on your machine, expose the app with a tunnel such as `ngrok http 3000` and use the tunnel
address in the webhook URL. Hosts ending in `ngrok-free.app`, `ngrok.app`, `ngrok.dev` and `ngrok.io` are allowed
in development.

## Project structure

```
app/
  controllers/        One REST controller per resource
  views/
    event_fields/     Form builder embed
    join_sign/        Signing form embed
    attendees/        Signed document preview embed
    icons/            SVG icons
  javascript/elements Custom elements (copy, download, required fields, reload after signing)
  assets/docuseal/    CSS passed to the embeds
lib/
  templates/          Create from PDF, builder token, PDF check
  attendees/          Register, statuses, preview token, download link, archive
  events/             Archive
  docuseal_integration.rb  Hosts and URLs for Global, EU and On-Premises
db/
  seeds.rb            Demo accounts, events and attendees
  seeds/              Sample documents as HTML
```

## Documentation

- [Embedded form builder](https://www.docuseal.com/docs/embedded/builder)
- [Embedded signing form](https://www.docuseal.com/docs/embedded/form)
- [API reference](https://www.docuseal.com/docs/api)
- [All documentation](https://www.docuseal.com/docs)

## License

[MIT](LICENSE)
