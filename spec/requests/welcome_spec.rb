require "rails_helper"

RSpec.describe "Welcome pages", type: :request do
  describe "GET /up" do
    it "returns 200 when the app boots" do
      get "/up"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET / (root)" do
    it "renders the welcome page" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Rails 8 + MySQL + Hotwire")
    end

    it "shows the live stack details (Ruby, Rails, MySQL)" do
      get root_path
      expect(response.body).to include(RUBY_VERSION)
      expect(response.body).to include(Rails.version)
      expect(response.body).to match(/MySQL: <code>8\.4/)  # MySQL 8.4 from the db service
    end

    it "includes the Stimulus counter demo" do
      get root_path
      expect(response.body).to include('data-controller="counter"')
      expect(response.body).to include('data-action="click->counter#increment"')
    end

    it "includes the Turbo frame clock demo" do
      get root_path
      expect(response.body).to include('<turbo-frame id="time"')
      expect(response.body).to include('data-turbo-frame="time"')
    end
  end

  describe "GET /time" do
    it "returns only the frame's partial content (no full page)" do
      get "/time"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Server time")
      expect(response.body).not_to include("<html>")
    end
  end
end
