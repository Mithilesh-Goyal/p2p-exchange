require "rails_helper"

RSpec.describe "Installable web app" do
  it "serves the manifest to visitors without signing in" do
    get pwa_manifest_path(format: :json)

    expect(response).to have_http_status(:ok)
    manifest = JSON.parse(response.body)
    expect(manifest).to include("name" => "P2P Exchange", "display" => "standalone", "start_url" => "/")
    expect(manifest["icons"].map { |icon| icon["sizes"] }).to include("192x192", "512x512")
  end

  it "links the manifest and theme colour from the page" do
    get root_path

    expect(response.body).to include('rel="manifest"', 'name="theme-color"', "/apple-touch-icon.png")
  end

  it "ships the icons the manifest points at" do
    %w[icon.png icon-192.png apple-touch-icon.png].each do |icon|
      expect(Rails.public_path.join(icon)).to exist
    end
  end
end
