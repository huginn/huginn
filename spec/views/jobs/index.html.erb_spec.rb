# frozen_string_literal: true

require 'rails_helper'

describe 'jobs/index.html.erb', type: :view do
  it 'renders labels and job status from locale keys' do
    Delayed::Job.create!(run_at: 1.hour.from_now)
    assign(:jobs, Delayed::Job.page(1))
    I18n.backend.store_translations(
      :en,
      jobs: {
        index: {
          heading: 'Translated background jobs',
          status: 'Translated status',
          remove_all_jobs: 'Translated remove all'
        },
        status: { queued: 'Translated queued' }
      }
    )

    begin
      render template: 'jobs/index'

      expect(rendered).to include('Translated background jobs')
      expect(rendered).to include('Translated status')
      expect(rendered).to include('Translated remove all')
      expect(rendered).to include('Translated queued')
    ensure
      I18n.backend.reload!
    end
  end
end
