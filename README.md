# Event Registrations (Rails)

A small multi-tenant app that shows how to embed [DocuSeal](https://www.docuseal.com) document signing into your
own product. Organizers sign in to their account, create events and attach waivers and agreements. Attendees open
a shared link, register and sign the documents without leaving the app.

If your product has customers with their own data and people who need to sign something, the same steps apply.

This is a reference implementation, not a production service. Use it as a starting point for your own integration.

| Form builder inside the app | Signing on the registration page |
|---|---|
| ![Embedded form builder](docs/screenshots/builder.png) | ![Embedded signing form](docs/screenshots/signing.png) |

## How it works

1. Sign in with one of the demo accounts on the sign-in page, or create your own account.
2. Create an event and upload one or more PDFs, or reuse a document the account already has.
3. Mark the fields in the form builder. Changes are saved automatically.
4. Share the registration link.
5. An attendee opens the link, enters a name and an email, signs the document and downloads a signed copy.
6. The event page lists the attendees with their status: awaiting signature, opened or signed. For signed
   attendees the organizer can view the document in the app or download the PDF.

## Getting started

Requires Ruby 4.0 and PostgreSQL. The app is Rails 8.1 with Tailwind CSS v4, importmap and a few custom elements;
there is no JavaScript build step.

```sh
cp .env.example .env    # fill in the DocuSeal settings
bin/setup --skip-server # installs gems, creates and seeds the database
bin/dev                 # http://localhost:3000
```

The app needs the [webhook](#webhook) to work correctly: without it attendees are never marked as opened or
signed. On your machine that means running a tunnel.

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

The webhook is required: it is the only way the app learns that an attendee opened or signed a document.

In the DocuSeal console add a webhook for the `form.viewed` and `form.completed` events with the URL
`https://your-app.example.com/docuseal_webhooks` and a secret with the key `X-Webhook-Secret` and the value of
`DOCUSEAL_WEBHOOK_SECRET`.

To receive webhooks on your machine, expose the app with a tunnel such as `ngrok http 3000` and use the tunnel
address in the webhook URL. Hosts ending in `ngrok-free.app`, `ngrok.app`, `ngrok.dev` and `ngrok.io` are allowed
in development.

## Where DocuSeal is used

| Step | DocuSeal | Code |
|---|---|---|
| Upload PDFs for an event | `POST /templates/pdf` | [`create_template_from_files.rb`](lib/create_template_from_files.rb) |
| Add fields to the document | `<docuseal-builder>` with a JWT | [`event_fields/show.html.erb`](app/views/event_fields/show.html.erb)<br>[`generate_builder_token.rb`](lib/generate_builder_token.rb) |
| Register an attendee | `POST /submissions` with the name pre-filled | [`register_attendee.rb`](lib/register_attendee.rb) |
| Sign the document | `<docuseal-form>` | [`sign/show.html.erb`](app/views/sign/show.html.erb) |
| Track opened and signed | `form.viewed` and `form.completed` webhooks | [`docuseal_webhooks_controller.rb`](app/controllers/docuseal_webhooks_controller.rb) |
| Preview a signed document | `<docuseal-form data-preview>` with a JWT | [`attendees/show.html.erb`](app/views/attendees/show.html.erb)<br>[`generate_preview_token.rb`](lib/generate_preview_token.rb) |
| Download the signed PDF | `GET /submissions/{id}/documents` | [`get_signed_document_url.rb`](lib/get_signed_document_url.rb)<br>[`download_button.js`](app/javascript/elements/download_button.js) |
| Delete an event | `DELETE /submissions/{id}` | [`archive_event.rb`](lib/archive_event.rb) |

All DocuSeal API calls are in `lib/`, through the [`docuseal`](https://github.com/docusealco/docuseal-ruby) gem;
the embed tokens are signed with `jwt`. `db/seeds.rb` also calls the API to create sample documents and attendees.

The app stores only four values from DocuSeal: `templates.docuseal_template_id`,
`attendees.docuseal_submission_id`, `attendees.docuseal_submitter_id` and `attendees.docuseal_submitter_slug`.

## Integration notes

- **Customers are kept apart.** Every query starts from the signed in account. The builder token is signed on the
  server only for a template the account owns, with the account email as `integration_email` and a one hour
  expiration; the preview token only for an attendee of the account's own event. Templates of each account are
  created in a separate DocuSeal folder.
- **Webhooks decide the status.** `form.viewed` marks an attendee as opened and `form.completed` as signed. The
  browser `completed` event only takes the attendee to the confirmation; it never changes the record, because a
  browser event can be faked.
- **Signers have no account.** A registration is tied to the browser session that created it and an email can
  register for an event only once. In a product where signers are signed in, create the submission for the current
  user and store the submitter on their record instead.
- **A document can be shared between events.** They then use one DocuSeal template, so editing fields from one
  event changes the document for the others; the builder page says which events are affected. Attendees who
  already registered keep the document they registered with.
- **A document needs a field.** DocuSeal does not create a submission for a document without fields, so the
  builder page listens to the `load` and `change` events of `<docuseal-builder>` and keeps the Continue and Done
  buttons disabled until there is one (`app/javascript/elements/fields_required.js`).

Links to signed files expire, so the app asks DocuSeal for a fresh one on every download. The embeds get the
look of the app from `app/assets/docuseal/builder.css` and `form.css`, passed as `data-custom-css`.

## Documentation

- [Embedded form builder](https://www.docuseal.com/docs/embedded/builder)
- [Embedded signing form](https://www.docuseal.com/docs/embedded/form)
- [API reference](https://www.docuseal.com/docs/api)
- [All documentation](https://www.docuseal.com/docs)

## License

[MIT](LICENSE)
