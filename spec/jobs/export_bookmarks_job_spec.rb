# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ExportBookmarksJob, type: :job do
  let!(:bookmark) { create(:bookmark, title: 'Rails Guides', favorite: true) }

  it 'generates a JSON export' do
    export = Export.create!(format: 'json', filters: { favorite: true })

    described_class.perform_now(export.id)

    export.reload
    expect(export.status).to eq('completed')
    expect(JSON.parse(export.content).first.fetch('title')).to eq('Rails Guides')
  end

  it 'generates a CSV export' do
    export = Export.create!(format: 'csv')

    described_class.perform_now(export.id)

    export.reload
    expect(export.status).to eq('completed')
    expect(export.content).to include('id,title,url')
    expect(export.content).to include(bookmark.title)
  end
end
