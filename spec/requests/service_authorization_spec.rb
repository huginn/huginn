require 'rails_helper'

describe 'Service authorization' do
  include Devise::Test::IntegrationHelpers

  let(:user) { users(:bob) }
  let(:start_path) { user_twitter_omniauth_authorize_path }
  let(:auth) do
    OmniAuth::AuthHash.new(provider: 'twitter', uid: 'new-account', info: { name: 'Example' },
                          credentials: { token: 'example-token' })
  end

  around do |example|
    previous = ActionController::Base.allow_forgery_protection
    ActionController::Base.allow_forgery_protection = true
    example.run
  ensure
    ActionController::Base.allow_forgery_protection = previous
  end

  before do
    sign_in user
    allow(OmniAuth.config).to receive(:test_mode).and_return(true)
    allow(OmniAuth.config).to receive(:mock_auth).and_return(twitter: auth)
  end

  def submit_service_form(button_selector)
    get services_path
    form = response.parsed_body.at_css(button_selector).ancestors('form').first
    expect(form['method']).to eq('post')
    params = form.css('input[name]').to_h { |input| [input['name'], input['value']] }
    post form['action'], params: params, headers: { 'Origin' => request.base_url }
    expect(response).to redirect_to(user_twitter_omniauth_callback_url)
    follow_redirect!
    expect(response).to redirect_to(services_path)
  end

  it 'connects a new account from the Services page' do
    expect { submit_service_form('button.service-twitter') }.to change { user.services.count }.by(1)
    expect(user.services.find_by!(uid: auth.uid).token).to eq('example-token')
  end

  it 'reauthorizes the selected service in place' do
    service = services(:twitter)
    expect { submit_service_form("form[action='#{start_path}'] button.reauthorize-service") }
      .not_to change { user.services.count }
    expect(service.reload.uid).to eq(auth.uid)
  end

  it 'rejects GET requests to the authorization endpoint' do
    get start_path
    expect(response).to have_http_status(:not_found)
  end

  it 'rejects authorization requests without a CSRF token' do
    post start_path
    expect(response).to have_http_status(:unprocessable_content)
    expect(request.env['omniauth.error']).to be_a(ActionController::InvalidAuthenticityToken)
  end
end
