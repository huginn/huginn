require 'rails_helper'

describe Faraday::Request::HttpOnly do
  it 'checks the scheme again after a redirect' do
    stubs = Faraday::Adapter::Test::Stubs.new do |stub|
      stub.get('/start') { [302, { 'Location' => 'ftp://example.test/resource' }, ''] }
    end
    connection = Faraday.new(url: 'https://example.test') do |builder|
      builder.response :follow_redirects
      builder.use described_class
      builder.adapter :test, stubs
    end

    expect { connection.get('/start') }.to raise_error(Faraday::Error, 'Only HTTP and HTTPS destinations are supported')
    stubs.verify_stubbed_calls
  end
end
