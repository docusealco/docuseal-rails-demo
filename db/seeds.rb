# frozen_string_literal: true

SEEDS = {
  'northside@example.com' => {
    document: ['Code of Conduct and Photo Release', 'code_of_conduct.html', { 'Photo Consent' => true }],
    events: [
      ['Monthly Tech Meetup', 'meeting', 14, 'Lightning talks, pizza and networking.',
       [['Priya Raman', true], ['Tomas Novak', true], ['Hannah Weiss', true], ['Diego Alvarez', true],
        ['Chloe Bennett', false]]],
      ['Northside Dev Conference', 'conference', 60, 'Two days of talks and workshops for web developers.', nil]
    ]
  },
  'lakeshore@example.com' => {
    document: ['Race Liability Waiver', 'race_liability_waiver.html',
               { 'Emergency Contact Name' => 'Alex Morgan', 'Emergency Contact Phone' => '+1 555 0100' }],
    events: [
      ['Sunday Social Run', 'sport', 10, 'An easy 5 km loop with coffee at the finish.',
       [['Maya Lindqvist', true], ['Owen Clarke', true], ['Sofia Marino', true]]],
      ['Lakeshore 10K', 'sport', 45, 'A flat and fast 10 km course along the lake. All levels welcome.',
       [['Ethan Brooks', true], ['Nadia Haddad', true], ['Lucas Meyer', true], ['Grace Okafor', true],
        ['Ben Carter', false], ['Yuki Tanaka', false]]],
      ['Trail Half Marathon', 'sport', 90, 'A hilly 21 km course through the forest trails.', nil]
    ]
  },
  'summit@example.com' => {
    document: ['Event Terms and Confidentiality', 'event_terms.html',
               { 'Company' => 'Brightwater Group', 'Job Title' => 'Team Lead' }],
    events: [
      ['Partner Kickoff Meeting', 'meeting', 7, 'Yearly planning session with partners.',
       [['Olivia Grant', true], ['Marcus Lee', true], ['Elena Petrova', true], ['Samir Qureshi', true]]],
      ['Product Launch Evening', 'meeting', 21, 'An invitation-only preview of the new product line.',
       [['Isabel Fontaine', true], ['Noah Fischer', false]]],
      ['Leadership Summit', 'conference', 30, 'Keynotes and round tables for team leads.',
       [['Amara Nwosu', true], ['Julian Hart', true], ['Leila Farouk', true], ['Victor Almeida', true],
        ['Ingrid Solberg', true], ['Daniel Kim', false], ['Rosa Delgado', false]]],
      ['Charity Golf Day', 'sport', 75, 'Eighteen holes and a dinner in support of local schools.', nil]
    ]
  }
}.freeze

def seed_attendee(event, name, signed, document_values)
  email = "#{name.parameterize(separator: '.')}@example.com"
  values = { 'Full Name' => name }
  values.merge!(document_values, 'Date' => Date.current.to_s, 'Signature' => name) if signed

  docuseal_submission = DocusealUtils.create_submission(event.docuseal_template,
                                                        [{ name:, email:, values:, completed: signed,
                                                           metadata: { event_id: event.id } }])
  docuseal_submitter = docuseal_submission.docuseal_submitters.first

  if signed
    docuseal_submission.update!(completed_at: Time.current)
    docuseal_submitter.update!(completed_at: Time.current)
  end

  attendee = event.attendees.create!(account: event.account, name:, email:, docuseal_submitter:)
  event.account.documents.create!(docuseal_template: event.docuseal_template, docuseal_submission:, attendee:)
end

seed_data = ENV['SEED_DATA'] == 'true'

if seed_data && Docuseal.key.blank?
  puts 'DOCUSEAL_API_KEY is not set: demo accounts are created without documents and attendees'
end

Account::DEMO_ACCOUNTS.each do |attrs|
  account = Account.create_with(name: attrs[:name], password: Account::DEMO_PASSWORD)
                   .find_or_create_by!(email: attrs[:email])

  next if !seed_data || account.events.any?

  seed = SEEDS.fetch(account.email)
  document_name, file, document_values = seed[:document]

  if Docuseal.key.present?
    docuseal_template = account.docuseal_templates.new(name: document_name)

    template = Docuseal.create_template_from_html(name: document_name, folder_name: account.name,
                                                  external_id: docuseal_template.external_id,
                                                  html: Rails.root.join('db/seeds', file).read)

    docuseal_template.update!(docuseal_id: template['id'], slug: template['slug'],
                              roles: template['submitters'].pluck('name'))
  end

  seed[:events].each do |(name, kind, days, description, attendees)|
    event = account.events.create!(name:, kind:, description:, starts_on: days.days.from_now,
                                   docuseal_template: attendees && docuseal_template)

    next unless docuseal_template

    attendees.to_a.each { |(attendee, signed)| seed_attendee(event, attendee, signed, document_values) }
  end
end
