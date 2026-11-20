# frozen_string_literal: true

AGREEMENT_HTML = <<~HTML
  <div style="font-family: sans-serif; line-height: 1.6">
    <h1>Participation Agreement</h1>
    <p>
      I take part in this event voluntarily and accept the risks associated with it. I agree to follow the
      instructions of the organizer and the code of conduct, and I allow the organizer to contact me about the event.
    </p>
    <p>Full name</p>
    <text-field name="Full Name" style="width: 260px; height: 28px; display: block"></text-field>
    <p>Date</p>
    <date-field name="Date" style="width: 160px; height: 28px; display: block"></date-field>
    <p>Signature</p>
    <signature-field name="Signature" style="width: 260px; height: 80px; display: block"></signature-field>
  </div>
HTML

EVENTS = {
  'northside@example.com' => [
    ['Rails Conference 2027', 'conference', 60, 'Two days of talks and workshops for Ruby on Rails developers.'],
    ['Monthly Tech Meetup', 'meeting', 14, 'Lightning talks, pizza and networking.']
  ],
  'lakeshore@example.com' => [
    ['Lakeshore 10K', 'sport', 45, 'A flat and fast 10 km course along the lake. All levels welcome.'],
    ['Trail Half Marathon', 'sport', 90, 'A hilly 21 km course through the forest trails.']
  ],
  'summit@example.com' => [
    ['Leadership Summit', 'conference', 30, 'Keynotes and round tables for team leads.'],
    ['Partner Kickoff Meeting', 'meeting', 7, 'Yearly planning session with partners.']
  ]
}.freeze

puts 'DOCUSEAL_API_KEY is not set: demo accounts are created without templates' if Docuseal.key.blank?

Account::DEMO_ACCOUNTS.each do |attrs|
  account = Account.create_with(name: attrs[:name], password: Account::DEMO_PASSWORD)
                   .find_or_create_by!(email: attrs[:email])

  next if account.events.any?

  if Docuseal.key.present?
    docuseal_template = Docuseal.create_template_from_html(name: 'Participation Agreement',
                                                           folder_name: account.name,
                                                           html: AGREEMENT_HTML)

    template = account.templates.create!(name: docuseal_template['name'], docuseal_template_id: docuseal_template['id'])
  end

  EVENTS.fetch(account.email).each_with_index do |(name, kind, days, description), index|
    account.events.create!(name:, kind:, description:, starts_on: days.days.from_now,
                           template: index.zero? ? template : nil)
  end
end
